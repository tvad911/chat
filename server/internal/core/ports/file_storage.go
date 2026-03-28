package ports

import (
	"context"
	"io"
	"time"
)

// FileStorage handles encrypted file blob persistence (MinIO/S3).
type FileStorage interface {
	// GenerateUploadURL creates a presigned URL for the client to upload directly.
	GenerateUploadURL(ctx context.Context, objectKey string, contentType string, ttl time.Duration) (string, error)

	// GenerateDownloadURL creates a presigned URL for the client to download.
	GenerateDownloadURL(ctx context.Context, objectKey string, ttl time.Duration) (string, error)

	// Upload stores a file from a reader (used for server-side proxy uploads if needed).
	Upload(ctx context.Context, objectKey string, reader io.Reader, size int64, contentType string) error

	// Delete removes a file (used for expired self-destruct media).
	Delete(ctx context.Context, objectKey string) error

	// Exists checks if a file exists.
	Exists(ctx context.Context, objectKey string) (bool, error)
}
