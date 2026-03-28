package ports

import (
	"context"
	"time"

	"goshield-server/internal/core/domain"
)

// SessionStore handles in-memory session management (Redis-backed).
type SessionStore interface {
	// Set stores a session with a TTL.
	Set(ctx context.Context, session *domain.Session, ttl time.Duration) error

	// Get retrieves a session by token. Returns nil if expired or not found.
	Get(ctx context.Context, token string) (*domain.Session, error)

	// Delete removes a session (logout).
	Delete(ctx context.Context, token string) error

	// SetPresence marks a user as online with a heartbeat TTL.
	SetPresence(ctx context.Context, userID string, ttl time.Duration) error

	// GetPresence checks if a user is online.
	GetPresence(ctx context.Context, userID string) (bool, error)

	// SetWSRoute records which server node holds a user's WebSocket connection.
	SetWSRoute(ctx context.Context, userID string, nodeID string, ttl time.Duration) error

	// GetWSRoute returns the server node holding a user's connection.
	GetWSRoute(ctx context.Context, userID string) (string, error)

	// StoreEphemeral stores a short-lived byte value (used for SRP login flow).
	StoreEphemeral(ctx context.Context, key string, value []byte) error

	// GetEphemeral retrieves a short-lived byte value.
	GetEphemeral(ctx context.Context, key string) ([]byte, error)

	// DeleteEphemeral removes a short-lived byte value.
	DeleteEphemeral(ctx context.Context, key string) error
}
