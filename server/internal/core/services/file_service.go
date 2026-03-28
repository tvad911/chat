package services

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"goshield-server/internal/core/ports"
	"goshield-server/pkg/logger"
)

// FileService handles encrypted file upload/download via presigned URLs.
type FileService struct {
	storage ports.FileStorage
	log     *logger.Logger
}

// NewFileService creates a new FileService.
func NewFileService(storage ports.FileStorage, log *logger.Logger) *FileService {
	return &FileService{storage: storage, log: log}
}

// RequestUpload generates a presigned upload URL. The client uploads the
// encrypted blob directly to MinIO — the server never sees the file content.
func (s *FileService) RequestUpload(ctx context.Context, contentType string) (uploadURL, fileID string, err error) {
	fileID = uuid.New().String()
	objectKey := fmt.Sprintf("files/%s", fileID)

	uploadURL, err = s.storage.GenerateUploadURL(ctx, objectKey, contentType, 15*time.Minute)
	if err != nil {
		return "", "", fmt.Errorf("generate upload URL: %w", err)
	}

	s.log.Debug("upload URL generated", "file_id", fileID)
	return uploadURL, fileID, nil
}

// ConfirmUpload verifies that a file was successfully uploaded and returns a download URL.
func (s *FileService) ConfirmUpload(ctx context.Context, fileID string) (downloadURL string, err error) {
	objectKey := fmt.Sprintf("files/%s", fileID)

	exists, err := s.storage.Exists(ctx, objectKey)
	if err != nil || !exists {
		return "", fmt.Errorf("file not found: %s", fileID)
	}

	downloadURL, err = s.storage.GenerateDownloadURL(ctx, objectKey, 24*time.Hour)
	if err != nil {
		return "", fmt.Errorf("generate download URL: %w", err)
	}

	return downloadURL, nil
}

// GetDownloadURL generates a presigned download URL for an existing file.
func (s *FileService) GetDownloadURL(ctx context.Context, fileID string) (string, error) {
	objectKey := fmt.Sprintf("files/%s", fileID)
	return s.storage.GenerateDownloadURL(ctx, objectKey, 1*time.Hour)
}

// DeleteFile removes a file (used for self-destruct media cleanup).
func (s *FileService) DeleteFile(ctx context.Context, fileID string) error {
	objectKey := fmt.Sprintf("files/%s", fileID)
	return s.storage.Delete(ctx, objectKey)
}
