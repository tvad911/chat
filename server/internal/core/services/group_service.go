package services

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/logger"
)

// GroupService handles group creation, membership, and Sender Key distribution.
type GroupService struct {
	groups ports.GroupRepository
	log    *logger.Logger
}

// NewGroupService creates a new GroupService.
func NewGroupService(groups ports.GroupRepository, log *logger.Logger) *GroupService {
	return &GroupService{groups: groups, log: log}
}

// CreateGroup creates a new group and adds the creator as admin.
func (s *GroupService) CreateGroup(ctx context.Context, name string, creatorID uuid.UUID, memberIDs []uuid.UUID) (*domain.Group, error) {
	group := &domain.Group{
		ID:        uuid.New(),
		Name:      name,
		CreatorID: creatorID,
	}

	if err := s.groups.Create(ctx, group); err != nil {
		return nil, fmt.Errorf("create group: %w", err)
	}

	// Add creator as admin
	admin := &domain.GroupMember{
		GroupID: group.ID,
		UserID:  creatorID,
		Role:    domain.GroupRoleAdmin,
	}
	if err := s.groups.AddMember(ctx, admin); err != nil {
		return nil, fmt.Errorf("add creator as admin: %w", err)
	}

	// Add initial members
	for _, memberID := range memberIDs {
		member := &domain.GroupMember{
			GroupID: group.ID,
			UserID:  memberID,
			Role:    domain.GroupRoleMember,
		}
		if err := s.groups.AddMember(ctx, member); err != nil {
			s.log.Warn("failed to add member", "group_id", group.ID, "user_id", memberID, "error", err)
		}
	}

	s.log.Info("group created", "group_id", group.ID, "name", name, "members", len(memberIDs)+1)
	return group, nil
}

// AddMember adds a user to a group. Only admins can add members.
func (s *GroupService) AddMember(ctx context.Context, groupID, requesterID, userID uuid.UUID) error {
	if err := s.requireAdmin(ctx, groupID, requesterID); err != nil {
		return err
	}

	existing, _ := s.groups.GetMember(ctx, groupID, userID)
	if existing != nil {
		return domain.ErrAlreadyMember
	}

	member := &domain.GroupMember{
		GroupID: groupID,
		UserID:  userID,
		Role:    domain.GroupRoleMember,
	}
	return s.groups.AddMember(ctx, member)
}

// RemoveMember removes a user from a group. Only admins can remove members.
func (s *GroupService) RemoveMember(ctx context.Context, groupID, requesterID, userID uuid.UUID) error {
	if err := s.requireAdmin(ctx, groupID, requesterID); err != nil {
		return err
	}
	return s.groups.RemoveMember(ctx, groupID, userID)
}

// GetGroup retrieves a group by ID.
func (s *GroupService) GetGroup(ctx context.Context, groupID uuid.UUID) (*domain.Group, error) {
	return s.groups.GetByID(ctx, groupID)
}

// GetMembers returns all members of a group.
func (s *GroupService) GetMembers(ctx context.Context, groupID uuid.UUID) ([]*domain.GroupMember, error) {
	return s.groups.GetMembers(ctx, groupID)
}

// GetUserGroups returns all groups a user belongs to.
func (s *GroupService) GetUserGroups(ctx context.Context, userID uuid.UUID) ([]*domain.Group, error) {
	return s.groups.GetUserGroups(ctx, userID)
}

func (s *GroupService) requireAdmin(ctx context.Context, groupID, userID uuid.UUID) error {
	member, err := s.groups.GetMember(ctx, groupID, userID)
	if err != nil {
		return domain.ErrNotGroupMember
	}
	if member.Role != domain.GroupRoleAdmin {
		return domain.ErrNotGroupAdmin
	}
	return nil
}
