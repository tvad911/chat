package ports

import (
	"context"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
)

// MessageRepository handles persistence for encrypted messages (offline queue).
type MessageRepository interface {
	// Store saves an encrypted message for offline delivery.
	Store(ctx context.Context, msg *domain.Message) error

	// FetchOffline retrieves undelivered messages for a user, ordered by timestamp.
	FetchOffline(ctx context.Context, userID uuid.UUID, limit int) ([]*domain.Message, error)

	// Delete removes a message by ID (used for self-destruct).
	Delete(ctx context.Context, messageID string) error

	// DeleteByReceiver removes all offline messages for a user after successful delivery.
	DeleteByReceiver(ctx context.Context, userID uuid.UUID, messageIDs []string) error
}
