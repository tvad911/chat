package grpc

import (
	"context"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "goshield-server/pkg/proto/gen/prekey"
	"goshield-server/internal/core/domain"
	"goshield-server/internal/core/services"
	"goshield-server/pkg/middleware"
)

// PreKeyHandler implements the gRPC PreKeyService.
type PreKeyHandler struct {
	pb.UnimplementedPreKeyServiceServer
	svc *services.PreKeyService
}

// NewPreKeyHandler creates a new gRPC pre-key handler.
func NewPreKeyHandler(svc *services.PreKeyService) *PreKeyHandler {
	return &PreKeyHandler{svc: svc}
}

func (h *PreKeyHandler) UploadPreKeys(ctx context.Context, req *pb.UploadPreKeysRequest) (*pb.UploadPreKeysResponse, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	uid, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	// Store identity key
	signedKey := &domain.SignedPreKey{
		KeyID:     req.SignedPrekey.KeyId,
		PublicKey: req.SignedPrekey.PublicKey,
		Signature: req.SignedPrekey.Signature,
	}

	var oneTimeKeys []domain.OneTimePreKey
	for _, k := range req.OneTimePrekeys {
		oneTimeKeys = append(oneTimeKeys, domain.OneTimePreKey{
			KeyID:     k.KeyId,
			PublicKey: k.PublicKey,
		})
	}

	if err := h.svc.UploadPreKeys(ctx, uid, req.IdentityKey, signedKey, oneTimeKeys); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.UploadPreKeysResponse{}, nil
}

func (h *PreKeyHandler) FetchPreKeyBundle(ctx context.Context, req *pb.FetchPreKeyBundleRequest) (*pb.PreKeyBundle, error) {
	uid, err := parseUUID(req.UserId)
	if err != nil {
		return nil, err
	}

	bundle, err := h.svc.FetchBundle(ctx, uid)
	if err != nil {
		if err == domain.ErrPreKeyNotFound {
			return nil, status.Error(codes.NotFound, err.Error())
		}
		return nil, status.Error(codes.Internal, err.Error())
	}

	resp := &pb.PreKeyBundle{
		UserId:      bundle.UserID.String(),
		IdentityKey: bundle.IdentityKey,
		SignedPrekey: &pb.SignedPreKey{
			KeyId:     bundle.SignedPreKey.KeyID,
			PublicKey: bundle.SignedPreKey.PublicKey,
			Signature: bundle.SignedPreKey.Signature,
		},
	}
	if bundle.OneTimePreKey != nil {
		resp.OneTimePrekey = &pb.OneTimePreKey{
			KeyId:     bundle.OneTimePreKey.KeyID,
			PublicKey: bundle.OneTimePreKey.PublicKey,
		}
	}

	return resp, nil
}

func (h *PreKeyHandler) ReplenishPreKeys(ctx context.Context, req *pb.ReplenishPreKeysRequest) (*pb.ReplenishPreKeysResponse, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	uid, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	var keys []domain.OneTimePreKey
	for _, k := range req.OneTimePrekeys {
		keys = append(keys, domain.OneTimePreKey{
			KeyID:     k.KeyId,
			PublicKey: k.PublicKey,
		})
	}

	if err := h.svc.ReplenishPreKeys(ctx, uid, keys); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.ReplenishPreKeysResponse{}, nil
}

func (h *PreKeyHandler) GetPreKeyCount(ctx context.Context, _ *pb.GetPreKeyCountRequest) (*pb.GetPreKeyCountResponse, error) {
	userID, ok := middleware.GetUserID(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing user_id")
	}

	uid, err := parseUUID(userID)
	if err != nil {
		return nil, err
	}

	count, err := h.svc.GetPreKeyCount(ctx, uid)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	return &pb.GetPreKeyCountResponse{Count: int32(count)}, nil
}
