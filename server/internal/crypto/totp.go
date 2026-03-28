package crypto

import (
	"fmt"
	"time"

	"github.com/pquerna/otp"
	"github.com/pquerna/otp/totp"
)

// TOTPService handles TOTP-based two-factor authentication.
type TOTPService struct{}

// NewTOTPService creates a new TOTPService.
func NewTOTPService() *TOTPService {
	return &TOTPService{}
}

// Generate creates a new TOTP secret and QR code URI for a user.
func (s *TOTPService) Generate(username, issuer string) (secret, qrURI string, err error) {
	key, err := totp.Generate(totp.GenerateOpts{
		Issuer:      issuer,
		AccountName: username,
		Period:      30,
		Digits:      otp.DigitsSix,
		Algorithm:   otp.AlgorithmSHA1,
	})
	if err != nil {
		return "", "", fmt.Errorf("generate TOTP key: %w", err)
	}

	return key.Secret(), key.URL(), nil
}

// Verify checks if a TOTP code is valid for the given secret.
func (s *TOTPService) Verify(secret, code string) bool {
	valid, _ := totp.ValidateCustom(code, secret, time.Now(), totp.ValidateOpts{
		Period:    30,
		Digits:   otp.DigitsSix,
		Algorithm: otp.AlgorithmSHA1,
		Skew:     1, // Allow 1 period of clock skew
	})
	return valid
}
