package ws

import (
	"encoding/json"
	"fmt"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/gorilla/websocket"

	"goshield-server/internal/crypto"
	"goshield-server/pkg/logger"
)

// Message envelope sent over WebSocket.
type Envelope struct {
	Type      string          `json:"type"`
	Payload   json.RawMessage `json:"payload"`
	Timestamp int64           `json:"timestamp"`
}

// ChatMessage is the decoded payload for ENCRYPTED_MSG type.
type ChatMessage struct {
	MessageID  string `json:"message_id"`
	SenderID   string `json:"sender_id"`
	ReceiverID string `json:"receiver_id"`
	GroupID    string `json:"group_id,omitempty"`
	Content    string `json:"content"` // In production: base64 ciphertext
	Type       string `json:"type"`    // text, image, etc.
	Timestamp  int64  `json:"timestamp"`
}

// Client represents a connected WebSocket user.
type Client struct {
	ID     string
	conn   *websocket.Conn
	send   chan []byte
	hub    *Hub
}

// Hub manages all active WebSocket connections.
type Hub struct {
	log          *logger.Logger
	tokenService *crypto.TokenService
	clients      map[string]*Client // userID -> client
	mu           sync.RWMutex
	broadcast    chan []byte
	register     chan *Client
	unregister   chan *Client
	upgrader     websocket.Upgrader
}

// NewHub creates a new WebSocket hub.
func NewHub(log *logger.Logger, ts *crypto.TokenService) *Hub {
	return &Hub{
		log:          log,
		tokenService: ts,
		clients:      make(map[string]*Client),
		broadcast:    make(chan []byte, 256),
		register:     make(chan *Client),
		unregister:   make(chan *Client),
		upgrader: websocket.Upgrader{
			ReadBufferSize:  1024,
			WriteBufferSize: 1024,
			CheckOrigin:     func(r *http.Request) bool { return true }, // Allow all origins in dev
		},
	}
}

// Run starts the hub's main event loop.
func (h *Hub) Run() {
	for {
		select {
		case client := <-h.register:
			h.mu.Lock()
			h.clients[client.ID] = client
			h.mu.Unlock()
			h.log.Info("client connected", "user_id", client.ID, "total", len(h.clients))

			// Broadcast presence
			h.broadcastPresence(client.ID, true)

		case client := <-h.unregister:
			h.mu.Lock()
			if _, ok := h.clients[client.ID]; ok {
				delete(h.clients, client.ID)
				close(client.send)
			}
			h.mu.Unlock()
			h.log.Info("client disconnected", "user_id", client.ID, "total", len(h.clients))
			h.broadcastPresence(client.ID, false)

		case message := <-h.broadcast:
			h.mu.RLock()
			for _, client := range h.clients {
				select {
				case client.send <- message:
				default:
					close(client.send)
					delete(h.clients, client.ID)
				}
			}
			h.mu.RUnlock()
		}
	}
}

// HandleWS upgrades HTTP to WebSocket and authenticates the client.
func (h *Hub) HandleWS(w http.ResponseWriter, r *http.Request) {
	// Authenticate via query param or header
	token := r.URL.Query().Get("token")
	if token == "" {
		authHeader := r.Header.Get("Authorization")
		if strings.HasPrefix(authHeader, "Bearer ") {
			token = strings.TrimPrefix(authHeader, "Bearer ")
		}
	}

	if token == "" {
		http.Error(w, "missing auth token", http.StatusUnauthorized)
		return
	}

	claims, err := h.tokenService.ValidateToken(token)
	if err != nil {
		http.Error(w, "invalid token", http.StatusUnauthorized)
		return
	}

	conn, err := h.upgrader.Upgrade(w, r, nil)
	if err != nil {
		h.log.Error("websocket upgrade failed", "error", err)
		return
	}

	client := &Client{
		ID:   claims.UserID,
		conn: conn,
		send: make(chan []byte, 256),
		hub:  h,
	}

	h.register <- client

	go client.writePump()
	go client.readPump()
}

// OnlineCount returns the number of connected clients.
func (h *Hub) OnlineCount() int {
	h.mu.RLock()
	defer h.mu.RUnlock()
	return len(h.clients)
}

// ─── Client methods ──────────────────────────────────

