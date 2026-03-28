package crypto

import (
	"crypto/rand"
	"crypto/sha256"
	"errors"
	"math/big"
)

// SRP-6a (Secure Remote Password) server-side logic.
//
// The server NEVER stores the user's actual password.
// Instead it stores:
//   - salt: random bytes generated at registration
//   - verifier: g^x mod N where x = H(salt | password)
//
// Login flow:
//   1. Client sends username → Server replies with salt + server_ephemeral (B)
//   2. Client computes proof (M1) → Server verifies → replies with server_proof (M2)
//   3. Both sides now share a session key without the password ever being transmitted.

// SRP-6a parameters: 2048-bit prime (RFC 5054 Appendix A)
var (
	// N is the 2048-bit safe prime
	srpN, _ = new(big.Int).SetString(
		"AC6BDB41324A9A9BF166DE5E1389582FAF72B6651987EE07FC3192943DB56050"+
			"A37329CBB4A099ED8193E0757767A13DD52312AB4B03310DCD7F48A9DA04FD50"+
			"E8083969EDB767B0CF6095179A163AB3661A05FBD5FAAAE82918A9962F0B93B8"+
			"55F97993EC975EEAA80D740ADBF4FF747359D041D5C33EA71D281E446B14773B"+
			"CA97B43A23FB801676BD207A436C6481F1D2B9078717461A5B9D32E688F87748"+
			"544523B524B0D57D5EA77A2775D2ECFA032CFBDBF52FB3786160279004E57AE6"+
			"AF874E7303CE53299CCC041C7BC308D82A5698F3A8D0C38271AE35F8E9DBFBB6"+
			"94B5C803D89F7AE435DE236D525F54759B65E372FCD68EF20FA7111F9E4AFF73",
		16,
	)
	// g is the generator
	srpG = big.NewInt(2)
	// k = H(N, g) — multiplier parameter
	srpK *big.Int
)

func init() {
	h := sha256.New()
	h.Write(padTo(srpN, 256))
	h.Write(padTo(srpG, 256))
	srpK = new(big.Int).SetBytes(h.Sum(nil))
}

// SRPGenerateSalt generates a random salt for SRP registration.
func SRPGenerateSalt() ([]byte, error) {
	return GenerateRandomBytes(32)
}

// SRPComputeVerifier computes v = g^x mod N, where x = H(salt | password).
// Called during registration.
func SRPComputeVerifier(salt []byte, password string) []byte {
	x := computeX(salt, password)
	v := new(big.Int).Exp(srpG, x, srpN)
	return v.Bytes()
}

// SRPServerEphemeral generates the server's ephemeral key pair.
// B = kv + g^b mod N, where b is a random private value.
func SRPServerEphemeral(verifier []byte) (serverEphemeral, serverPrivate []byte, err error) {
	v := new(big.Int).SetBytes(verifier)

	// Generate random private value b
	b, err := rand.Int(rand.Reader, srpN)
	if err != nil {
		return nil, nil, err
	}

	// B = kv + g^b mod N
	kv := new(big.Int).Mul(srpK, v)
	gb := new(big.Int).Exp(srpG, b, srpN)
	B := new(big.Int).Add(kv, gb)
	B.Mod(B, srpN)

	// B must not be zero mod N
	if B.Sign() == 0 {
		return nil, nil, errors.New("srp: invalid server ephemeral (B == 0)")
	}

	return B.Bytes(), b.Bytes(), nil
}

// SRPVerifyClientProof verifies the client's proof (M1) during login.
// Returns the server proof (M2) and shared session key if verification succeeds.
func SRPVerifyClientProof(
	verifier []byte,
	clientEphemeral []byte, // A
	serverEphemeral []byte, // B
	serverPrivate []byte, // b
	clientProof []byte, // M1
	salt []byte,
	username string,
) (serverProof []byte, sessionKey []byte, err error) {
	A := new(big.Int).SetBytes(clientEphemeral)
	B := new(big.Int).SetBytes(serverEphemeral)
	b := new(big.Int).SetBytes(serverPrivate)
	v := new(big.Int).SetBytes(verifier)

	// A must not be zero mod N
	aModN := new(big.Int).Mod(A, srpN)
	if aModN.Sign() == 0 {
		return nil, nil, errors.New("srp: invalid client ephemeral (A mod N == 0)")
	}

	// Step 1: u = H(A, B)
	u := computeU(A, B)
	if u.Sign() == 0 {
		return nil, nil, errors.New("srp: invalid u (u == 0)")
	}

	// Step 2: S = (A * v^u)^b mod N
	vu := new(big.Int).Exp(v, u, srpN)
	avu := new(big.Int).Mul(A, vu)
	avu.Mod(avu, srpN)
	S := new(big.Int).Exp(avu, b, srpN)

	// Step 3: K = H(S)
	K := hashBytes(S.Bytes())

	// Step 4: Compute expected M1 = H(H(N) XOR H(g), H(username), salt, A, B, K)
	expectedM1 := computeM1(username, salt, A, B, K)

	// Step 5: Verify
	if !constantTimeEqual(clientProof, expectedM1) {
		return nil, nil, errors.New("srp: client proof verification failed")
	}

	// Step 6: M2 = H(A, M1, K) as server proof
	M2 := computeM2(A, expectedM1, K)

	return M2, K, nil
}

// ─── Internal helpers ──────────────────────────────

func computeX(salt []byte, password string) *big.Int {
	h := sha256.New()
	h.Write(salt)
	h.Write([]byte(password))
	return new(big.Int).SetBytes(h.Sum(nil))
}

func computeU(A, B *big.Int) *big.Int {
	h := sha256.New()
	h.Write(padTo(A, 256))
	h.Write(padTo(B, 256))
	return new(big.Int).SetBytes(h.Sum(nil))
}

func computeM1(username string, salt []byte, A, B *big.Int, K []byte) []byte {
	// M1 = H(H(N) XOR H(g), H(username), salt, A, B, K)
	hN := hashBytes(srpN.Bytes())
	hG := hashBytes(srpG.Bytes())

	// XOR H(N) and H(g)
	xor := make([]byte, len(hN))
	for i := range hN {
		xor[i] = hN[i] ^ hG[i]
	}

	hUser := hashBytes([]byte(username))

	h := sha256.New()
	h.Write(xor)
	h.Write(hUser)
	h.Write(salt)
	h.Write(A.Bytes())
	h.Write(B.Bytes())
	h.Write(K)
	return h.Sum(nil)
}

func computeM2(A *big.Int, M1, K []byte) []byte {
	h := sha256.New()
	h.Write(A.Bytes())
	h.Write(M1)
	h.Write(K)
	return h.Sum(nil)
}

func hashBytes(data []byte) []byte {
	h := sha256.Sum256(data)
	return h[:]
}

// padTo pads a big.Int to the specified byte length (left-padded with zeros).
func padTo(n *big.Int, length int) []byte {
	b := n.Bytes()
	if len(b) >= length {
		return b
	}
	padded := make([]byte, length)
	copy(padded[length-len(b):], b)
	return padded
}

// constantTimeEqual performs a constant-time comparison of two byte slices.
func constantTimeEqual(a, b []byte) bool {
	if len(a) != len(b) {
		return false
	}
	var result byte
	for i := range a {
		result |= a[i] ^ b[i]
	}
	return result == 0
}
