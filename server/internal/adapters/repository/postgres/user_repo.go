package postgres

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"goshield-server/internal/core/domain"
)

// UserRepo implements ports.UserRepository backed by PostgreSQL.
type UserRepo struct {
	db *DB
}

// NewUserRepo creates a new PostgreSQL-backed user repository.
func NewUserRepo(db *DB) *UserRepo {
	return &UserRepo{db: db}
}

func (r *UserRepo) Create(ctx context.Context, user *domain.User) error {
	_, err := r.db.Pool.Exec(ctx,
		`INSERT INTO users (id, username, display_name, srp_salt, srp_verifier, status, created_at, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
		user.ID, user.Username, user.DisplayName,
		user.SRPSalt, user.SRPVerifier, user.Status,
		user.CreatedAt, user.UpdatedAt,
	)
	if err != nil {
		return fmt.Errorf("insert user: %w", err)
	}
	return nil
}

func (r *UserRepo) GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error) {
	u := &domain.User{}
	err := r.db.Pool.QueryRow(ctx,
		`SELECT id, username, display_name, srp_salt, srp_verifier,
		        COALESCE(totp_secret,''), identity_key, COALESCE(avatar_url,''),
		        status, created_at, updated_at
		 FROM users WHERE id = $1`, id,
	).Scan(
		&u.ID, &u.Username, &u.DisplayName,
		&u.SRPSalt, &u.SRPVerifier, &u.TOTPSecret,
		&u.IdentityKey, &u.AvatarURL, &u.Status,
		&u.CreatedAt, &u.UpdatedAt,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrUserNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get user by id: %w", err)
	}
	return u, nil
}

func (r *UserRepo) GetByUsername(ctx context.Context, username string) (*domain.User, error) {
	u := &domain.User{}
	err := r.db.Pool.QueryRow(ctx,
		`SELECT id, username, display_name, srp_salt, srp_verifier,
		        COALESCE(totp_secret,''), identity_key, COALESCE(avatar_url,''),
		        status, created_at, updated_at
		 FROM users WHERE username = $1`, username,
	).Scan(
		&u.ID, &u.Username, &u.DisplayName,
		&u.SRPSalt, &u.SRPVerifier, &u.TOTPSecret,
		&u.IdentityKey, &u.AvatarURL, &u.Status,
		&u.CreatedAt, &u.UpdatedAt,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrUserNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get user by username: %w", err)
	}
	return u, nil
}

func (r *UserRepo) UpdateProfile(ctx context.Context, user *domain.User) error {
	_, err := r.db.Pool.Exec(ctx,
		`UPDATE users SET display_name=$1, avatar_url=$2, updated_at=NOW() WHERE id=$3`,
		user.DisplayName, user.AvatarURL, user.ID,
	)
	return err
}

func (r *UserRepo) UpdateIdentityKey(ctx context.Context, userID uuid.UUID, key []byte) error {
	_, err := r.db.Pool.Exec(ctx,
		`UPDATE users SET identity_key=$1, updated_at=NOW() WHERE id=$2`,
		key, userID,
	)
	return err
}

func (r *UserRepo) SetTOTPSecret(ctx context.Context, userID uuid.UUID, secret string) error {
	_, err := r.db.Pool.Exec(ctx,
		`UPDATE users SET totp_secret=$1, updated_at=NOW() WHERE id=$2`,
		secret, userID,
	)
	return err
}

func (r *UserRepo) Delete(ctx context.Context, id uuid.UUID) error {
	_, err := r.db.Pool.Exec(ctx,
		`UPDATE users SET status=$1, updated_at=NOW() WHERE id=$2`,
		domain.UserStatusDeleted, id,
	)
	return err
}

func (r *UserRepo) SearchByUsername(ctx context.Context, query string, limit int) ([]*domain.User, error) {
	rows, err := r.db.Pool.Query(ctx,
		`SELECT id, username, display_name, COALESCE(avatar_url,''), status
		 FROM users
		 WHERE username ILIKE $1 AND status = 'active'
		 ORDER BY username LIMIT $2`,
		"%"+query+"%", limit,
	)
	if err != nil {
		return nil, fmt.Errorf("search users: %w", err)
	}
	defer rows.Close()

	var users []*domain.User
	for rows.Next() {
		u := &domain.User{}
		if err := rows.Scan(&u.ID, &u.Username, &u.DisplayName, &u.AvatarURL, &u.Status); err != nil {
			return nil, err
		}
		users = append(users, u)
	}
	return users, rows.Err()
}
