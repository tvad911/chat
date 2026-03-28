package services

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/logger"
)

// PreKeyService manages X3DH pre-key bundles.
type PreKeyService struct {
	prekeys ports.PreKeyRepository
	users   ports.UserRepository
	log     *logger.Logger
}

// NewPreKeyService creates a new PreKeyService.
func NewPreKeyService(
	prekeys ports.PreKeyRepository,
	users ports.UserRepository,
	log *logger.Logger,
) *PreKeyService {
	return &PreKeyService{prekeys: prekeys, users: users, log: log}
}

// UploadPreKeys stores a user's identity key, signed pre-key, and one-time pre-keys.
func (s *PreKeyService) UploadPreKeys(
	ctx context.Context,
	userID uuid.UUID,
	identityKey []byte,
	signedPreKey *domain.SignedPreKey,
	oneTimePreKeys []domain.OneTimePreKey,
) error {
	// Store identity key on user profile
	if err := s.users.UpdateIdentityKey(ctx, userID, identityKey); err != nil {
		return fmt.Errorf("update identity key: %w", err)
	}

	// Store signed pre-key
	if err := s.prekeys.StoreSignedPreKey(ctx, userID, signedPreKey); err != nil {
		return fmt.Errorf("store signed prekey: %w", err)
	}

	// Batch insert one-time pre-keys
	if len(oneTimePreKeys) > 0 {
		if err := s.prekeys.StoreOneTimePreKeys(ctx, userID, oneTimePreKeys); err != nil {
			return fmt.Errorf("store one-time prekeys: %w", err)
		}
	}

	s.log.Info("prekeys uploaded", "user_id", userID, "one_time_count", len(oneTimePreKeys))
	return nil
}

// FetchBundle retrieves a user's pre-key bundle for session establishment.
// Atomically consumes one one-time pre-key.
func (s *PreKeyService) FetchBundle(ctx context.Context, targetUserID uuid.UUID) (*domain.PreKeyBundle, error) {
	bundle, err := s.prekeys.FetchBundle(ctx, targetUserID)
	if err != nil {
		return nil, fmt.Errorf("fetch prekey bundle: %w", err)
	}
	return bundle, nil
}

// ReplenishPreKeys adds more one-time pre-keys for a user.
func (s *PreKeyService) ReplenishPreKeys(ctx context.Context, userID uuid.UUID, keys []domain.OneTimePreKey) error {
	if len(keys) == 0 {
		return nil
	}
	if err := s.prekeys.StoreOneTimePreKeys(ctx, userID, keys); err != nil {
		return fmt.Errorf("replenish prekeys: %w", err)
	}
	s.log.Info("prekeys replenished", "user_id", userID, "count", len(keys))
	return nil
}

// GetPreKeyCount returns the available one-time pre-key count so the client
// knows when to replenish.
func (s *PreKeyService) GetPreKeyCount(ctx context.Context, userID uuid.UUID) (int, error) {
	return s.prekeys.CountAvailablePreKeys(ctx, userID)
}
