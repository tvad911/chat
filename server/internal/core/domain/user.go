package domain

import (
	"time"

	"github.com/google/uuid"
)

// User represents a registered user in the system.
type User struct {
	ID          uuid.UUID `json:"id"`
	Username    string    `json:"username"`
	DisplayName string    `json:"display_name"`
	SRPSalt     []byte    `json:"-"` // Never expose in API responses
	SRPVerifier []byte    `json:"-"`
	TOTPSecret  string    `json:"-"`
	IdentityKey []byte    `json:"identity_key,omitempty"`
	AvatarURL   string    `json:"avatar_url,omitempty"`
	Status      string    `json:"status"` // active, suspended, deleted
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
}

const (
	UserStatusActive    = "active"
	UserStatusSuspended = "suspended"
	UserStatusDeleted   = "deleted"
)

// Has2FA returns true if the user has set up TOTP-based 2FA.
func (u *User) Has2FA() bool {
	return u.TOTPSecret != ""
}
