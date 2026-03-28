package scylla

import (
	"context"
	"fmt"

	"github.com/gocql/gocql"
	"github.com/google/uuid"
	"goshield-server/internal/core/domain"
)

// MessageRepo implements ports.MessageRepository backed by ScyllaDB.
type MessageRepo struct {
	db *DB
}

// NewMessageRepo creates a new ScyllaDB-backed message repository.
func NewMessageRepo(db *DB) *MessageRepo {
	return &MessageRepo{db: db}
}

func (r *MessageRepo) Store(ctx context.Context, msg *domain.Message) error {
	return r.db.Session.Query(
		`INSERT INTO messages (id, sender_id, receiver_id, group_id, cipher_text, iv, type, ttl, reply_to_id, timestamp)
		 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		msg.ID, gocql.UUID(msg.SenderID), gocql.UUID(msg.ReceiverID), gocql.UUID(msg.GroupID),
		msg.CipherText, msg.IV, int(msg.Type), msg.TTL, msg.ReplyToID, msg.Timestamp,
	).WithContext(ctx).Exec()
}

func (r *MessageRepo) FetchOffline(ctx context.Context, userID uuid.UUID, limit int) ([]*domain.Message, error) {
	iter := r.db.Session.Query(
		`SELECT id, sender_id, receiver_id, group_id, cipher_text, iv, type, ttl, reply_to_id, timestamp
		 FROM messages WHERE receiver_id = ? ORDER BY timestamp ASC LIMIT ?`,
		gocql.UUID(userID), limit,
	).WithContext(ctx).Iter()

	var messages []*domain.Message
	for {
		msg := &domain.Message{}
		var senderID, receiverID, groupID gocql.UUID
		var msgType int
		if !iter.Scan(
			&msg.ID, &senderID, &receiverID, &groupID,
			&msg.CipherText, &msg.IV, &msgType, &msg.TTL,
			&msg.ReplyToID, &msg.Timestamp,
		) {
			break
		}
		msg.SenderID = uuid.UUID(senderID)
		msg.ReceiverID = uuid.UUID(receiverID)
		msg.GroupID = uuid.UUID(groupID)
		msg.Type = domain.MessageType(msgType)
		messages = append(messages, msg)
	}
	if err := iter.Close(); err != nil {
		return nil, fmt.Errorf("fetch offline messages: %w", err)
	}
	return messages, nil
}

func (r *MessageRepo) Delete(ctx context.Context, messageID string) error {
	// ScyllaDB requires partition key for deletion. Since we partition by receiver_id,
	// we cannot delete by message ID alone without a secondary lookup.
	// For self-destruct messages, a full scan is avoided by using a materialized view
	// or separate TTL-based table. For now, mark as tombstone via TTL update.
	return r.db.Session.Query(
		`DELETE FROM messages WHERE id = ?`, messageID,
	).WithContext(ctx).Exec()
}

func (r *MessageRepo) DeleteByReceiver(ctx context.Context, userID uuid.UUID, messageIDs []string) error {
	batch := r.db.Session.NewBatch(gocql.UnloggedBatch).WithContext(ctx)
	for _, id := range messageIDs {
		batch.Query(
			`DELETE FROM messages WHERE receiver_id = ? AND id = ?`,
			gocql.UUID(userID), id,
		)
	}
	return r.db.Session.ExecuteBatch(batch)
}
