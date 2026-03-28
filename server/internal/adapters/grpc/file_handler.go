package grpc

import (
	"context"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "goshield-server/pkg/proto/gen/file"
	"goshield-server/internal/core/services"
)

// FileHandler implements the gRPC FileService.
type FileHandler struct {
	pb.UnimplementedFileServiceServer
	svc *services.FileService
}

// NewFileHandler creates a new gRPC file handler.
func NewFileHandler(svc *services.FileService) *FileHandler {
	return &FileHandler{svc: svc}
}

func (h *FileHandler) RequestUpload(ctx context.Context, req *pb.RequestUploadRequest) (*pb.RequestUploadResponse, error) {
	uploadURL, fileID, err := h.svc.RequestUpload(ctx, req.ContentType)
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	return &pb.RequestUploadResponse{
		UploadUrl: uploadURL,
		FileId:    fileID,
	}, nil
}

func (h *FileHandler) ConfirmUpload(ctx context.Context, req *pb.ConfirmUploadRequest) (*pb.ConfirmUploadResponse, error) {
	downloadURL, err := h.svc.ConfirmUpload(ctx, req.FileId)
	if err != nil {
		return nil, status.Error(codes.NotFound, err.Error())
	}
	return &pb.ConfirmUploadResponse{DownloadUrl: downloadURL}, nil
}

func (h *FileHandler) GetDownloadURL(ctx context.Context, req *pb.GetDownloadURLRequest) (*pb.GetDownloadURLResponse, error) {
	downloadURL, err := h.svc.GetDownloadURL(ctx, req.FileId)
	if err != nil {
		return nil, status.Error(codes.NotFound, err.Error())
	}
	return &pb.GetDownloadURLResponse{DownloadUrl: downloadURL}, nil
}
