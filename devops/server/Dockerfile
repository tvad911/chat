# ─── Stage 1: Build ───────────────────────────────
FROM golang:1.22-alpine AS builder

RUN apk add --no-cache git ca-certificates tzdata

WORKDIR /app

# Cache dependency downloads
COPY go.mod go.sum ./
RUN go mod download && go mod verify

# Copy source and build
COPY . .

# Proto files are already generated, no need to run protoc here
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -ldflags="-s -w -extldflags '-static'" \
    -o /server ./cmd/server

# ─── Stage 2: Runtime ─────────────────────────────
FROM alpine:3.20

RUN apk add --no-cache ca-certificates tzdata wget

# Non-root user for security
RUN adduser -D -u 1001 goshield
USER goshield

COPY --from=builder /server /usr/local/bin/server
COPY --from=builder /app/migrations /migrations

EXPOSE 50051 8080

HEALTHCHECK --interval=10s --timeout=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1

ENTRYPOINT ["server"]
