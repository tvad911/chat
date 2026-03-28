package domain

import "github.com/google/uuid"

// PreKeyBundle holds the public key material needed to establish an E2EE session.
type PreKeyBundle struct {
	UserID        uuid.UUID     `json:"user_id"`
	IdentityKey   []byte        `json:"identity_key"`
	SignedPreKey  SignedPreKey   `json:"signed_prekey"`
	OneTimePreKey *OneTimePreKey `json:"one_time_prekey,omitempty"` // nil if exhausted
}

// SignedPreKey is a semi-permanent pre-key signed by the identity key.
type SignedPreKey struct {
	KeyID     uint32 `json:"key_id"`
	PublicKey []byte `json:"public_key"`
	Signature []byte `json:"signature"`
}

// OneTimePreKey is a single-use pre-key consumed during session establishment.
type OneTimePreKey struct {
	KeyID     uint32 `json:"key_id"`
	PublicKey []byte `json:"public_key"`
}
