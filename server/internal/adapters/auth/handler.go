package auth

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"
	"sync"
	"time"

	"goshield-server/internal/crypto"
	"goshield-server/pkg/logger"
)

// InMemoryUser stores user data for development (will be replaced by PostgreSQL adapter).
type InMemoryUser struct {
	ID          string `json:"user_id"`
	Username    string `json:"username"`
	DisplayName string `json:"display_name"`
	Password    string `json:"-"` // Never exposed in JSON
	CreatedAt   string `json:"created_at"`
}

// Handler provides REST API for authentication.
type Handler struct {
	log          *logger.Logger
	tokenService *crypto.TokenService
	mu           sync.RWMutex
	users        map[string]*InMemoryUser // username -> user (development only)
}

// NewHandler creates a new auth handler.
func NewHandler(log *logger.Logger, ts *crypto.TokenService) *Handler {
	return &Handler{
		log:          log,
		tokenService: ts,
		users:        make(map[string]*InMemoryUser),
	}
}

// RegisterRoutes mounts auth endpoints on the given mux.
func (h *Handler) RegisterRoutes(mux *http.ServeMux) {
	mux.HandleFunc("/api/auth/register", h.handleRegister)
	mux.HandleFunc("/api/auth/login", h.handleLogin)
	mux.HandleFunc("/api/auth/me", h.handleMe)
}

// ─── Register ──────────────────────────────────────

type registerRequest struct {
	Username    string `json:"username"`
	Password    string `json:"password"`
	DisplayName string `json:"display_name"`
}

func (h *Handler) handleRegister(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		h.jsonError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}

	var req registerRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		h.jsonError(w, http.StatusBadRequest, "invalid request body")
		return
	}

	// Validate input
	if len(req.Username) < 3 || len(req.Username) > 32 {
		h.jsonError(w, http.StatusBadRequest, "username must be 3-32 characters")
		return
	}
	if len(req.Password) < 8 {
		h.jsonError(w, http.StatusBadRequest, "password must be at least 8 characters")
		return
	}
	if req.DisplayName == "" {
		req.DisplayName = req.Username
	}

	h.mu.Lock()
	defer h.mu.Unlock()

	// Check duplicate
	if _, exists := h.users[req.Username]; exists {
		h.jsonError(w, http.StatusConflict, "username already exists")
		return
	}

	// Generate user ID
	userID := generateID()
	user := &InMemoryUser{
		ID:          userID,
		Username:    req.Username,
		DisplayName: req.DisplayName,
		Password:    req.Password, // TODO: Hash with SRP verifier in production
		CreatedAt:   time.Now().UTC().Format(time.RFC3339),
	}
	h.users[req.Username] = user

	// Generate tokens
	accessToken, err := h.tokenService.GenerateAccessToken(userID)
	if err != nil {
		h.jsonError(w, http.StatusInternalServerError, "failed to generate token")
		return
	}
	refreshToken, err := h.tokenService.GenerateRefreshToken(userID)
	if err != nil {
		h.jsonError(w, http.StatusInternalServerError, "failed to generate token")
		return
	}

	h.log.Info("user registered", "user_id", userID, "username", req.Username)

	h.jsonResponse(w, http.StatusCreated, map[string]interface{}{
		"user_id":       userID,
		"username":      req.Username,
		"display_name":  req.DisplayName,
		"access_token":  accessToken,
		"refresh_token": refreshToken,
	})
}

// ─── Login ──────────────────────────────────────────

type loginRequest struct {
	Username string `json:"username"`
	Password string `json:"password"`
}

func (h *Handler) handleLogin(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		h.jsonError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}

	var req loginRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		h.jsonError(w, http.StatusBadRequest, "invalid request body")
		return
	}

	h.mu.RLock()
	user, exists := h.users[req.Username]
	h.mu.RUnlock()

	if !exists || user.Password != req.Password {
		h.jsonError(w, http.StatusUnauthorized, "invalid credentials")
		return
	}

	accessToken, err := h.tokenService.GenerateAccessToken(user.ID)
	if err != nil {
		h.jsonError(w, http.StatusInternalServerError, "failed to generate token")
		return
	}
	refreshToken, err := h.tokenService.GenerateRefreshToken(user.ID)
	if err != nil {
		h.jsonError(w, http.StatusInternalServerError, "failed to generate token")
		return
	}

	h.log.Info("user logged in", "user_id", user.ID, "username", req.Username)

	h.jsonResponse(w, http.StatusOK, map[string]interface{}{
		"user_id":       user.ID,
		"username":      user.Username,
		"display_name":  user.DisplayName,
		"access_token":  accessToken,
		"refresh_token": refreshToken,
	})
}

// ─── Me (get current user from token) ───────────────

func (h *Handler) handleMe(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		h.jsonError(w, http.StatusMethodNotAllowed, "method not allowed")
		return
	}

	// Extract token from Authorization header
	authHeader := r.Header.Get("Authorization")
	if authHeader == "" || !strings.HasPrefix(authHeader, "Bearer ") {
		h.jsonError(w, http.StatusUnauthorized, "missing or invalid token")
		return
	}

	token := strings.TrimPrefix(authHeader, "Bearer ")
	claims, err := h.tokenService.ValidateToken(token)
	if err != nil {
		h.jsonError(w, http.StatusUnauthorized, "invalid or expired token")
		return
	}

	// Find user by ID
	h.mu.RLock()
	defer h.mu.RUnlock()

	for _, user := range h.users {
		if user.ID == claims.UserID {
			h.jsonResponse(w, http.StatusOK, map[string]interface{}{
				"user_id":      user.ID,
				"username":     user.Username,
				"display_name": user.DisplayName,
				"created_at":   user.CreatedAt,
			})
			return
		}
	}

	h.jsonError(w, http.StatusNotFound, "user not found")
}

// ─── Helpers ────────────────────────────────────────

func (h *Handler) jsonResponse(w http.ResponseWriter, status int, data interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(data)
}

func (h *Handler) jsonError(w http.ResponseWriter, status int, message string) {
	h.jsonResponse(w, status, map[string]string{"error": message})
}

func generateID() string {
	b := make([]byte, 16)
	if _, err := rand.Read(b); err != nil {
		return fmt.Sprintf("%d", time.Now().UnixNano())
	}
	return hex.EncodeToString(b)
}
