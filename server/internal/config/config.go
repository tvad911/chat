package config

import (
	"fmt"
	"os"
	"strconv"
	"time"

	"github.com/joho/godotenv"
)

// Config holds all application configuration loaded from environment variables.
type Config struct {
	Server   ServerConfig
	DB       DatabaseConfig
	Scylla   ScyllaConfig
	Redis    RedisConfig
	MinIO    MinIOConfig
	Auth     AuthConfig
	TURN     TURNConfig
}

type ServerConfig struct {
	GRPCPort string
	WSPort   string
	Env      string // development, staging, production
}

type DatabaseConfig struct {
	Host     string
	Port     int
	User     string
	Password string
	Name     string
	SSLMode  string
	MaxConns int
}

// DSN returns the PostgreSQL connection string.
func (d DatabaseConfig) DSN() string {
	return fmt.Sprintf(
		"postgres://%s:%s@%s:%d/%s?sslmode=%s",
		d.User, d.Password, d.Host, d.Port, d.Name, d.SSLMode,
	)
}

type ScyllaConfig struct {
	Hosts       string
	Keyspace    string
	Consistency string
}

type RedisConfig struct {
	URL      string
	Password string
}

type MinIOConfig struct {
	Endpoint  string
	AccessKey string
	SecretKey string
	Bucket    string
	UseSSL    bool
}

type AuthConfig struct {
	JWTSecret    string
	AccessTTL    time.Duration
	RefreshTTL   time.Duration
	SRPPrimeBits int
}

type TURNConfig struct {
	Server   string
	Username string
	Password string
}

// Load reads configuration from environment variables.
// It attempts to load a .env file first (for development), but does not fail if absent.
func Load() (*Config, error) {
	// Best-effort load .env file — silently ignore if not found
	_ = godotenv.Load()

	accessTTL, err := time.ParseDuration(getEnv("JWT_ACCESS_TTL", "15m"))
	if err != nil {
		return nil, fmt.Errorf("invalid JWT_ACCESS_TTL: %w", err)
	}

	refreshTTL, err := time.ParseDuration(getEnv("JWT_REFRESH_TTL", "168h"))
	if err != nil {
		return nil, fmt.Errorf("invalid JWT_REFRESH_TTL: %w", err)
	}

	return &Config{
		Server: ServerConfig{
			GRPCPort: getEnv("GRPC_PORT", "50051"),
			WSPort:   getEnv("WS_PORT", "8080"),
			Env:      getEnv("ENV", "development"),
		},
		DB: DatabaseConfig{
			Host:     getEnv("DB_HOST", "localhost"),
			Port:     getEnvInt("DB_PORT", 5432),
			User:     getEnv("DB_USER", "goshield"),
			Password: getEnv("DB_PASSWORD", ""),
			Name:     getEnv("DB_NAME", "goshield"),
			SSLMode:  getEnv("DB_SSL_MODE", "disable"),
			MaxConns: getEnvInt("DB_MAX_CONNS", 25),
		},
		Scylla: ScyllaConfig{
			Hosts:       getEnv("SCYLLA_HOSTS", "localhost:9042"),
			Keyspace:    getEnv("SCYLLA_KEYSPACE", "goshield"),
			Consistency: getEnv("SCYLLA_CONSISTENCY", "quorum"),
		},
		Redis: RedisConfig{
			URL:      getEnv("REDIS_URL", "redis://localhost:6379/0"),
			Password: getEnv("REDIS_PASSWORD", ""),
		},
		MinIO: MinIOConfig{
			Endpoint:  getEnv("MINIO_ENDPOINT", "localhost:9000"),
			AccessKey: getEnv("MINIO_ACCESS_KEY", "minioadmin"),
			SecretKey: getEnv("MINIO_SECRET_KEY", ""),
			Bucket:    getEnv("MINIO_BUCKET", "goshield-files"),
			UseSSL:    getEnvBool("MINIO_USE_SSL", false),
		},
		Auth: AuthConfig{
			JWTSecret:    getEnv("JWT_SECRET", ""),
			AccessTTL:    accessTTL,
			RefreshTTL:   refreshTTL,
			SRPPrimeBits: getEnvInt("SRP_PRIME_BITS", 2048),
		},
		TURN: TURNConfig{
			Server:   getEnv("TURN_SERVER", ""),
			Username: getEnv("TURN_USERNAME", ""),
			Password: getEnv("TURN_PASSWORD", ""),
		},
	}, nil
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func getEnvInt(key string, fallback int) int {
	if v := os.Getenv(key); v != "" {
		if i, err := strconv.Atoi(v); err == nil {
			return i
		}
	}
	return fallback
}

func getEnvBool(key string, fallback bool) bool {
	if v := os.Getenv(key); v != "" {
		if b, err := strconv.ParseBool(v); err == nil {
			return b
		}
	}
	return fallback
}
