package grpc

import (
	"context"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "goshield-server/pkg/proto/gen/auth"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/services"
	"goshield-server/pkg/middleware"
)

// AuthHandler implements the gRPC AuthService.
type AuthHandler struct {
	pb.UnimplementedAuthServiceServer
	svc *services.AuthService
}

// NewAuthHandler creates a new gRPC auth handler.
func NewAuthHandler(svc *services.AuthService) *AuthHandler {
	return &AuthHandler{svc: svc}
}

func (h *AuthHandler) Register(ctx context.Context, req *pb.RegisterRequest) (*pb.RegisterResponse, error) {
	user, err := h.svc.Register(ctx, req.Username, req.DisplayName, req.SrpSalt, req.SrpVerifier)
	if err != nil {
		if err == domain.ErrUserAlreadyExists {
			return nil, status.Error(codes.AlreadyExists, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.RegisterResponse{UserId: user.ID.String()}, nil
}

func (h *AuthHandler) LoginStep1(ctx context.Context, req *pb.LoginStep1Request) (*pb.LoginStep1Response, error) {
	salt, ephemeral, err := h.svc.LoginStep1(ctx, req.Username)
	if err != nil {
		if err == domain.ErrUserNotFound {
			return nil, status.Error(codes.NotFound, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.LoginStep1Response{
		SrpSalt:         salt,
		ServerEphemeral: ephemeral,
	}, nil
}

func (h *AuthHandler) LoginStep2(ctx context.Context, req *pb.LoginStep2Request) (*pb.LoginStep2Response, error) {
	token, proof, requires2FA, err := h.svc.LoginStep2(ctx, req.Username, req.ClientEphemeral, req.ClientProof)
	if err != nil {
		if err == domain.ErrUserNotFound || err == domain.ErrInvalidCredentials {
			return nil, status.Error(codes.Unauthenticated, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.LoginStep2Response{
		ServerProof:  proof,
		SessionToken: token,
		Requires_2Fa: requires2FA,
	}, nil
}

func (h *AuthHandler) Verify2FA(ctx context.Context, req *pb.Verify2FARequest) (*pb.TokenResponse, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	uid, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	token, err := h.svc.Verify2FA(ctx, uid, req.TotpCode)
	if err != nil {
		if err == domain.ErrInvalid2FA {
			return nil, status.Error(codes.Unauthenticated, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.TokenResponse{AccessToken: token}, nil
}

func (h *AuthHandler) Setup2FA(ctx context.Context, req *pb.Setup2FARequest) (*pb.Setup2FAResponse, error) {
	uid, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	secret, qrURI, err := h.svc.Setup2FA(ctx, uid, "GoShield")
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.Setup2FAResponse{TotpSecret: secret, QrUri: qrURI}, nil
}

func (h *AuthHandler) RefreshToken(ctx context.Context, req *pb.RefreshTokenRequest) (*pb.TokenResponse, error) {
	// Refresh token validation is handled at the service layer
	// For now, return unimplemented until refresh token logic is added to AuthService
	return nil, status.Error(codes.Unimplemented, "refresh token not yet implemented")
}
