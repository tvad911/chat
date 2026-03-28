package domain

import (
	"time"

	"github.com/google/uuid"
)

// Session represents an authenticated session tied to a device.
type Session struct {
	Token    string    `json:"token"`
	UserID   uuid.UUID `json:"user_id"`
	DeviceID uuid.UUID `json:"device_id"`
}

// Device represents a registered device for a user.
type Device struct {
	ID         uuid.UUID `json:"id"`
	UserID     uuid.UUID `json:"user_id"`
	DeviceName string    `json:"device_name"`
	Platform   string    `json:"platform"` // android, windows, linux
	PushToken  string    `json:"push_token,omitempty"`
	LastActive time.Time `json:"last_active"`
	CreatedAt  time.Time `json:"created_at"`
}
