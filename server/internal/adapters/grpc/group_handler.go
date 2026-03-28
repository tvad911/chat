package grpc

import (
	"context"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "goshield-server/pkg/proto/gen/group"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/services"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/middleware"

	"github.com/google/uuid"
)

// GroupHandler implements the gRPC GroupService.
type GroupHandler struct {
	pb.UnimplementedGroupServiceServer
	svc   *services.GroupService
	users ports.UserRepository
}

// NewGroupHandler creates a new gRPC group handler.
func NewGroupHandler(svc *services.GroupService, users ports.UserRepository) *GroupHandler {
	return &GroupHandler{svc: svc, users: users}
}

func (h *GroupHandler) CreateGroup(ctx context.Context, req *pb.CreateGroupRequest) (*pb.GroupInfo, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	creatorUID, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	var memberIDs []uuid.UUID
	for _, id := range req.MemberIds {
		uid, err := parseUUID(id)
		if err != nil {
			return nil, err
		}
		memberIDs = append(memberIDs, uid)
	}

	group, err := h.svc.CreateGroup(ctx, req.Name, creatorUID, memberIDs)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.GroupInfo{
		GroupId:   group.ID.String(),
		Name:     group.Name,
		AvatarUrl: group.AvatarURL,
		CreatorId: group.CreatorID.String(),
		MemberCount: int32(len(memberIDs) + 1),
	}, nil
}

func (h *GroupHandler) GetGroup(ctx context.Context, req *pb.GetGroupRequest) (*pb.GroupInfo, error) {
	uid, err := parseUUID(req.GroupId)
	if err != nil {
		return nil, err
	}

	group, err := h.svc.GetGroup(ctx, uid)
	if err != nil {
		if err == domain.ErrGroupNotFound {
			return nil, status.Error(codes.NotFound, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}

	members, _ := h.svc.GetMembers(ctx, uid)

	return &pb.GroupInfo{
		GroupId:     group.ID.String(),
		Name:       group.Name,
		AvatarUrl:  group.AvatarURL,
		CreatorId:  group.CreatorID.String(),
		MemberCount: int32(len(members)),
	}, nil
}

func (h *GroupHandler) AddMember(ctx context.Context, req *pb.AddMemberRequest) (*pb.AddMemberResponse, error) {
	requesterID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	rUID, err := parseUUID(requesterID)
	if err != nil {
		return nil, err
	}
	gUID, err := parseUUID(req.GroupId)
	if err != nil {
		return nil, err
	}
	uUID, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	if err := h.svc.AddMember(ctx, gUID, rUID, uUID); err != nil {
		if err == domain.ErrNotGroupAdmin {
			return nil, status.Error(codes.PermissionDenied, err.Error())
		}
		if err == domain.ErrAlreadyMember {
			return nil, status.Error(codes.AlreadyExists, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.AddMemberResponse{}, nil
}

func (h *GroupHandler) RemoveMember(ctx context.Context, req *pb.RemoveMemberRequest) (*pb.RemoveMemberResponse, error) {
	requesterID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	rUID, err := parseUUID(requesterID)
	if err != nil {
		return nil, err
	}
	gUID, err := parseUUID(req.GroupId)
	if err != nil {
		return nil, err
	}
	uUID, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	if err := h.svc.RemoveMember(ctx, gUID, rUID, uUID); err != nil {
		if err == domain.ErrNotGroupAdmin {
			return nil, status.Error(codes.PermissionDenied, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.RemoveMemberResponse{}, nil
}

func (h *GroupHandler) GetMembers(ctx context.Context, req *pb.GetMembersRequest) (*pb.GetMembersResponse, error) {
	gUID, err := parseUUID(req.GroupId)
	if err != nil {
		return nil, err
	}

	members, err := h.svc.GetMembers(ctx, gUID)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	var infos []*pb.MemberInfo
	for _, m := range members {
		user, _ := h.users.GetByID(ctx, m.UserID)
		info := &pb.MemberInfo{
			UserId: m.UserID.String(),
			Role:   m.Role,
		}
		if user != nil {
			info.Username = user.Username
			info.DisplayName = user.DisplayName
		}
		infos = append(infos, info)
	}

	return &pb.GetMembersResponse{Members: infos}, nil
}

func (h *GroupHandler) GetUserGroups(ctx context.Context, req *pb.GetUserGroupsRequest) (*pb.GetUserGroupsResponse, error) {
	uid, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	groups, err := h.svc.GetUserGroups(ctx, uid)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	var infos []*pb.GroupInfo
	for _, g := range groups {
		infos = append(infos, &pb.GroupInfo{
			GroupId:   g.ID.String(),
			Name:     g.Name,
			AvatarUrl: g.AvatarURL,
			CreatorId: g.CreatorID.String(),
		})
	}

	return &pb.GetUserGroupsResponse{Groups: infos}, nil
}
