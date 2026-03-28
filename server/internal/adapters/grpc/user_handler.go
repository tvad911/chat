package grpc

import (
	"context"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "goshield-server/pkg/proto/gen/user"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/middleware"
)

// UserHandler implements the gRPC UserService.
type UserHandler struct {
	pb.UnimplementedUserServiceServer
	users ports.UserRepository
}

// NewUserHandler creates a new gRPC user handler.
func NewUserHandler(users ports.UserRepository) *UserHandler {
	return &UserHandler{users: users}
}

func (h *UserHandler) GetProfile(ctx context.Context, req *pb.GetProfileRequest) (*pb.UserProfile, error) {
	uid, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	user, err := h.users.GetByID(ctx, uid)
	if err != nil {
		if err == domain.ErrUserNotFound {
			return nil, status.Error(codes.NotFound, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}

	return userToProto(user), nil
}

func (h *UserHandler) UpdateProfile(ctx context.Context, req *pb.UpdateProfileRequest) (*pb.UserProfile, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	uid, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	user, err := h.users.GetByID(ctx, uid)
	if err != nil {
		return nil, status.Error(codes.NotFound, "user not found")
	}

	if req.DisplayName != "" {
		user.DisplayName = req.DisplayName
	}
	if req.AvatarUrl != "" {
		user.AvatarURL = req.AvatarUrl
	}

	if err := h.users.UpdateProfile(ctx, user); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	return userToProto(user), nil
}

func (h *UserHandler) SearchUsers(ctx context.Context, req *pb.SearchUsersRequest) (*pb.SearchUsersResponse, error) {
	limit := int(req.Limit)
	if limit <= 0 || limit > 50 {
		limit = 20
	}

	users, err := h.users.SearchByUsername(ctx, req.Query, limit)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	var profiles []*pb.UserProfile
	for _, u := range users {
		profiles = append(profiles, userToProto(u))
	}

	return &pb.SearchUsersResponse{Users: profiles}, nil
}

func userToProto(u *domain.User) *pb.UserProfile {
	return &pb.UserProfile{
		UserId:      u.ID.String(),
		Username:    u.Username,
		DisplayName: u.DisplayName,
		AvatarUrl:   u.AvatarURL,
		Status:      u.Status,
	}
}
