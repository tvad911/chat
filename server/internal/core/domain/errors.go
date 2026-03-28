package domain

import "errors"

// Sentinel errors for domain-level validation and business logic.
var (
	// Auth errors
	ErrUserNotFound      = errors.New("user not found")
	ErrUserAlreadyExists = errors.New("username already taken")
	ErrInvalidCredentials = errors.New("invalid credentials")
	ErrInvalid2FA        = errors.New("invalid 2FA code")
	ErrSessionExpired    = errors.New("session expired")
	ErrUnauthorized      = errors.New("unauthorized")

	// PreKey errors
	ErrPreKeyNotFound    = errors.New("prekey bundle not found")
	ErrPreKeysExhausted  = errors.New("one-time prekeys exhausted")

	// Group errors
	ErrGroupNotFound     = errors.New("group not found")
	ErrNotGroupMember    = errors.New("user is not a group member")
	ErrNotGroupAdmin     = errors.New("user is not a group admin")
	ErrAlreadyMember     = errors.New("user is already a group member")

	// Message errors
	ErrMessageNotFound   = errors.New("message not found")

	// File errors
	ErrFileTooLarge      = errors.New("file exceeds size limit")
	ErrFileNotFound      = errors.New("file not found")

	// General errors
	ErrInternal          = errors.New("internal server error")
	ErrRateLimited       = errors.New("rate limit exceeded")
)
