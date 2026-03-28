package redis

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"goshield-server/internal/core/domain"
)

// SessionStore implements ports.SessionStore backed by Redis.
type SessionStore struct {
	client *Client
}

// NewSessionStore creates a new Redis-backed session store.
func NewSessionStore(client *Client) *SessionStore {
	return &SessionStore{client: client}
}

func sessionKey(token string) string   { return "session:" + token }
func presenceKey(userID string) string { return "presence:" + userID }
func wsRouteKey(userID string) string  { return "wsroute:" + userID }

func (s *SessionStore) Set(ctx context.Context, session *domain.Session, ttl time.Duration) error {
	data, err := json.Marshal(session)
	if err != nil {
		return fmt.Errorf("marshal session: %w", err)
	}
	return s.client.RDB.Set(ctx, sessionKey(session.Token), data, ttl).Err()
}

func (s *SessionStore) Get(ctx context.Context, token string) (*domain.Session, error) {
	data, err := s.client.RDB.Get(ctx, sessionKey(token)).Bytes()
	if err != nil {
		return nil, domain.ErrSessionExpired
	}
	sess := &domain.Session{}
	if err := json.Unmarshal(data, sess); err != nil {
		return nil, fmt.Errorf("unmarshal session: %w", err)
	}
	return sess, nil
}

func (s *SessionStore) Delete(ctx context.Context, token string) error {
	return s.client.RDB.Del(ctx, sessionKey(token)).Err()
}

func (s *SessionStore) SetPresence(ctx context.Context, userID string, ttl time.Duration) error {
	return s.client.RDB.Set(ctx, presenceKey(userID), "1", ttl).Err()
}

func (s *SessionStore) GetPresence(ctx context.Context, userID string) (bool, error) {
	n, err := s.client.RDB.Exists(ctx, presenceKey(userID)).Result()
	if err != nil {
		return false, err
	}
	return n > 0, nil
}

func (s *SessionStore) SetWSRoute(ctx context.Context, userID string, nodeID string, ttl time.Duration) error {
	return s.client.RDB.Set(ctx, wsRouteKey(userID), nodeID, ttl).Err()
}

func (s *SessionStore) GetWSRoute(ctx context.Context, userID string) (string, error) {
	return s.client.RDB.Get(ctx, wsRouteKey(userID)).Result()
}

func (s *SessionStore) StoreEphemeral(ctx context.Context, key string, value []byte) error {
	return s.client.RDB.Set(ctx, "eph:"+key, value, 2*time.Minute).Err()
}

func (s *SessionStore) GetEphemeral(ctx context.Context, key string) ([]byte, error) {
	return s.client.RDB.Get(ctx, "eph:"+key).Bytes()
}

func (s *SessionStore) DeleteEphemeral(ctx context.Context, key string) error {
	return s.client.RDB.Del(ctx, "eph:"+key).Err()
}
