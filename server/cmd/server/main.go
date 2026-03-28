package main

import (
	"context"
	"fmt"
	"net"
	"net/http"
	"os"
	"os/signal"
	"syscall"

	"google.golang.org/grpc"

	"goshield-server/internal/adapters/admin"
	grpcAdapter "goshield-server/internal/adapters/grpc"
	pgAdapter "goshield-server/internal/adapters/repository/postgres"
	redisAdapter "goshield-server/internal/adapters/repository/redis"
	scyllaAdapter "goshield-server/internal/adapters/repository/scylla"
	"goshield-server/internal/adapters/storage"
	wsAdapter "goshield-server/internal/adapters/ws"
	"goshield-server/internal/config"
	"goshield-server/internal/core/services"
	"goshield-server/internal/crypto"
	"goshield-server/pkg/logger"
	"goshield-server/pkg/middleware"

	authPB "goshield-server/pkg/proto/gen/auth"
	filePB "goshield-server/pkg/proto/gen/file"
	groupPB "goshield-server/pkg/proto/gen/group"
	prekeyPB "goshield-server/pkg/proto/gen/prekey"
	userPB "goshield-server/pkg/proto/gen/user"
)

func main() {
	// Load configuration
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "failed to load config: %v\n", err)
		os.Exit(1)
	}

	log := logger.New(cfg.Server.Env)
	log.Info("starting GoShield Chat Server",
		"grpc_port", cfg.Server.GRPCPort,
		"ws_port", cfg.Server.WSPort,
		"env", cfg.Server.Env,
	)

	ctx := context.Background()

	// ─── Initialize infrastructure adapters ────────────
	pgDB, err := pgAdapter.New(ctx, cfg.DB, log)
	if err != nil {
		log.Fatal("failed to connect PostgreSQL", "error", err)
	}
	defer pgDB.Close()

	redisClient, err := redisAdapter.New(ctx, cfg.Redis, log)
	if err != nil {
		log.Fatal("failed to connect Redis", "error", err)
	}
	defer redisClient.Close()

	scyllaDB, err := scyllaAdapter.New(cfg.Scylla, log)
	if err != nil {
		log.Fatal("failed to connect ScyllaDB", "error", err)
	}
	defer scyllaDB.Close()

	minioStorage, err := storage.NewMinIOStorage(ctx, cfg.MinIO, log)
	if err != nil {
		log.Fatal("failed to connect MinIO", "error", err)
	}

	// ─── Initialize repositories ──────────────────────
	userRepo := pgAdapter.NewUserRepo(pgDB)
	preKeyRepo := pgAdapter.NewPreKeyRepo(pgDB)
	groupRepo := pgAdapter.NewGroupRepo(pgDB)
	messageRepo := scyllaAdapter.NewMessageRepo(scyllaDB)
	sessionStore := redisAdapter.NewSessionStore(redisClient)
	pubSub := redisAdapter.NewPubSub(redisClient)

	// ─── Initialize crypto services ───────────────────
	tokenService := crypto.NewTokenService(cfg.Auth.JWTSecret, cfg.Auth.AccessTTL, cfg.Auth.RefreshTTL)
	totpService := crypto.NewTOTPService()

	// ─── Initialize domain services ───────────────────
	authService := services.NewAuthService(userRepo, sessionStore, tokenService, totpService, log)
	preKeyService := services.NewPreKeyService(preKeyRepo, userRepo, log)
	chatService := services.NewChatService(messageRepo, pubSub, log)
	groupService := services.NewGroupService(groupRepo, log)
	fileService := services.NewFileService(minioStorage, log)

	// ─── Initialize gRPC server ───────────────────────
	grpcServer := grpc.NewServer(
		grpc.ChainUnaryInterceptor(
			middleware.AuthInterceptor(tokenService),
			middleware.NewRateLimiter(100, 60e9).RateLimitInterceptor(), // 100 req/min
		),
	)

	// Register gRPC service handlers
	authPB.RegisterAuthServiceServer(grpcServer, grpcAdapter.NewAuthHandler(authService))
	prekeyPB.RegisterPreKeyServiceServer(grpcServer, grpcAdapter.NewPreKeyHandler(preKeyService))
	userPB.RegisterUserServiceServer(grpcServer, grpcAdapter.NewUserHandler(userRepo))
	groupPB.RegisterGroupServiceServer(grpcServer, grpcAdapter.NewGroupHandler(groupService, userRepo))
	filePB.RegisterFileServiceServer(grpcServer, grpcAdapter.NewFileHandler(fileService))

	// ─── Start gRPC listener ─────────────────────────
	grpcLis, err := net.Listen("tcp", ":"+cfg.Server.GRPCPort)
	if err != nil {
		log.Fatal("failed to listen for gRPC", "error", err)
	}

	go func() {
		log.Info("gRPC server listening", "port", cfg.Server.GRPCPort)
		if err := grpcServer.Serve(grpcLis); err != nil {
			log.Fatal("gRPC server error", "error", err)
		}
	}()

	// ─── Start HTTP server (WebSocket + Admin Dashboard) ──────
	httpMux := http.NewServeMux()

	// WebSocket hub — real-time messaging
	wsHub := wsAdapter.NewHub(log, tokenService)
	go wsHub.Run()
	httpMux.HandleFunc("/ws", wsHub.HandleWS)
	log.Info("websocket hub started", "endpoint", "/ws")

	// Health check
	httpMux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		fmt.Fprintf(w, `{"status":"ok","online_users":%d}`, wsHub.OnlineCount())
	})

	// Admin Dashboard
	adminHandler := admin.NewHandler(log)
	adminHandler.RegisterRoutes(httpMux)
	log.Info("admin dashboard registered", "url", "http://localhost:"+cfg.Server.WSPort+"/admin")

	// Suppress unused variable warnings
	_ = chatService
	_ = messageRepo
	_ = pubSub

	wsServer := &http.Server{
		Addr:    ":" + cfg.Server.WSPort,
		Handler: httpMux,
	}

	go func() {
		log.Info("HTTP server listening (WS + Admin)", "port", cfg.Server.WSPort)
		if err := wsServer.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatal("HTTP server error", "error", err)
		}
	}()

	// ─── Graceful shutdown ───────────────────────────
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	sig := <-quit
	log.Info("shutting down server", "signal", sig.String())

	grpcServer.GracefulStop()
	if err := wsServer.Shutdown(context.Background()); err != nil {
		log.Error("ws server shutdown error", "error", err)
	}

	log.Info("server stopped")
}
