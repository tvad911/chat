package redis

import (
	"context"
	"fmt"

	"github.com/redis/go-redis/v9"
	"goshield-server/internal/config"
	"goshield-server/pkg/logger"
)

// Client wraps a Redis connection.
type Client struct {
	RDB *redis.Client
	log *logger.Logger
}

// New creates a new Redis client from config.
func New(ctx context.Context, cfg config.RedisConfig, log *logger.Logger) (*Client, error) {
	opts, err := redis.ParseURL(cfg.URL)
	if err != nil {
		return nil, fmt.Errorf("parse redis url: %w", err)
	}
	if cfg.Password != "" {
		opts.Password = cfg.Password
	}

	rdb := redis.NewClient(opts)
	if err := rdb.Ping(ctx).Err(); err != nil {
		return nil, fmt.Errorf("ping redis: %w", err)
	}

	log.Info("redis connected", "addr", opts.Addr)
	return &Client{RDB: rdb, log: log}, nil
}

// Close shuts down the Redis client.
func (c *Client) Close() error {
	return c.RDB.Close()
}
