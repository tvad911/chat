package storage

import (
	"context"
	"fmt"
	"io"
	"net/url"
	"time"

	"github.com/minio/minio-go/v7"
	"github.com/minio/minio-go/v7/pkg/credentials"
	"goshield-server/internal/config"
	"goshield-server/pkg/logger"
)

// MinIOStorage implements ports.FileStorage backed by MinIO (S3-compatible).
type MinIOStorage struct {
	client *minio.Client
	bucket string
	log    *logger.Logger
}

// NewMinIOStorage creates a new MinIO-backed file storage.
func NewMinIOStorage(ctx context.Context, cfg config.MinIOConfig, log *logger.Logger) (*MinIOStorage, error) {
	client, err := minio.New(cfg.Endpoint, &minio.Options{
		Creds:  credentials.NewStaticV4(cfg.AccessKey, cfg.SecretKey, ""),
		Secure: cfg.UseSSL,
	})
	if err != nil {
		return nil, fmt.Errorf("create minio client: %w", err)
	}

	// Ensure bucket exists
	exists, err := client.BucketExists(ctx, cfg.Bucket)
	if err != nil {
		return nil, fmt.Errorf("check bucket: %w", err)
	}
	if !exists {
		if err := client.MakeBucket(ctx, cfg.Bucket, minio.MakeBucketOptions{}); err != nil {
			return nil, fmt.Errorf("create bucket: %w", err)
		}
		log.Info("minio bucket created", "bucket", cfg.Bucket)
	}

	log.Info("minio connected", "endpoint", cfg.Endpoint, "bucket", cfg.Bucket)
	return &MinIOStorage{client: client, bucket: cfg.Bucket, log: log}, nil
}

func (s *MinIOStorage) GenerateUploadURL(ctx context.Context, objectKey string, contentType string, ttl time.Duration) (string, error) {
	reqParams := make(url.Values)
	reqParams.Set("Content-Type", contentType)

	presignedURL, err := s.client.PresignedPutObject(ctx, s.bucket, objectKey, ttl)
	if err != nil {
		return "", fmt.Errorf("generate upload url: %w", err)
	}
	return presignedURL.String(), nil
}

func (s *MinIOStorage) GenerateDownloadURL(ctx context.Context, objectKey string, ttl time.Duration) (string, error) {
	presignedURL, err := s.client.PresignedGetObject(ctx, s.bucket, objectKey, ttl, nil)
	if err != nil {
		return "", fmt.Errorf("generate download url: %w", err)
	}
	return presignedURL.String(), nil
}

func (s *MinIOStorage) Upload(ctx context.Context, objectKey string, reader io.Reader, size int64, contentType string) error {
	_, err := s.client.PutObject(ctx, s.bucket, objectKey, reader, size, minio.PutObjectOptions{
		ContentType: contentType,
	})
	return err
}

func (s *MinIOStorage) Delete(ctx context.Context, objectKey string) error {
	return s.client.RemoveObject(ctx, s.bucket, objectKey, minio.RemoveObjectOptions{})
}

func (s *MinIOStorage) Exists(ctx context.Context, objectKey string) (bool, error) {
	_, err := s.client.StatObject(ctx, s.bucket, objectKey, minio.StatObjectOptions{})
	if err != nil {
		// MinIO returns an error if the object doesn't exist
		errResp := minio.ToErrorResponse(err)
		if errResp.Code == "NoSuchKey" {
			return false, nil
		}
		return false, err
	}
	return true, nil
}
