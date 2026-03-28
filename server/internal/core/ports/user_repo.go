package ports

import (
	"context"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
)

// UserRepository handles persistence for user entities.
type UserRepository interface {
	Create(ctx context.Context, user *domain.User) error
	GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error)
	GetByUsername(ctx context.Context, username string) (*domain.User, error)
	UpdateProfile(ctx context.Context, user *domain.User) error
	UpdateIdentityKey(ctx context.Context, userID uuid.UUID, key []byte) error
	SetTOTPSecret(ctx context.Context, userID uuid.UUID, secret string) error
	Delete(ctx context.Context, id uuid.UUID) error
	SearchByUsername(ctx context.Context, query string, limit int) ([]*domain.User, error)
}
