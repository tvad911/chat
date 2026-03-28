package domain

import (
	"time"

	"github.com/google/uuid"
)

// Message represents an encrypted message (the server never sees plaintext).
type Message struct {
	ID         string    `json:"id"`
	SenderID   uuid.UUID `json:"sender_id"`
	ReceiverID uuid.UUID `json:"receiver_id,omitempty"` // Empty for group messages
	GroupID    uuid.UUID `json:"group_id,omitempty"`    // Empty for direct messages
	CipherText []byte   `json:"-"`
	IV         []byte    `json:"-"`
	Type       MessageType `json:"type"`
	TTL        int32     `json:"ttl"` // 0 = permanent
	ReplyToID  string    `json:"reply_to_id,omitempty"`
	Timestamp  time.Time `json:"timestamp"`
}

type MessageType int32

const (
	MessageTypeText      MessageType = 0
	MessageTypeImage     MessageType = 1
	MessageTypeVideo     MessageType = 2
	MessageTypeAudio     MessageType = 3
	MessageTypeFile      MessageType = 4
	MessageTypeVoiceNote MessageType = 5
)

// AckStatus represents message delivery status.
type AckStatus int32

const (
	AckStatusSent      AckStatus = 0
	AckStatusDelivered AckStatus = 1
	AckStatusRead      AckStatus = 2
)

// MessageAck represents an acknowledgement for a message.
type MessageAck struct {
	MessageID string    `json:"message_id"`
	Status    AckStatus `json:"status"`
	Timestamp time.Time `json:"timestamp"`
}
