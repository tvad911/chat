package grpc

import (
	"github.com/google/uuid"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// parseUUID parses a UUID string and returns a gRPC InvalidArgument error on failure.
func parseUUID(s string) (uuid.UUID, error) {
	uid, err := uuid.Parse(s)
	if err != nil {
		return uuid.Nil, status.Errorf(codes.InvalidArgument, "invalid UUID: %s", s)
	}
	return uid, nil
}
