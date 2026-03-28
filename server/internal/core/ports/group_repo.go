package ports

import (
	"context"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
)

// GroupRepository handles persistence for groups and memberships.
type GroupRepository interface {
	Create(ctx context.Context, group *domain.Group) error
	GetByID(ctx context.Context, id uuid.UUID) (*domain.Group, error)
	Delete(ctx context.Context, id uuid.UUID) error

	AddMember(ctx context.Context, member *domain.GroupMember) error
	RemoveMember(ctx context.Context, groupID, userID uuid.UUID) error
	GetMembers(ctx context.Context, groupID uuid.UUID) ([]*domain.GroupMember, error)
	GetMember(ctx context.Context, groupID, userID uuid.UUID) (*domain.GroupMember, error)
	GetUserGroups(ctx context.Context, userID uuid.UUID) ([]*domain.Group, error)
	UpdateMemberRole(ctx context.Context, groupID, userID uuid.UUID, role string) error
}