func (c *Client) readPump() {
	defer func() {
		c.hub.unregister <- c
		c.conn.Close()
	}()

	c.conn.SetReadLimit(65536) // 64KB max message
	c.conn.SetReadDeadline(time.Now().Add(60 * time.Second))
	c.conn.SetPongHandler(func(string) error {
		c.conn.SetReadDeadline(time.Now().Add(60 * time.Second))
		return nil
	})

	for {
		_, message, err := c.conn.ReadMessage()
		if err != nil {
			break
		}

		// Parse envelope
		var env Envelope
		if err := json.Unmarshal(message, &env); err != nil {
			continue
		}

		switch env.Type {
		case "ENCRYPTED_MSG":
			c.handleMessage(env)
		case "TYPING":
			c.handleTyping(env)
		}
	}
}

func (c *Client) writePump() {
	ticker := time.NewTicker(30 * time.Second)
	defer func() {
		ticker.Stop()
		c.conn.Close()
	}()

	for {
		select {
		case message, ok := <-c.send:
			if !ok {
				c.conn.WriteMessage(websocket.CloseMessage, []byte{})
				return
			}
			c.conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
			c.conn.WriteMessage(websocket.TextMessage, message)

		case <-ticker.C:
			c.conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
			if err := c.conn.WriteMessage(websocket.PingMessage, nil); err != nil {
				return
			}
		}
	}
}

func (c *Client) handleMessage(env Envelope) {
	var msg ChatMessage
	if err := json.Unmarshal(env.Payload, &msg); err != nil {
		return
	}
	msg.SenderID = c.ID
	msg.Timestamp = time.Now().Unix()

	// Route to recipient
	if msg.ReceiverID != "" {
		c.hub.sendToUser(msg.ReceiverID, env.Type, msg)
		// Send ACK back to sender
		c.hub.sendToUser(c.ID, "ACK", map[string]interface{}{
			"message_id": msg.MessageID,
			"status":     "sent",
			"timestamp":  msg.Timestamp,
		})
	} else if msg.GroupID != "" {
		// Broadcast to group (simplified: broadcast to all for now)
		data, _ := json.Marshal(msg)
		outEnv := Envelope{Type: "ENCRYPTED_MSG", Payload: data, Timestamp: msg.Timestamp}
		out, _ := json.Marshal(outEnv)
		c.hub.broadcast <- out
	}
}

func (c *Client) handleTyping(env Envelope) {
	var typing struct {
		ConversationID string `json:"conversation_id"`
		IsTyping       bool   `json:"is_typing"`
	}
	if err := json.Unmarshal(env.Payload, &typing); err != nil {
		return
	}

	// Forward typing indicator to the other user
	c.hub.sendToUser(typing.ConversationID, "TYPING", map[string]interface{}{
		"user_id":         c.ID,
		"conversation_id": typing.ConversationID,
		"is_typing":       typing.IsTyping,
	})
}

// ─── Hub helpers ─────────────────────────────────────

func (h *Hub) sendToUser(userID, msgType string, payload interface{}) {
	h.mu.RLock()
	client, ok := h.clients[userID]
	h.mu.RUnlock()

	if !ok {
		// User offline — would queue in ScyllaDB in production
		return
	}

	data, err := json.Marshal(payload)
	if err != nil {
		return
	}

	env := Envelope{
		Type:      msgType,
		Payload:   data,
		Timestamp: time.Now().Unix(),
	}
	out, _ := json.Marshal(env)

	select {
	case client.send <- out:
	default:
		// Channel full, drop message
	}
}

func (h *Hub) broadcastPresence(userID string, online bool) {
	presence := map[string]interface{}{
		"user_id":   userID,
		"is_online": online,
		"last_seen": time.Now().Unix(),
	}
	data, _ := json.Marshal(presence)
	env := Envelope{
		Type:      "PRESENCE",
		Payload:   data,
		Timestamp: time.Now().Unix(),
	}
	out, _ := json.Marshal(env)

	h.mu.RLock()
	for id, client := range h.clients {
		if id != userID {
			select {
			case client.send <- out:
			default:
			}
		}
	}
	h.mu.RUnlock()
}

// GetOnlineUserIDs returns IDs of all connected users.
func (h *Hub) GetOnlineUserIDs() []string {
	h.mu.RLock()
	defer h.mu.RUnlock()
	ids := make([]string, 0, len(h.clients))
	for id := range h.clients {
		ids = append(ids, id)
	}
	return ids
}

// SendSystemMessage sends a system-level message to a user.
func (h *Hub) SendSystemMessage(userID, content string) {
	h.sendToUser(userID, "SYSTEM", map[string]string{
		"content":   content,
		"timestamp": fmt.Sprintf("%d", time.Now().Unix()),
	})
}
