package services

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/logger"
)

// ChatService handles routing encrypted messages between clients.
// The server NEVER sees plaintext — only opaque ciphertext blobs.
type ChatService struct {
	messages ports.MessageRepository
	sessions ports.SessionStore
	pubsub   ports.PubSub
	log      *logger.Logger
}

// NewChatService creates a new ChatService.
func NewChatService(
	messages ports.MessageRepository,
	sessions ports.SessionStore,
	pubsub ports.PubSub,
	log *logger.Logger,
) *ChatService {
	return &ChatService{
		messages: messages,
		sessions: sessions,
		pubsub:   pubsub,
		log:      log,
	}
}

// RouteMessage routes an encrypted message to the recipient.
// If the recipient is online (has a WS connection), publish via PubSub.
// If offline, store in ScyllaDB for later delivery.
func (s *ChatService) RouteMessage(ctx context.Context, msg *domain.Message) error {
	receiverID := msg.ReceiverID.String()

	online, err := s.sessions.GetPresence(ctx, receiverID)
	if err != nil {
		s.log.Warn("presence check failed, falling back to offline storage", "error", err)
		online = false
	}

	if online {
		// Serialize and publish to the recipient's channel
		// The WS hub on the target node will pick this up and push to the client
		channel := fmt.Sprintf("channel:user:%s", receiverID)
		payload, err := serializeMessage(msg)
		if err != nil {
			return fmt.Errorf("serialize message: %w", err)
		}
		if err := s.pubsub.Publish(ctx, channel, payload); err != nil {
			s.log.Error("pubsub publish failed, falling back to offline storage", "error", err)
			return s.messages.Store(ctx, msg)
		}
		return nil
	}

	// Offline: queue in ScyllaDB
	if err := s.messages.Store(ctx, msg); err != nil {
		return fmt.Errorf("store offline message: %w", err)
	}

	s.log.Debug("message queued for offline delivery", "receiver_id", receiverID)
	return nil
}

// FetchOfflineMessages retrieves queued messages for a user who just came online.
func (s *ChatService) FetchOfflineMessages(ctx context.Context, userID uuid.UUID, limit int) ([]*domain.Message, error) {
	messages, err := s.messages.FetchOffline(ctx, userID, limit)
	if err != nil {
		return nil, fmt.Errorf("fetch offline messages: %w", err)
	}
	return messages, nil
}

// AcknowledgeDelivery removes delivered messages from the offline queue.
func (s *ChatService) AcknowledgeDelivery(ctx context.Context, userID uuid.UUID, messageIDs []string) error {
	return s.messages.DeleteByReceiver(ctx, userID, messageIDs)
}

// DeleteMessage removes a message (self-destruct trigger from client).
func (s *ChatService) DeleteMessage(ctx context.Context, messageID string) error {
	return s.messages.Delete(ctx, messageID)
}

// serializeMessage converts a domain message to bytes for PubSub transport.
// TODO: Use protobuf serialization for efficiency.
func serializeMessage(msg *domain.Message) ([]byte, error) {
	_ = msg
	return nil, fmt.Errorf("not implemented: use protobuf serialization")
}
