package postgres

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
	"goshield-server/internal/config"
	"goshield-server/pkg/logger"
)

// DB wraps a pgxpool.Pool for PostgreSQL access.
type DB struct {
	Pool *pgxpool.Pool
	log  *logger.Logger
}

// New creates a new PostgreSQL connection pool from config.
func New(ctx context.Context, cfg config.DatabaseConfig, log *logger.Logger) (*DB, error) {
	poolCfg, err := pgxpool.ParseConfig(cfg.DSN())
	if err != nil {
		return nil, fmt.Errorf("parse pg config: %w", err)
	}
	poolCfg.MaxConns = int32(cfg.MaxConns)

	pool, err := pgxpool.NewWithConfig(ctx, poolCfg)
	if err != nil {
		return nil, fmt.Errorf("create pg pool: %w", err)
	}

	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("ping pg: %w", err)
	}

	log.Info("postgresql connected", "host", cfg.Host, "db", cfg.Name)
	return &DB{Pool: pool, log: log}, nil
}

// Close shuts down the connection pool.
func (db *DB) Close() {
	db.Pool.Close()
}
