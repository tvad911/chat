package middleware

import (
	"context"
	"strings"

	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"

	"goshield-server/internal/crypto"
)

type contextKey string

const UserIDKey contextKey = "user_id"

// AuthInterceptor is a gRPC unary interceptor that validates access tokens.
func AuthInterceptor(tokenService *crypto.TokenService) grpc.UnaryServerInterceptor {
	return func(
		ctx context.Context,
		req interface{},
		info *grpc.UnaryServerInfo,
		handler grpc.UnaryHandler,
	) (interface{}, error) {
		// Skip auth for public endpoints
		if isPublicEndpoint(info.FullMethod) {
			return handler(ctx, req)
		}

		token, err := extractToken(ctx)
		if err != nil {
			return nil, status.Errorf(codes.Unauthenticated, "missing token: %v", err)
		}

		claims, err := tokenService.ValidateToken(token)
		if err != nil {
			return nil, status.Errorf(codes.Unauthenticated, "invalid token: %v", err)
		}

		// Inject user_id into context for downstream handlers
		ctx = context.WithValue(ctx, UserIDKey, claims.UserID)
		return handler(ctx, req)
	}
}

// GetUserID extracts user_id from context (set by AuthInterceptor).
func GetUserID(ctx context.Context) (string, bool) {
	userID, ok := ctx.Value(UserIDKey).(string)
	return userID, ok
}

func extractToken(ctx context.Context) (string, error) {
	md, ok := metadata.FromIncomingContext(ctx)
	if !ok {
		return "", status.Error(codes.Unauthenticated, "no metadata")
	}

	values := md.Get("authorization")
	if len(values) == 0 {
		return "", status.Error(codes.Unauthenticated, "no authorization header")
	}

	// Expect "Bearer <token>"
	parts := strings.SplitN(values[0], " ", 2)
	if len(parts) != 2 || strings.ToLower(parts[0]) != "bearer" {
		return "", status.Error(codes.Unauthenticated, "invalid authorization format")
	}

	return parts[1], nil
}

// isPublicEndpoint returns true for endpoints that don't require authentication.
func isPublicEndpoint(method string) bool {
	publicMethods := []string{
		"/goshield.auth.AuthService/Register",
		"/goshield.auth.AuthService/LoginStep1",
		"/goshield.auth.AuthService/LoginStep2",
		"/goshield.auth.AuthService/Verify2FA",
	}
	for _, m := range publicMethods {
		if method == m {
			return true
		}
	}
	return false
}
