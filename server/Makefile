.PHONY: build run proto clean test lint migrate-up migrate-down

# ─── Variables ─────────────────────────────────────
BINARY_NAME=goshield-server
PROTO_DIR=pkg/proto
PROTO_GEN_DIR=pkg/proto/gen

# ─── Build ─────────────────────────────────────────
build:
	@echo "Building $(BINARY_NAME)..."
	go build -ldflags="-s -w" -o bin/$(BINARY_NAME) ./cmd/server

run:
	go run ./cmd/server

# ─── Proto Generation ──────────────────────────────
proto:
	@echo "Generating protobuf code..."
	@mkdir -p $(PROTO_GEN_DIR)
	protoc \
		--proto_path=$(PROTO_DIR) \
		--go_out=$(PROTO_GEN_DIR) --go_opt=paths=source_relative \
		--go-grpc_out=$(PROTO_GEN_DIR) --go-grpc_opt=paths=source_relative \
		$(PROTO_DIR)/*.proto
	@echo "Proto generation complete."

# ─── Database Migrations ──────────────────────────
migrate-up:
	migrate -path migrations -database "$$DATABASE_URL" up

migrate-down:
	migrate -path migrations -database "$$DATABASE_URL" down 1

migrate-create:
	@read -p "Migration name: " name; \
	migrate create -ext sql -dir migrations -seq $$name

# ─── Testing ──────────────────────────────────────
test:
	go test -v -race ./...

test-cover:
	go test -v -race -coverprofile=coverage.out ./...
	go tool cover -html=coverage.out -o coverage.html

# ─── Lint ─────────────────────────────────────────
lint:
	golangci-lint run ./...

# ─── Clean ────────────────────────────────────────
clean:
	rm -rf bin/ $(PROTO_GEN_DIR) coverage.out coverage.html

# ─── Docker ───────────────────────────────────────
docker-build:
	docker build -t $(BINARY_NAME):latest -f ../devops/server/Dockerfile .

# ─── Dependencies ────────────────────────────────
deps:
	go mod tidy
	go mod verify

# ─── All ──────────────────────────────────────────
all: deps proto lint test build
