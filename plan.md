# GoShield Chat — Architecture & Implementation Plan

> **Codename:** GoShield Chat
> Ứng dụng chat đa nền tảng tập trung vào **bảo mật, tốc độ và sự riêng tư**.

---

## Mục lục

1. [Tổng quan Dự án](#1-tổng-quan-dự-án)
2. [Công nghệ sử dụng](#2-công-nghệ-sử-dụng)
3. [Chi tiết tính năng](#3-chi-tiết-tính-năng)
4. [Kế hoạch triển khai](#4-kế-hoạch-triển-khai-implementation-roadmap)
5. [Cấu trúc thư mục Code](#5-cấu-trúc-thư-mục-code-go-server)
6. [Bước tiếp theo](#6-bước-tiếp-theo)

---

## 1. Tổng quan Dự án

| Hạng mục | Chi tiết |
|---|---|
| **Mục tiêu** | Xây dựng ứng dụng chat đa nền tảng (Android, Windows, Linux) tập trung vào bảo mật, tốc độ và sự riêng tư. |
| **Mô hình** | Hybrid — Client-Server cho Meta-data/Signaling & P2P cho truyền file lớn/Call. |
| **Nguyên tắc cốt lõi** | **"Zero-Knowledge Server"** — Server chỉ biết *ai gửi cho ai*, không biết *nội dung là gì*. |

---

## 2. Công nghệ sử dụng

### 2.A — Server (Backend)

- **Ngôn ngữ:** Go (Golang)
  - *Lý do:* Hiệu năng cao, quản lý concurrency (goroutines) cực tốt cho hàng ngàn kết nối WebSocket, binary compile (khó dịch ngược).

- **Giao thức:**
  - **gRPC (Protobuf):** Đăng ký, xác thực, đồng bộ danh bạ — nhanh, payload nhỏ.
  - **WebSocket (Secure):** Nhắn tin thời gian thực (real-time events).
  - **WebRTC:** P2P — gọi điện, gửi file trực tiếp không qua server.

- **Database:**
  - **PostgreSQL:** Lưu User, Relationship, Group Metadata.
  - **ScyllaDB** (hoặc Cassandra): Lưu Offline Messages (đã mã hóa) chờ user online để đẩy xuống.
  - **Redis:** Caching session, Pub/Sub để định tuyến tin nhắn giữa các node server.

- **Object Storage:** MinIO (Self-hosted) hoặc S3 (AWS) để lưu file mã hóa.

### 2.B — Client (Frontend)

- **Framework:** Flutter (Dart)
  - *Lý do:* Build ra native code cho cả Android, Windows, Linux từ một source code duy nhất. Hiệu năng cao (gần như native), khó dịch ngược hơn so với React Native/Electron (JS).
- **Database Local:** SQLite + **SQLCipher** (mã hóa toàn bộ DB file trên máy người dùng).

### 2.C — Cơ chế Bảo mật (Security Stack)

> ⚠️ **Đây là phần quan trọng nhất của dự án.**

| Lớp bảo mật | Công nghệ | Mô tả |
|---|---|---|
| **E2EE** | Double Ratchet + X3DH | Giống Signal/WhatsApp — mã hóa đầu cuối toàn phần. |
| **Transport** | TLS 1.3 | Luôn bật. |
| **File Encryption** | AES-256-GCM | File mã hóa tại Client A → Upload lên Server → Client B tải về → Dùng Key (gửi qua kênh chat E2EE) để giải mã. |
| **App Security** | Passcode, 2FA, Screenshot Guard | Passcode lock (Local), 2FA (TOTP — Google Authenticator), chống chụp màn hình (Android Flag). |

---

## 3. Chi tiết tính năng

### 3.1 — Xác thực & Định danh (Auth)

- **Đăng ký:** Số điện thoại hoặc Username (ẩn danh).
- **SRP (Secure Remote Password):** Server không bao giờ lưu mật khẩu gốc, chỉ lưu *verifier*.
- **2FA:** Bắt buộc nhập mã OTP từ Authy/Google Auth khi đăng nhập thiết bị mới.

### 3.2 — Chat trực tiếp (Direct Chat — E2EE)

- Mỗi User có cặp key: **Identity Key** (lâu dài) + **Pre-Keys** (dùng 1 lần).
- **Quy trình:**
  1. Alice lấy Pre-key của Bob trên Server.
  2. Tạo Session Key.
  3. Mã hóa tin nhắn → Gửi Server.
  4. Server đẩy cho Bob → Bob giải mã.
- Server chỉ nhìn thấy: *"Blob dữ liệu rác"*.

### 3.3 — Chat nhóm (Group Chat)

- Sử dụng cơ chế **Sender Keys** (hiệu quả hơn việc mã hóa N lần cho N người).
- Quản lý Admin, quyền hạn (thêm/xóa thành viên).

### 3.4 — Truyền tải File/Media (Photo, Video, Audio)

- **Server Mode** (file < 100MB):
  1. Mã hóa AES-256 tại máy gửi.
  2. Upload blob lên server.
  3. Gửi link + Key giải mã qua kênh chat.
  4. Máy nhận tải blob → Giải mã.

- **P2P Mode** (file > 100MB hoặc chế độ "Direct"):
  - Dùng **WebRTC Data Channel** kết nối thẳng IP-to-IP.
  - Server chỉ đóng vai trò **Signaling** (làm cầu nối bắt tay).

### 3.5 — Tin nhắn tự hủy (Self-destruct)

- Hẹn giờ (ví dụ: 10s sau khi xem).
- **Logic:**
  1. Client nhận tin → Đếm ngược.
  2. Ghi đè bộ nhớ (Zero-fill).
  3. Xóa khỏi SQLite.
  4. Gửi tín hiệu báo Server xóa (nếu còn lưu trên queue).

### 3.6 — Bảo mật cuộc trò chuyện (Chat Lock)

- Mỗi cuộc trò chuyện có thể đặt **mật khẩu riêng**.
- Mã hóa nội dung chat bằng key dẫn xuất từ mật khẩu riêng này — *lớp bảo mật thứ 2* ngoài lớp SQLCipher.

---

## 4. Kế hoạch triển khai (Implementation Roadmap)

> Chia làm **5 Phase** (Giai đoạn).

### Phase 1 — Core Foundation (Tuần 1–2)

**Mục tiêu:** Server chạy được, Client kết nối được, Database sẵn sàng.

#### Server (Go)
- [ ] Setup Project Structure (Standard Go Layout).
- [ ] Dựng gRPC Server cho Auth (Register, Login).
- [ ] Dựng WebSocket Server (`gorilla/websocket` hoặc `melody`).
- [ ] Implement mô hình User trong PostgreSQL.

#### Client (Flutter)
- [ ] Setup Flutter Project (Android/Windows/Linux support).
- [ ] Tạo UI màn hình Login / Register / OTP.
- [ ] Tích hợp gRPC Client.

---

### Phase 2 — Cryptography & Key Exchange (Tuần 3–4)

**Mục tiêu:** Thiết lập kênh truyền tin an toàn. ⚡ *Đây là bước khó nhất.*

#### Crypto Libraries
- **Go:** `golang.org/x/crypto` (Curve25519, AES, SHA256).
- **Flutter:** `libsignal_protocol_dart` hoặc `pointycastle`.

#### Flow Key Exchange
1. Client tạo **Identity Key** + **Signed PreKey** + **One-Time PreKeys**.
2. Upload Public Keys lên Go Server.
3. Implement hàm `EstablishSession(UserA, UserB)` để tạo Shared Secret.

#### Local Storage
- Cài đặt **SQLCipher** trên Flutter để lưu Key an toàn.

---

### Phase 3 — Messaging & Media (Tuần 5–6)

**Mục tiêu:** Gửi nhận tin nhắn văn bản và ảnh.

#### Text Chat
1. Client A mã hóa text → Gửi qua WebSocket.
2. Go Server lưu tạm vào ScyllaDB (nếu B offline) hoặc đẩy thẳng cho B.
3. Client B giải mã → Hiển thị.
4. Xử lý Ack: `Sent` → `Delivered` → `Read`.

#### Media Handling
1. **Go Server:** Tạo API upload file (Multipart).
2. **Client:** Chọn ảnh → Compress → Encrypt AES → Upload → Nhận URL → Gửi message chứa `(URL + AES Key + IV)` cho người nhận.

---

### Phase 4 — Advanced Features (Tuần 7–8)

**Mục tiêu:** Chat nhóm, Tự hủy, P2P.

#### Group Chat
- Implement **Sender Keys** protocol cho nhóm.

#### Auto Delete
- Thêm trường `ttl` (Time to Live) vào message proto.
- Client start timer khi `message.status == read`.
- Sau khi hết giờ: `DELETE FROM messages WHERE id = ...` + `VACUUM DB`.

#### P2P Transfer
- Tích hợp thư viện `flutter_webrtc`.
- Go Server làm **Signaling Server** (trao đổi SDP/ICE Candidates).

---

### Phase 5 — Hardening & Polish (Tuần 9)

**Mục tiêu:** Chống dịch ngược, tối ưu UI/UX.

#### Obfuscation (Làm rối mã)
- **Android:** Cấu hình ProGuard/R8 rules chặt chẽ.
- **Go:** Sử dụng `garble` để build server binary (làm rối thông tin debug).

#### UI/UX
- Dark mode, animation mượt mà.
- Support Notification: FCM (Android), Desktop Notification (Win/Linux).

#### Deploy
- Dockerize Go Server (`Dockerfile`, `docker-compose`).
- Build Client installers: `.apk`, `.exe`, `.deb`.

---

## 5. Cấu trúc thư mục Code (Go Server)

> Tổ chức theo kiến trúc **Clean Architecture** để dễ quản lý và mở rộng.

```text
go-shield-server/
├── cmd/
│   └── server/              # Entry point (main.go)
├── internal/
│   ├── core/
│   │   ├── domain/          # Các struct chính (User, Message)
│   │   ├── ports/           # Interfaces (Repository, Service)
│   │   └── services/        # Business Logic (AuthService, ChatService)
│   ├── adapters/
│   │   ├── handler/         # gRPC handlers, WebSocket handlers
│   │   ├── repository/      # Postgres, Redis, ScyllaDB implement
│   │   └── storage/         # MinIO/S3 implement
│   └── crypto/              # Các hàm hỗ trợ mã hóa phía server
├── pkg/
│   ├── logger/              # Log chuẩn
│   └── proto/               # Các file .proto (định nghĩa gói tin)
├── config/                  # Load biến môi trường
├── go.mod
└── Dockerfile
```

---

## 6. Bước tiếp theo

> **Hành động đầu tiên:** Định nghĩa file `.proto` (Protocol Buffers) — xương sống dữ liệu giữa Client và Server.

**Ví dụ `message.proto`:**

```protobuf
syntax = "proto3";

package chat;

message EncryptedMessage {
    string sender_id   = 1;
    string receiver_id = 2;
    string group_id    = 3;
    bytes  cipher_text = 4;  // Nội dung đã mã hóa
    bytes  iv          = 5;  // Initialization Vector
    int64  timestamp   = 6;
    int32  type        = 7;  // 0: Text, 1: Image, 2: File...
    int32  ttl         = 8;  // Time to live (giây) — 0 là vĩnh viễn
}
```