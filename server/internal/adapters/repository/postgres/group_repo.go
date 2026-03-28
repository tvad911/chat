package postgres

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"goshield-server/internal/core/domain"
)

// GroupRepo implements ports.GroupRepository backed by PostgreSQL.
type GroupRepo struct {
	db *DB
}

// NewGroupRepo creates a new PostgreSQL-backed group repository.
func NewGroupRepo(db *DB) *GroupRepo {
	return &GroupRepo{db: db}
}

func (r *GroupRepo) Create(ctx context.Context, group *domain.Group) error {
	_, err := r.db.Pool.Exec(ctx,
		`INSERT INTO groups (id, name, avatar_url, creator_id, created_at)
		 VALUES ($1, $2, $3, $4, $5)`,
		group.ID, group.Name, group.AvatarURL, group.CreatorID, group.CreatedAt,
	)
	return err
}

func (r *GroupRepo) GetByID(ctx context.Context, id uuid.UUID) (*domain.Group, error) {
	g := &domain.Group{}
	err := r.db.Pool.QueryRow(ctx,
		`SELECT id, name, COALESCE(avatar_url,''), creator_id, created_at
		 FROM groups WHERE id = $1`, id,
	).Scan(&g.ID, &g.Name, &g.AvatarURL, &g.CreatorID, &g.CreatedAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrGroupNotFound
	}
	return g, err
}

func (r *GroupRepo) Delete(ctx context.Context, id uuid.UUID) error {
	_, err := r.db.Pool.Exec(ctx, `DELETE FROM groups WHERE id = $1`, id)
	return err
}

func (r *GroupRepo) AddMember(ctx context.Context, member *domain.GroupMember) error {
	_, err := r.db.Pool.Exec(ctx,
		`INSERT INTO group_members (group_id, user_id, role, joined_at)
		 VALUES ($1, $2, $3, $4)`,
		member.GroupID, member.UserID, member.Role, member.JoinedAt,
	)
	return err
}

func (r *GroupRepo) RemoveMember(ctx context.Context, groupID, userID uuid.UUID) error {
	_, err := r.db.Pool.Exec(ctx,
		`DELETE FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, userID,
	)
	return err
}

func (r *GroupRepo) GetMembers(ctx context.Context, groupID uuid.UUID) ([]*domain.GroupMember, error) {
	rows, err := r.db.Pool.Query(ctx,
		`SELECT group_id, user_id, role, joined_at
		 FROM group_members WHERE group_id = $1 ORDER BY joined_at`, groupID,
	)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var members []*domain.GroupMember
	for rows.Next() {
		m := &domain.GroupMember{}
		if err := rows.Scan(&m.GroupID, &m.UserID, &m.Role, &m.JoinedAt); err != nil {
			return nil, err
		}
		members = append(members, m)
	}
	return members, rows.Err()
}

func (r *GroupRepo) GetMember(ctx context.Context, groupID, userID uuid.UUID) (*domain.GroupMember, error) {
	m := &domain.GroupMember{}
	err := r.db.Pool.QueryRow(ctx,
		`SELECT group_id, user_id, role, joined_at
		 FROM group_members WHERE group_id = $1 AND user_id = $2`,
		groupID, userID,
	).Scan(&m.GroupID, &m.UserID, &m.Role, &m.JoinedAt)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotGroupMember
	}
	return m, err
}

func (r *GroupRepo) GetUserGroups(ctx context.Context, userID uuid.UUID) ([]*domain.Group, error) {
	rows, err := r.db.Pool.Query(ctx,
		`SELECT g.id, g.name, COALESCE(g.avatar_url,''), g.creator_id, g.created_at
		 FROM groups g
		 JOIN group_members gm ON g.id = gm.group_id
		 WHERE gm.user_id = $1
		 ORDER BY g.created_at DESC`, userID,
	)
	if err != nil {
		return nil, fmt.Errorf("get user groups: %w", err)
	}
	defer rows.Close()

	var groups []*domain.Group
	for rows.Next() {
		g := &domain.Group{}
		if err := rows.Scan(&g.ID, &g.Name, &g.AvatarURL, &g.CreatorID, &g.CreatedAt); err != nil {
			return nil, err
		}
		groups = append(groups, g)
	}
	return groups, rows.Err()
}

func (r *GroupRepo) UpdateMemberRole(ctx context.Context, groupID, userID uuid.UUID, role string) error {
	_, err := r.db.Pool.Exec(ctx,
		`UPDATE group_members SET role = $1 WHERE group_id = $2 AND user_id = $3`,
		role, groupID, userID,
	)
	return err
}
