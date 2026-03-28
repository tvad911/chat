package postgres

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"goshield-server/internal/core/domain"
)

// PreKeyRepo implements ports.PreKeyRepository backed by PostgreSQL.
type PreKeyRepo struct {
	db *DB
}

// NewPreKeyRepo creates a new PostgreSQL-backed pre-key repository.
func NewPreKeyRepo(db *DB) *PreKeyRepo {
	return &PreKeyRepo{db: db}
}

func (r *PreKeyRepo) StoreSignedPreKey(ctx context.Context, userID uuid.UUID, key *domain.SignedPreKey) error {
	_, err := r.db.Pool.Exec(ctx,
		`INSERT INTO signed_prekeys (user_id, key_id, public_key, signature, created_at)
		 VALUES ($1, $2, $3, $4, NOW())
		 ON CONFLICT (user_id, key_id) DO UPDATE
		   SET public_key = EXCLUDED.public_key,
		       signature  = EXCLUDED.signature,
		       created_at = NOW()`,
		userID, key.KeyID, key.PublicKey, key.Signature,
	)
	if err != nil {
		return fmt.Errorf("upsert signed prekey: %w", err)
	}
	return nil
}

func (r *PreKeyRepo) StoreOneTimePreKeys(ctx context.Context, userID uuid.UUID, keys []domain.OneTimePreKey) error {
	batch := &pgx.Batch{}
	for _, k := range keys {
		batch.Queue(
			`INSERT INTO one_time_prekeys (user_id, key_id, public_key) VALUES ($1, $2, $3)`,
			userID, k.KeyID, k.PublicKey,
		)
	}
	br := r.db.Pool.SendBatch(ctx, batch)
	defer br.Close()

	for range keys {
		if _, err := br.Exec(); err != nil {
			return fmt.Errorf("batch insert one-time prekeys: %w", err)
		}
	}
	return nil
}

func (r *PreKeyRepo) FetchBundle(ctx context.Context, userID uuid.UUID) (*domain.PreKeyBundle, error) {
	bundle := &domain.PreKeyBundle{UserID: userID}

	// Get identity key from users table
	err := r.db.Pool.QueryRow(ctx,
		`SELECT identity_key FROM users WHERE id = $1`, userID,
	).Scan(&bundle.IdentityKey)
	if err != nil {
		return nil, domain.ErrPreKeyNotFound
	}

	// Get latest signed pre-key
	err = r.db.Pool.QueryRow(ctx,
		`SELECT key_id, public_key, signature FROM signed_prekeys
		 WHERE user_id = $1 ORDER BY created_at DESC LIMIT 1`, userID,
	).Scan(&bundle.SignedPreKey.KeyID, &bundle.SignedPreKey.PublicKey, &bundle.SignedPreKey.Signature)
	if err != nil {
		return nil, domain.ErrPreKeyNotFound
	}

	// Atomically consume one one-time pre-key (mark as used and return it)
	otk := &domain.OneTimePreKey{}
	err = r.db.Pool.QueryRow(ctx,
		`UPDATE one_time_prekeys SET used = TRUE
		 WHERE id = (
		   SELECT id FROM one_time_prekeys
		   WHERE user_id = $1 AND NOT used
		   ORDER BY id LIMIT 1
		   FOR UPDATE SKIP LOCKED
		 )
		 RETURNING key_id, public_key`, userID,
	).Scan(&otk.KeyID, &otk.PublicKey)
	if err == nil {
		bundle.OneTimePreKey = otk
	}
	// If no one-time keys available, bundle.OneTimePreKey stays nil (not an error)

	return bundle, nil
}

func (r *PreKeyRepo) CountAvailablePreKeys(ctx context.Context, userID uuid.UUID) (int, error) {
	var count int
	err := r.db.Pool.QueryRow(ctx,
		`SELECT COUNT(*) FROM one_time_prekeys WHERE user_id = $1 AND NOT used`, userID,
	).Scan(&count)
	return count, err
}
