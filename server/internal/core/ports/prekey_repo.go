package ports

import (
	"context"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
)

// PreKeyRepository handles persistence for X3DH pre-key bundles.
type PreKeyRepository interface {
	// StoreSignedPreKey stores or replaces the user's signed pre-key.
	StoreSignedPreKey(ctx context.Context, userID uuid.UUID, key *domain.SignedPreKey) error

	// StoreOneTimePreKeys batch-inserts one-time pre-keys for a user.
	StoreOneTimePreKeys(ctx context.Context, userID uuid.UUID, keys []domain.OneTimePreKey) error

	// FetchBundle retrieves a user's pre-key bundle, consuming one one-time pre-key atomically.
	FetchBundle(ctx context.Context, userID uuid.UUID) (*domain.PreKeyBundle, error)

	// CountAvailablePreKeys returns the number of unused one-time pre-keys for a user.
	CountAvailablePreKeys(ctx context.Context, userID uuid.UUID) (int, error)
}
