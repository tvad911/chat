# GoShield Chat — Detailed Implementation Plan

> Dựa trên [plan.md](file:///home/anhduong/docker/rust/chat/plan.md).
> 3 thư mục: `server/` (Go), `client/` (Flutter), `devops/` (Docker + Infra).

---

## Mục lục

1. [Tổng quan kiến trúc](#1-tổng-quan-kiến-trúc)
2. [Server — Chi tiết](#2-server--chi-tiết)
3. [Client — Chi tiết](#3-client--chi-tiết)
4. [DevOps — Chi tiết](#4-devops--chi-tiết)
5. [Shared: Proto Definitions](#5-shared-proto-definitions)
6. [Database Schemas](#6-database-schemas)
7. [Roadmap theo Phase](#7-roadmap-theo-phase)
8. [Dependency Graph](#8-dependency-graph)

---

## 1. Tổng quan kiến trúc

```mermaid
graph TB
    subgraph Client ["client/ (Flutter)"]
        UI[UI Layer]
        BLoC[State Mgmt - BLoC/Riverpod]
        CryptoC[Crypto Module]
        LocalDB[SQLCipher]
        gRPCC[gRPC Client]
        WSC[WebSocket Client]
    end

    subgraph Server ["server/ (Go)"]
        gRPCS[gRPC Server]
        WSS[WebSocket Server]
        Auth[Auth Service]
        Chat[Chat Service]
        Crypto[Crypto Module]
        Repo[Repository Layer]
    end

    subgraph Infra ["devops/"]
        PG[(PostgreSQL)]
        Scylla[(ScyllaDB)]
        RD[(Redis)]
        Minio[(MinIO)]
        TURN[TURN/STUN Server]
    end

    UI --> BLoC --> CryptoC --> LocalDB
    BLoC --> gRPCC --> gRPCS
    BLoC --> WSC --> WSS
    gRPCS --> Auth --> Repo
    WSS --> Chat --> Repo
    Repo --> PG
    Repo --> Scylla
    Repo --> RD
    Repo --> Minio
```

---

## 2. Server — Chi tiết

### 2.1 — Cấu trúc thư mục

```text
server/
├── cmd/
│   └── server/
│       └── main.go                    # Entry point, wire dependencies
├── internal/
│   ├── config/
│   │   └── config.go                  # Struct Config, load từ env/yaml
│   ├── core/
│   │   ├── domain/
│   │   │   ├── user.go                # User entity
│   │   │   ├── message.go             # Message entity (encrypted blob)
│   │   │   ├── group.go               # Group entity
│   │   │   ├── session.go             # Session / Device entity
│   │   │   ├── prekey.go              # PreKey bundle entity
│   │   │   └── errors.go              # Domain-specific errors
│   │   ├── ports/
│   │   │   ├── user_repo.go           # Interface: UserRepository
│   │   │   ├── message_repo.go        # Interface: MessageRepository
│   │   │   ├── group_repo.go          # Interface: GroupRepository
│   │   │   ├── prekey_repo.go         # Interface: PreKeyRepository
│   │   │   ├── session_store.go       # Interface: SessionStore (Redis)
│   │   │   ├── file_storage.go        # Interface: FileStorage (MinIO)
│   │   │   └── pubsub.go             # Interface: PubSub (Redis)
│   │   └── services/
│   │       ├── auth_service.go        # Register, Login (SRP), 2FA verify
│   │       ├── chat_service.go        # Send/Receive message routing
│   │       ├── group_service.go       # Create/Join/Leave group, Sender Keys
│   │       ├── prekey_service.go      # Upload/Fetch PreKey bundles
│   │       └── file_service.go        # Upload/Download encrypted files
│   ├── adapters/
│   │   ├── grpc/
│   │   │   ├── server.go              # gRPC server bootstrap
│   │   │   ├── auth_handler.go        # gRPC: Register, Login, Verify2FA
│   │   │   ├── prekey_handler.go      # gRPC: UploadPreKeys, FetchPreKeyBundle
│   │   │   ├── user_handler.go        # gRPC: GetProfile, UpdateProfile, SearchUser
│   │   │   └── file_handler.go        # gRPC: GetUploadURL, ConfirmUpload
│   │   ├── ws/
│   │   │   ├── server.go              # WebSocket upgrade + connection manager
│   │   │   ├── hub.go                 # Hub: quản lý tất cả connections
│   │   │   ├── client.go              # Client connection: read/write pump
│   │   │   └── handler.go             # Route incoming WS messages
│   │   ├── repository/
│   │   │   ├── postgres/
│   │   │   │   ├── db.go              # Connection pool (pgxpool)
│   │   │   │   ├── user_repo.go       # Implement UserRepository
│   │   │   │   ├── group_repo.go      # Implement GroupRepository
│   │   │   │   └── prekey_repo.go     # Implement PreKeyRepository
│   │   │   ├── scylla/
│   │   │   │   ├── db.go              # gocql session
│   │   │   │   └── message_repo.go    # Implement MessageRepository
│   │   │   └── redis/
│   │   │       ├── client.go          # Redis connection
│   │   │       ├── session_store.go   # Implement SessionStore
│   │   │       └── pubsub.go          # Implement PubSub
│   │   └── storage/
│   │       └── minio.go               # Implement FileStorage (MinIO SDK)
│   └── crypto/
│       ├── srp.go                     # SRP-6a: server-side verifier logic
│       ├── totp.go                    # TOTP 2FA: generate secret, verify code
│       └── token.go                   # JWT / PASETO token issue & validate
├── pkg/
│   ├── logger/
│   │   └── logger.go                  # Structured logging (zerolog / slog)
│   ├── middleware/
│   │   ├── auth.go                    # gRPC interceptor: validate token
│   │   └── ratelimit.go              # Rate limiting interceptor
│   └── proto/
│       ├── auth.proto
│       ├── chat.proto
│       ├── user.proto
│       ├── group.proto
│       ├── prekey.proto
│       ├── file.proto
│       └── gen/                       # Generated Go code (protoc output)
├── migrations/
│   ├── 001_create_users.up.sql
│   ├── 001_create_users.down.sql
│   ├── 002_create_groups.up.sql
│   ├── 002_create_groups.down.sql
│   ├── 003_create_prekeys.up.sql
│   └── 003_create_prekeys.down.sql
├── go.mod
├── go.sum
├── Makefile                           # build, proto-gen, migrate, test
└── .env.example
```

### 2.2 — Chi tiết từng Service

#### `AuthService`

| Method | Input | Output | Mô tả |
|---|---|---|---|
| `Register` | username, srp_salt, srp_verifier | user_id, status | Tạo user mới, lưu SRP verifier (KHÔNG lưu password) |
| `LoginStep1` | username | srp_salt, server_ephemeral (B) | Server gửi salt + ephemeral cho client tính proof |
| `LoginStep2` | username, client_ephemeral (A), client_proof (M1) | session_token, requires_2fa | Verify SRP proof, trả token hoặc yêu cầu 2FA |
| `Verify2FA` | user_id, totp_code | session_token | Verify TOTP code, trả session token chính thức |
| `Setup2FA` | user_id | totp_secret, qr_uri | Generate TOTP secret cho user lần đầu |

#### `ChatService`

| Method | Input | Output | Mô tả |
|---|---|---|---|
| `SendMessage` | EncryptedMessage (via WS) | ack_id, status | Route message: online → push WS, offline → queue ScyllaDB |
| `FetchOffline` | user_id, last_seq | []EncryptedMessage | Lấy các tin nhắn chờ từ ScyllaDB |
| `Ack` | message_id, status (delivered/read) | — | Cập nhật trạng thái message |
| `DeleteMessage` | message_id | — | Xóa message (self-destruct trigger) |

#### `PreKeyService`

| Method | Input | Output | Mô tả |
|---|---|---|---|
| `UploadPreKeys` | identity_key, signed_prekey, [one_time_prekeys] | status | Client upload bộ key lên server |
| `FetchPreKeyBundle` | target_user_id | PreKeyBundle | Lấy key bundle của user khác để thiết lập session |
| `ReplenishPreKeys` | [one_time_prekeys] | status | Bổ sung one-time prekeys khi gần hết |

#### `GroupService`

| Method | Input | Output | Mô tả |
|---|---|---|---|
| `CreateGroup` | name, member_ids | group_id | Tạo group, phát Sender Key cho members |
| `AddMember` | group_id, user_id | status | Thêm thành viên, redistribute Sender Keys |
| `RemoveMember` | group_id, user_id | status | Xóa thành viên, rotate Sender Keys |
| `DistributeSenderKey` | group_id, sender_key_msg | status | Phát mã hóa Sender Key cho tất cả members |

#### `FileService`

| Method | Input | Output | Mô tả |
|---|---|---|---|
| `RequestUpload` | file_size, content_type | upload_url, file_id | Presigned URL cho client upload thẳng vào MinIO |
| `ConfirmUpload` | file_id | download_url | Xác nhận upload thành công, trả URL download |
| `Download` | file_id | presigned_download_url | Presigned URL để client download blob |

### 2.3 — WebSocket Message Protocol

Tất cả message qua WS đều dùng envelope format:

```json
{
  "type": "ENCRYPTED_MSG | ACK | TYPING | PRESENCE | SENDER_KEY",
  "payload": "<base64-encoded protobuf bytes>",
  "timestamp": 1707850000
}
```

| Type | Direction | Mô tả |
|---|---|---|
| `ENCRYPTED_MSG` | Client → Server → Client | Tin nhắn mã hóa E2EE |
| `ACK` | Bidirectional | Xác nhận: `sent`, `delivered`, `read` |
| `TYPING` | Client → Server → Client | Trạng thái đang gõ |
| `PRESENCE` | Server → Client | Online/offline/last_seen |
| `SENDER_KEY` | Client → Server → Client | Phát Sender Key cho group chat |

### 2.4 — Thư viện Go chính

| Thư viện | Mục đích |
|---|---|
| `google.golang.org/grpc` | gRPC server |
| `google.golang.org/protobuf` | Protobuf serialization |
| `github.com/gorilla/websocket` | WebSocket |
| `github.com/jackc/pgx/v5` | PostgreSQL driver + pool |
| `github.com/gocql/gocql` | ScyllaDB/Cassandra driver |
| `github.com/redis/go-redis/v9` | Redis client |
| `github.com/minio/minio-go/v7` | MinIO SDK |
| `golang.org/x/crypto` | Curve25519, Argon2, AES |
| `github.com/pquerna/otp` | TOTP 2FA |
| `github.com/golang-migrate/migrate` | DB migrations |
| `github.com/rs/zerolog` | Structured logging |

---

## 3. Client — Chi tiết

### 3.1 — Cấu trúc thư mục

```text
client/
├── lib/
│   ├── main.dart
│   ├── app.dart                         # MaterialApp, Router setup
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart       # Server URL, timeouts
│   │   │   └── crypto_constants.dart    # Key sizes, algorithm IDs
│   │   ├── errors/
│   │   │   └── failures.dart            # Custom exception classes
│   │   ├── theme/
│   │   │   ├── app_theme.dart           # Dark/Light theme definitions
│   │   │   └── app_colors.dart          # Color palette
│   │   └── utils/
│   │       ├── date_utils.dart
│   │       └── validators.dart          # Input validation
│   ├── data/
│   │   ├── local/
│   │   │   ├── database/
│   │   │   │   ├── app_database.dart    # SQLCipher initialization
│   │   │   │   ├── daos/
│   │   │   │   │   ├── message_dao.dart
│   │   │   │   │   ├── contact_dao.dart
│   │   │   │   │   └── key_dao.dart     # Store crypto keys locally
│   │   │   │   └── tables/
│   │   │   │       ├── messages.dart
│   │   │   │       ├── contacts.dart
│   │   │   │       └── crypto_keys.dart
│   │   │   └── secure_storage.dart      # flutter_secure_storage wrapper
│   │   ├── remote/
│   │   │   ├── grpc/
│   │   │   │   ├── grpc_client.dart     # Channel setup, interceptors
│   │   │   │   ├── auth_client.dart     # Calls auth.proto RPCs
│   │   │   │   ├── prekey_client.dart   # Calls prekey.proto RPCs
│   │   │   │   ├── user_client.dart     # Calls user.proto RPCs
│   │   │   │   └── file_client.dart     # Calls file.proto RPCs
│   │   │   ├── ws/
│   │   │   │   ├── ws_client.dart       # WebSocket connect/reconnect
│   │   │   │   └── ws_message.dart      # Parse/build WS envelope
│   │   │   └── proto/
│   │   │       └── gen/                 # Generated Dart code (protoc)
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── message_model.dart
│   │   │   ├── group_model.dart
│   │   │   └── conversation_model.dart
│   │   └── repositories/
│   │       ├── auth_repository_impl.dart
│   │       ├── chat_repository_impl.dart
│   │       ├── contact_repository_impl.dart
│   │       └── file_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── user.dart
│   │   │   ├── message.dart
│   │   │   ├── conversation.dart
│   │   │   └── group.dart
│   │   ├── repositories/
│   │   │   ├── auth_repository.dart     # Abstract interface
│   │   │   ├── chat_repository.dart
│   │   │   ├── contact_repository.dart
│   │   │   └── file_repository.dart
│   │   └── usecases/
│   │       ├── login_usecase.dart
│   │       ├── register_usecase.dart
│   │       ├── send_message_usecase.dart
│   │       ├── fetch_messages_usecase.dart
│   │       └── upload_file_usecase.dart
│   ├── crypto/
│   │   ├── signal_protocol.dart         # Wrapper: X3DH + Double Ratchet
│   │   ├── key_manager.dart             # Generate/Store/Load Identity+PreKeys
│   │   ├── session_manager.dart         # Manage E2EE sessions per contact
│   │   ├── sender_key_manager.dart      # Group chat Sender Keys
│   │   └── file_crypto.dart             # AES-256-GCM encrypt/decrypt files
│   ├── presentation/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   ├── otp_screen.dart
│   │   │   └── bloc/
│   │   │       ├── auth_bloc.dart
│   │   │       ├── auth_event.dart
│   │   │       └── auth_state.dart
│   │   ├── chat/
│   │   │   ├── chat_screen.dart         # Conversation view (messages)
│   │   │   ├── chat_input.dart          # Text input + attach + send
│   │   │   ├── message_bubble.dart      # Single message widget
│   │   │   └── bloc/
│   │   │       ├── chat_bloc.dart
│   │   │       ├── chat_event.dart
│   │   │       └── chat_state.dart
│   │   ├── conversations/
│   │   │   ├── conversations_screen.dart  # List of all conversations
│   │   │   └── conversation_tile.dart     # Single conversation row
│   │   ├── contacts/
│   │   │   ├── contacts_screen.dart
│   │   │   └── add_contact_screen.dart
│   │   ├── groups/
│   │   │   ├── create_group_screen.dart
│   │   │   └── group_info_screen.dart
│   │   ├── settings/
│   │   │   ├── settings_screen.dart
│   │   │   ├── security_settings.dart   # 2FA, passcode, chat lock
│   │   │   └── profile_settings.dart
│   │   └── widgets/
│   │       ├── avatar_widget.dart
│   │       ├── status_indicator.dart    # Online/offline dot
│   │       └── encrypted_badge.dart     # Lock icon for E2EE
│   └── di/
│       └── injection.dart               # Dependency injection (get_it)
├── test/
│   ├── crypto/
│   │   └── signal_protocol_test.dart
│   ├── data/
│   │   └── repositories/
│   │       └── auth_repository_test.dart
│   └── domain/
│       └── usecases/
│           └── login_usecase_test.dart
├── pubspec.yaml
├── analysis_options.yaml
└── .env.example
```

### 3.2 — Thư viện Dart/Flutter chính

| Package | Mục đích |
|---|---|
| `grpc` + `protobuf` | gRPC client, protobuf generated code |
| `web_socket_channel` | WebSocket connection |
| `sqflite_sqlcipher` | SQLite + SQLCipher (encrypted local DB) |
| `flutter_secure_storage` | Lưu token/master key an toàn (Keystore/Keychain) |
| `libsignal_protocol_dart` | Signal Protocol: X3DH, Double Ratchet |
| `pointycastle` | AES-256-GCM, HMAC (fallback/file encryption) |
| `flutter_bloc` hoặc `riverpod` | State management |
| `go_router` | Routing |
| `get_it` + `injectable` | Dependency Injection |
| `flutter_webrtc` | P2P calls & file transfer (Phase 4) |
| `cached_network_image` | Image caching |
| `intl` | Localization |

### 3.3 — Crypto Flow (Client-side)

```mermaid
sequenceDiagram
    participant A as Alice (Client)
    participant S as Server
    participant B as Bob (Client)

    Note over A: Lần đầu đăng ký
    A->>A: Generate IdentityKey + SignedPreKey + 100 OneTimePreKeys
    A->>S: UploadPreKeys(identity, signed, [one_time])
    
    Note over A: Muốn nhắn tin cho Bob
    A->>S: FetchPreKeyBundle(bob_id)
    S->>A: Bob's IdentityKey + SignedPreKey + 1 OneTimePreKey
    A->>A: X3DH → SharedSecret → Init Double Ratchet Session
    A->>A: Encrypt("Hello Bob") → ciphertext
    A->>S: SendMessage(ciphertext) via WebSocket
    S->>B: Forward ciphertext via WebSocket
    B->>B: X3DH → same SharedSecret → Init Double Ratchet
    B->>B: Decrypt(ciphertext) → "Hello Bob"
```

---

## 4. DevOps — Chi tiết

### 4.1 — Cấu trúc thư mục

```text
devops/
├── docker-compose.yml                 # Orchestrate tất cả services
├── docker-compose.dev.yml             # Override cho dev (hot-reload, ports)
├── docker-compose.prod.yml            # Override cho production (replicas, limits)
├── .env.example                       # Template biến môi trường
├── server/
│   ├── Dockerfile                     # Multi-stage build cho Go server
│   └── Dockerfile.dev                 # Dev image (với air hot-reload)
├── nginx/
│   ├── nginx.conf                     # Reverse proxy + TLS termination
│   └── ssl/                           # Cert files (mount hoặc Let's Encrypt)
├── postgres/
│   ├── init.sql                       # Initial DB + User creation
│   └── postgresql.conf                # Tuning (shared_buffers, max_connections)
├── scylla/
│   └── scylla.yaml                    # ScyllaDB config overrides
├── redis/
│   └── redis.conf                     # maxmemory, eviction policy
├── minio/
│   └── policies/                      # Bucket policies
├── coturn/
│   └── turnserver.conf                # TURN/STUN server config (cho WebRTC)
├── monitoring/
│   ├── prometheus.yml                 # Metrics scraping config
│   └── grafana/
│       └── dashboards/                # Pre-built dashboards JSON
└── scripts/
    ├── setup.sh                       # One-command setup cho dev mới
    ├── backup.sh                      # Backup PostgreSQL + MinIO
    └── gen-certs.sh                   # Generate self-signed certs cho dev
```

### 4.2 — docker-compose.yml (Chi tiết)

```yaml
# devops/docker-compose.yml
version: "3.9"

services:
  # ─── Go Server ───────────────────────────────────
  server:
    build:
      context: ../server
      dockerfile: ../devops/server/Dockerfile
    ports:
      - "50051:50051"    # gRPC
      - "8080:8080"      # WebSocket
    environment:
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_USER=${DB_USER}
      - DB_PASSWORD=${DB_PASSWORD}
      - DB_NAME=${DB_NAME}
      - REDIS_URL=redis://redis:6379
      - SCYLLA_HOSTS=scylla:9042
      - MINIO_ENDPOINT=minio:9000
      - MINIO_ACCESS_KEY=${MINIO_ACCESS_KEY}
      - MINIO_SECRET_KEY=${MINIO_SECRET_KEY}
      - JWT_SECRET=${JWT_SECRET}
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
      scylla:
        condition: service_started
      minio:
        condition: service_started
    networks:
      - goshield
    restart: unless-stopped

  # ─── PostgreSQL ──────────────────────────────────
  postgres:
    image: postgres:16-alpine
    environment:
      - POSTGRES_USER=${DB_USER}
      - POSTGRES_PASSWORD=${DB_PASSWORD}
      - POSTGRES_DB=${DB_NAME}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./postgres/init.sql:/docker-entrypoint-initdb.d/init.sql
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USER}"]
      interval: 5s
      timeout: 5s
      retries: 5
    networks:
      - goshield

  # ─── ScyllaDB ────────────────────────────────────
  scylla:
    image: scylladb/scylla:5.4
    command: --smp 2 --memory 512M --overprovisioned 1
    volumes:
      - scylla_data:/var/lib/scylla
    ports:
      - "9042:9042"     # CQL
    networks:
      - goshield

  # ─── Redis ───────────────────────────────────────
  redis:
    image: redis:7-alpine
    command: redis-server /usr/local/etc/redis/redis.conf
    volumes:
      - redis_data:/data
      - ./redis/redis.conf:/usr/local/etc/redis/redis.conf
    ports:
      - "6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 5
    networks:
      - goshield

  # ─── MinIO (Object Storage) ─────────────────────
  minio:
    image: minio/minio:latest
    command: server /data --console-address ":9001"
    environment:
      - MINIO_ROOT_USER=${MINIO_ACCESS_KEY}
      - MINIO_ROOT_PASSWORD=${MINIO_SECRET_KEY}
    volumes:
      - minio_data:/data
    ports:
      - "9000:9000"     # API
      - "9001:9001"     # Console
    networks:
      - goshield

  # ─── Nginx (Reverse Proxy + TLS) ────────────────
  nginx:
    image: nginx:alpine
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/ssl:/etc/nginx/ssl:ro
    ports:
      - "443:443"
      - "80:80"
    depends_on:
      - server
    networks:
      - goshield

  # ─── CoTURN (TURN/STUN cho WebRTC) ──────────────
  coturn:
    image: coturn/coturn:latest
    volumes:
      - ./coturn/turnserver.conf:/etc/turnserver.conf:ro
    ports:
      - "3478:3478"       # STUN/TURN
      - "3478:3478/udp"
      - "5349:5349"       # STUN/TURN over TLS
      - "49152-65535:49152-65535/udp"  # Relay ports
    networks:
      - goshield

volumes:
  postgres_data:
  scylla_data:
  redis_data:
  minio_data:

networks:
  goshield:
    driver: bridge
```

### 4.3 — Dockerfile cho Go Server

```dockerfile
# devops/server/Dockerfile
# ─── Stage 1: Build ───────────────────────────────
FROM golang:1.22-alpine AS builder
RUN apk add --no-cache git make protobuf
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /server ./cmd/server

# ─── Stage 2: Runtime ─────────────────────────────
FROM alpine:3.19
RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /server /usr/local/bin/server
COPY --from=builder /app/migrations /migrations
EXPOSE 50051 8080
ENTRYPOINT ["server"]
```

---

## 5. Shared: Proto Definitions

> Proto files nằm ở `server/pkg/proto/` — Client sẽ **generate Dart code** từ cùng proto files này.

### `auth.proto`

```protobuf
syntax = "proto3";
package goshield.auth;
option go_package = "server/pkg/proto/gen/auth";

service AuthService {
  rpc Register(RegisterRequest) returns (RegisterResponse);
  rpc LoginStep1(LoginStep1Request) returns (LoginStep1Response);
  rpc LoginStep2(LoginStep2Request) returns (LoginStep2Response);
  rpc Verify2FA(Verify2FARequest) returns (TokenResponse);
  rpc Setup2FA(Setup2FARequest) returns (Setup2FAResponse);
  rpc RefreshToken(RefreshTokenRequest) returns (TokenResponse);
}

message RegisterRequest {
  string username = 1;
  bytes  srp_salt = 2;
  bytes  srp_verifier = 3;
  string display_name = 4;
}

message RegisterResponse {
  string user_id = 1;
}

message LoginStep1Request {
  string username = 1;
}

message LoginStep1Response {
  bytes srp_salt = 1;
  bytes server_ephemeral = 2; // B
}

message LoginStep2Request {
  string username = 1;
  bytes  client_ephemeral = 2; // A
  bytes  client_proof = 3;     // M1
}

message LoginStep2Response {
  bytes  server_proof = 1;     // M2
  string session_token = 2;    // Temporary if 2FA required
  bool   requires_2fa = 3;
}

message Verify2FARequest {
  string session_token = 1;
  string totp_code = 2;
}

message Setup2FARequest {
  string user_id = 1;
}

message Setup2FAResponse {
  string totp_secret = 1;
  string qr_uri = 2;
}

message RefreshTokenRequest {
  string refresh_token = 1;
}

message TokenResponse {
  string access_token = 1;
  string refresh_token = 2;
  int64  expires_at = 3;
}
```

### `chat.proto`

```protobuf
syntax = "proto3";
package goshield.chat;
option go_package = "server/pkg/proto/gen/chat";

// WebSocket envelope (JSON wrapper quy định ở section 2.3)
// Proto này dùng cho serialized payload bên trong envelope.

message EncryptedMessage {
  string message_id = 1;
  string sender_id = 2;
  string receiver_id = 3;      // Empty if group message
  string group_id = 4;         // Empty if direct message
  bytes  cipher_text = 5;
  bytes  iv = 6;
  int64  timestamp = 7;
  MessageType type = 8;
  int32  ttl = 9;              // 0 = permanent
  string reply_to_id = 10;     // Quote reply
}

enum MessageType {
  TEXT = 0;
  IMAGE = 1;
  VIDEO = 2;
  AUDIO = 3;
  FILE = 4;
  VOICE_NOTE = 5;
}

message MessageAck {
  string message_id = 1;
  AckStatus status = 2;
  int64 timestamp = 3;
}

enum AckStatus {
  SENT = 0;
  DELIVERED = 1;
  READ = 2;
}

message TypingIndicator {
  string user_id = 1;
  string conversation_id = 2;  // Direct user_id or group_id
  bool   is_typing = 3;
}

message PresenceUpdate {
  string user_id = 1;
  bool   is_online = 2;
  int64  last_seen = 3;
}
```

### `prekey.proto`

```protobuf
syntax = "proto3";
package goshield.prekey;
option go_package = "server/pkg/proto/gen/prekey";

service PreKeyService {
  rpc UploadPreKeys(UploadPreKeysRequest) returns (UploadPreKeysResponse);
  rpc FetchPreKeyBundle(FetchPreKeyBundleRequest) returns (PreKeyBundle);
  rpc ReplenishPreKeys(ReplenishPreKeysRequest) returns (ReplenishPreKeysResponse);
  rpc GetPreKeyCount(GetPreKeyCountRequest) returns (GetPreKeyCountResponse);
}

message UploadPreKeysRequest {
  bytes  identity_key = 1;          // Public Identity Key
  SignedPreKey signed_prekey = 2;
  repeated OneTimePreKey one_time_prekeys = 3;
}

message SignedPreKey {
  uint32 key_id = 1;
  bytes  public_key = 2;
  bytes  signature = 3;
}

message OneTimePreKey {
  uint32 key_id = 1;
  bytes  public_key = 2;
}

message PreKeyBundle {
  string user_id = 1;
  bytes  identity_key = 2;
  SignedPreKey signed_prekey = 3;
  OneTimePreKey one_time_prekey = 4;  // nullable — may be exhausted
}

message FetchPreKeyBundleRequest {
  string user_id = 1;
}

message UploadPreKeysResponse {}
message ReplenishPreKeysRequest {
  repeated OneTimePreKey one_time_prekeys = 1;
}
message ReplenishPreKeysResponse {}
message GetPreKeyCountRequest {}
message GetPreKeyCountResponse {
  int32 count = 1;
}
```

---

## 6. Database Schemas

### 6.1 — PostgreSQL

```sql
-- 001_create_users.up.sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username      VARCHAR(64) UNIQUE NOT NULL,
    display_name  VARCHAR(128),
    srp_salt      BYTEA NOT NULL,
    srp_verifier  BYTEA NOT NULL,
    totp_secret   VARCHAR(64),        -- NULL = 2FA not setup
    identity_key  BYTEA,              -- Public identity key
    avatar_url    TEXT,
    status        VARCHAR(16) DEFAULT 'active',  -- active, suspended, deleted
    created_at    TIMESTAMPTZ DEFAULT NOW(),
    updated_at    TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_username ON users(username);

-- 002_create_groups.up.sql
CREATE TABLE groups (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        VARCHAR(128) NOT NULL,
    avatar_url  TEXT,
    creator_id  UUID REFERENCES users(id),
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE group_members (
    group_id    UUID REFERENCES groups(id) ON DELETE CASCADE,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    role        VARCHAR(16) DEFAULT 'member',  -- admin, member
    joined_at   TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (group_id, user_id)
);

-- 003_create_prekeys.up.sql
CREATE TABLE signed_prekeys (
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    key_id      INTEGER NOT NULL,
    public_key  BYTEA NOT NULL,
    signature   BYTEA NOT NULL,
    created_at  TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (user_id, key_id)
);

CREATE TABLE one_time_prekeys (
    id          SERIAL PRIMARY KEY,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    key_id      INTEGER NOT NULL,
    public_key  BYTEA NOT NULL,
    used        BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_otp_available ON one_time_prekeys(user_id, used) WHERE NOT used;

-- 004_create_devices.up.sql
CREATE TABLE devices (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    device_name VARCHAR(128),
    platform    VARCHAR(16),   -- android, windows, linux
    push_token  TEXT,          -- FCM token (nullable for desktop)
    last_active TIMESTAMPTZ,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);
```

### 6.2 — ScyllaDB (CQL)

```sql
-- Keyspace
CREATE KEYSPACE IF NOT EXISTS goshield
WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

-- Offline message queue (TTL tự động xóa sau 30 ngày)
CREATE TABLE goshield.offline_messages (
    receiver_id   UUID,
    bucket        TEXT,               -- Date bucket: '2024-02-13'
    message_id    TIMEUUID,
    sender_id     UUID,
    group_id      UUID,               -- NULL for direct
    cipher_text   BLOB,
    iv            BLOB,
    msg_type      TINYINT,
    ttl_seconds   INT,
    created_at    TIMESTAMP,
    PRIMARY KEY ((receiver_id, bucket), message_id)
) WITH CLUSTERING ORDER BY (message_id ASC)
  AND default_time_to_live = 2592000;   -- 30 days auto-expire
```

### 6.3 — Redis Key Design

```text
# Session tokens (auto-expire)
session:{token}              → JSON{user_id, device_id}     TTL: 24h

# Online presence
presence:{user_id}           → "online" | timestamp          TTL: 5min (heartbeat refresh)

# WebSocket routing (which server node holds the connection)
ws:route:{user_id}           → "node-id"                     TTL: 5min

# Pub/Sub channels
channel:user:{user_id}       # Direct message delivery
channel:group:{group_id}     # Group message fanout

# Rate limiting
ratelimit:{user_id}:{action} → count                         TTL: 1min
```

---

## 7. Roadmap theo Phase

> Mỗi phase liệt kê **deliverables cụ thể** theo thư mục. Bạn có thể chọn bất kỳ phase nào để bắt đầu.

### Phase 1 — Core Foundation (Tuần 1–2)

| # | Thư mục | Task | Files liên quan | Ưu tiên |
|---|---|---|---|---|
| 1.1 | `devops/` | Tạo `docker-compose.yml` + configs cho PostgreSQL, Redis, ScyllaDB, MinIO | `docker-compose.yml`, `postgres/init.sql`, `redis/redis.conf`, `.env.example` | 🔴 Cao |
| 1.2 | `server/` | Init Go module + project structure | `go.mod`, `cmd/server/main.go`, toàn bộ `internal/` skeleton | 🔴 Cao |
| 1.3 | `server/` | Định nghĩa Proto files + generate Go code | `pkg/proto/*.proto`, `Makefile` (target `proto-gen`) | 🔴 Cao |
| 1.4 | `server/` | PostgreSQL migrations + repository layer | `migrations/001-003`, `adapters/repository/postgres/` | 🔴 Cao |
| 1.5 | `server/` | Config loader (env/yaml) | `internal/config/config.go` | 🟡 Trung bình |
| 1.6 | `server/` | gRPC server bootstrap + Auth handler (Register/Login SRP) | `adapters/grpc/server.go`, `auth_handler.go`, `core/services/auth_service.go` | 🔴 Cao |
| 1.7 | `server/` | WebSocket server + Hub + Client connection manager | `adapters/ws/server.go`, `hub.go`, `client.go` | 🔴 Cao |
| 1.8 | `server/` | Redis session store + presence tracking | `adapters/repository/redis/` | 🟡 Trung bình |
| 1.9 | `client/` | Init Flutter project (Android/Windows/Linux) | `pubspec.yaml`, platform configs | 🔴 Cao |
| 1.10 | `client/` | Generate Dart proto code + gRPC client setup | `data/remote/proto/gen/`, `data/remote/grpc/grpc_client.dart` | 🔴 Cao |
| 1.11 | `client/` | Auth UI: Login / Register / OTP screens | `presentation/auth/` | 🟡 Trung bình |
| 1.12 | `client/` | Auth BLoC/Provider + gRPC auth client | `presentation/auth/bloc/`, `data/remote/grpc/auth_client.dart` | 🟡 Trung bình |

---

### Phase 2 — Cryptography & Key Exchange (Tuần 3–4)

| # | Thư mục | Task | Files liên quan | Ưu tiên |
|---|---|---|---|---|
| 2.1 | `server/` | SRP-6a implementation (server-side) | `internal/crypto/srp.go` | 🔴 Cao |
| 2.2 | `server/` | TOTP 2FA: generate secret + verify | `internal/crypto/totp.go` | 🟡 Trung bình |
| 2.3 | `server/` | JWT/PASETO token service | `internal/crypto/token.go`, `pkg/middleware/auth.go` | 🔴 Cao |
| 2.4 | `server/` | PreKey storage + fetch (PostgreSQL) | `adapters/repository/postgres/prekey_repo.go` | 🔴 Cao |
| 2.5 | `server/` | PreKey gRPC handler | `adapters/grpc/prekey_handler.go`, `core/services/prekey_service.go` | 🔴 Cao |
| 2.6 | `client/` | Signal Protocol wrapper (X3DH + Double Ratchet) | `crypto/signal_protocol.dart` | 🔴 Cao |
| 2.7 | `client/` | Key Manager: generate + persist Identity/PreKeys | `crypto/key_manager.dart` | 🔴 Cao |
| 2.8 | `client/` | Session Manager: establish + cache per-contact sessions | `crypto/session_manager.dart` | 🔴 Cao |
| 2.9 | `client/` | SQLCipher setup + Key DAO | `data/local/database/app_database.dart`, `daos/key_dao.dart` | 🔴 Cao |
| 2.10 | `client/` | PreKey upload/fetch gRPC client | `data/remote/grpc/prekey_client.dart` | 🟡 Trung bình |

---

### Phase 3 — Messaging & Media (Tuần 5–6)

| # | Thư mục | Task | Files liên quan | Ưu tiên |
|---|---|---|---|---|
| 3.1 | `server/` | Chat service: route encrypted messages (online → WS, offline → Scylla) | `core/services/chat_service.go` | 🔴 Cao |
| 3.2 | `server/` | ScyllaDB message repository | `adapters/repository/scylla/message_repo.go` | 🔴 Cao |
| 3.3 | `server/` | Redis Pub/Sub cho multi-node routing | `adapters/repository/redis/pubsub.go` | 🟡 Trung bình |
| 3.4 | `server/` | File service: presigned upload/download (MinIO) | `core/services/file_service.go`, `adapters/storage/minio.go` | 🟡 Trung bình |
| 3.5 | `server/` | File gRPC handler | `adapters/grpc/file_handler.go` | 🟡 Trung bình |
| 3.6 | `client/` | WebSocket client + auto-reconnect | `data/remote/ws/ws_client.dart` | 🔴 Cao |
| 3.7 | `client/` | Chat screen + message bubbles | `presentation/chat/` | 🔴 Cao |
| 3.8 | `client/` | Send/Receive message flow (encrypt → WS → decrypt) | `domain/usecases/send_message_usecase.dart`, `chat_bloc.dart` | 🔴 Cao |
| 3.9 | `client/` | Message persistence (SQLCipher) + offline queue | `data/local/database/daos/message_dao.dart` | 🟡 Trung bình |
| 3.10 | `client/` | File encryption (AES-256-GCM) + upload/download | `crypto/file_crypto.dart`, `domain/usecases/upload_file_usecase.dart` | 🟡 Trung bình |
| 3.11 | `client/` | Conversations list screen | `presentation/conversations/` | 🟡 Trung bình |
| 3.12 | `client/` | Message Ack tracking (sent/delivered/read) | `data/remote/ws/ws_message.dart`, update `chat_bloc.dart` | 🟡 Trung bình |

---

### Phase 4 — Advanced Features (Tuần 7–8)

| # | Thư mục | Task | Files liên quan | Ưu tiên |
|---|---|---|---|---|
| 4.1 | `server/` | Group service: create, add/remove member, Sender Key distribution | `core/services/group_service.go`, `adapters/grpc/group_handler.go` | 🔴 Cao |
| 4.2 | `server/` | Group PostgreSQL repository | `adapters/repository/postgres/group_repo.go` | 🔴 Cao |
| 4.3 | `server/` | WebRTC signaling (SDP/ICE exchange via WS) | `adapters/ws/handler.go` (thêm signaling routes) | 🟡 Trung bình |
| 4.4 | `client/` | Sender Key Manager (group encryption) | `crypto/sender_key_manager.dart` | 🔴 Cao |
| 4.5 | `client/` | Group chat UI: create, info, member management | `presentation/groups/` | 🟡 Trung bình |
| 4.6 | `client/` | Self-destruct logic: timer + zero-fill + delete | Update `chat_bloc.dart`, `message_dao.dart` | 🟡 Trung bình |
| 4.7 | `client/` | WebRTC P2P file transfer | `flutter_webrtc` integration | 🟢 Thấp |
| 4.8 | `devops/` | Thêm CoTURN container + config | `coturn/turnserver.conf`, update `docker-compose.yml` | 🟡 Trung bình |

---

### Phase 5 — Hardening & Polish (Tuần 9)

| # | Thư mục | Task | Files liên quan | Ưu tiên |
|---|---|---|---|---|
| 5.1 | `server/` | Rate limiting middleware | `pkg/middleware/ratelimit.go` | 🟡 Trung bình |
| 5.2 | `server/` | Build với `garble` (obfuscation) | Update `Makefile` | 🟢 Thấp |
| 5.3 | `client/` | Dark/Light theme polish | `core/theme/` | 🟡 Trung bình |
| 5.4 | `client/` | Passcode lock + screenshot guard | `presentation/settings/security_settings.dart` | 🟡 Trung bình |
| 5.5 | `client/` | Chat Lock (per-conversation password) | Update crypto + UI | 🟢 Thấp |
| 5.6 | `client/` | ProGuard/R8 config (Android obfuscation) | `android/app/proguard-rules.pro` | 🟢 Thấp |
| 5.7 | `client/` | Push notifications (FCM Android, Desktop) | Platform-specific setup | 🟡 Trung bình |
| 5.8 | `devops/` | Nginx reverse proxy + TLS | `nginx/nginx.conf`, `scripts/gen-certs.sh` | 🟡 Trung bình |
| 5.9 | `devops/` | Monitoring stack (Prometheus + Grafana) | `monitoring/` | 🟢 Thấp |
| 5.10 | `devops/` | Production docker-compose overrides | `docker-compose.prod.yml` | 🟡 Trung bình |
| 5.11 | `devops/` | Build scripts (.apk, .exe, .deb) | `scripts/` | 🟡 Trung bình |

---

## 8. Dependency Graph

> Thứ tự build khuyến nghị nếu muốn làm **song song** giữa Server và Client.

```mermaid
graph LR
    subgraph "Phải làm trước"
        P[Proto Definitions]
        D[DevOps: docker-compose]
    end

    subgraph "Server Track"
        S1[Go skeleton + Config]
        S2[PostgreSQL + Migrations]
        S3[gRPC Auth SRP]
        S4[WebSocket Hub]
        S5[PreKey Store]
        S6[Chat Routing]
    end

    subgraph "Client Track"
        C1[Flutter skeleton]
        C2[Dart Proto gen]
        C3[Auth UI + gRPC]
        C4[Crypto: Signal Protocol]
        C5[E2EE Chat Flow]
        C6[Chat UI]
    end

    P --> S1 --> S2 --> S3 --> S4 --> S5 --> S6
    P --> C1 --> C2 --> C3
    D --> S1
    C3 --> C4 --> C5 --> C6
    S3 -.->|test together| C3
    S5 -.->|test together| C4
    S6 -.->|test together| C5
```

> [!IMPORTANT]
> **Proto files** và **DevOps docker-compose** là 2 thứ bắt buộc phải làm đầu tiên. Sau đó Server và Client có thể phát triển song song, merge test tại các điểm giao (Auth, PreKey, Chat).

---

## Verification Plan

Đây là dự án mới chưa có code, nên verification sẽ theo từng phase:

### Phase 1 Verification
- **Server:** `go build ./...` compile thành công, `docker-compose up` tất cả services healthy
- **Client:** `flutter analyze` + `flutter build apk --debug` thành công
- **Integration:** Client gọi gRPC Register/Login thành công qua docker network

### Phase 2 Verification  
- **Unit test:** SRP handshake roundtrip (Go test), Signal Protocol session establishment (Dart test)
- **Integration:** Client upload PreKeys → Server store → Client B fetch → Session established

### Phase 3–5
- Manual testing qua 2 client instances gửi tin nhắn cho nhau
- Verify encrypted blob trên server (không đọc được plaintext)

> [!TIP]
> **Gợi ý bắt đầu:** `DevOps (1.1)` → `Proto (1.3)` → `Server skeleton (1.2)` → Song song Server Auth + Client skeleton.
