package scylla

import (
	"fmt"
	"strings"
	"time"

	"github.com/gocql/gocql"
	"goshield-server/internal/config"
	"goshield-server/pkg/logger"
)

// DB wraps a gocql session for ScyllaDB access.
type DB struct {
	Session *gocql.Session
	log     *logger.Logger
}

// New creates a new ScyllaDB session from config.
func New(cfg config.ScyllaConfig, log *logger.Logger) (*DB, error) {
	hosts := strings.Split(cfg.Hosts, ",")
	cluster := gocql.NewCluster(hosts...)
	cluster.Keyspace = cfg.Keyspace
	cluster.Timeout = 10 * time.Second
	cluster.ConnectTimeout = 10 * time.Second

	switch strings.ToLower(cfg.Consistency) {
	case "one":
		cluster.Consistency = gocql.One
	case "quorum":
		cluster.Consistency = gocql.Quorum
	case "all":
		cluster.Consistency = gocql.All
	default:
		cluster.Consistency = gocql.Quorum
	}

	session, err := cluster.CreateSession()
	if err != nil {
		return nil, fmt.Errorf("create scylla session: %w", err)
	}

	// Ensure keyspace and messages table exist
	if err := ensureSchema(session, cfg.Keyspace); err != nil {
		session.Close()
		return nil, err
	}

	log.Info("scylladb connected", "hosts", cfg.Hosts, "keyspace", cfg.Keyspace)
	return &DB{Session: session, log: log}, nil
}

// ensureSchema creates the keyspace and messages table if they don't exist.
func ensureSchema(session *gocql.Session, keyspace string) error {
	// Messages table: partitioned by receiver_id for fast offline-message fetch.
	// Clustering by timestamp for chronological ordering.
	err := session.Query(`
		CREATE TABLE IF NOT EXISTS messages (
			id          TEXT,
			sender_id   UUID,
			receiver_id UUID,
			group_id    UUID,
			cipher_text BLOB,
			iv          BLOB,
			type        INT,
			ttl         INT,
			reply_to_id TEXT,
			timestamp   TIMESTAMP,
			PRIMARY KEY ((receiver_id), timestamp, id)
		) WITH CLUSTERING ORDER BY (timestamp ASC)
	`).Exec()
	if err != nil {
		return fmt.Errorf("create messages table: %w", err)
	}
	return nil
}

// Close shuts down the ScyllaDB session.
func (db *DB) Close() {
	db.Session.Close()
}
