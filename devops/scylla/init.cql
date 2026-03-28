-- ScyllaDB initialization: keyspace + tables for message storage
-- Executed by scylla-init container after ScyllaDB is healthy

CREATE KEYSPACE IF NOT EXISTS goshield
WITH replication = {
  'class': 'SimpleStrategy',
  'replication_factor': 1
};

USE goshield;

-- Messages table — partitioned by conversation, ordered by time
CREATE TABLE IF NOT EXISTS messages (
    conversation_id TEXT,
    message_id      TIMEUUID,
    sender_id       TEXT,
    receiver_id     TEXT,
    group_id        TEXT,
    cipher_text     BLOB,
    iv              BLOB,
    message_type    INT,
    ttl_seconds     INT,
    reply_to_id     TEXT,
    status          TEXT,
    created_at      TIMESTAMP,
    PRIMARY KEY (conversation_id, message_id)
) WITH CLUSTERING ORDER BY (message_id DESC)
  AND compaction = {'class': 'TimeWindowCompactionStrategy', 'compaction_window_size': 1, 'compaction_window_unit': 'DAYS'}
  AND default_time_to_live = 0;

-- Offline message queue — messages pending delivery
CREATE TABLE IF NOT EXISTS offline_messages (
    user_id     TEXT,
    message_id  TIMEUUID,
    sender_id   TEXT,
    cipher_text BLOB,
    iv          BLOB,
    message_type INT,
    created_at  TIMESTAMP,
    PRIMARY KEY (user_id, message_id)
) WITH CLUSTERING ORDER BY (message_id ASC);

-- Message read receipts
CREATE TABLE IF NOT EXISTS message_receipts (
    message_id  TEXT,
    user_id     TEXT,
    status      TEXT,
    updated_at  TIMESTAMP,
    PRIMARY KEY (message_id, user_id)
);
