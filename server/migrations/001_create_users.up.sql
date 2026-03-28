-- 001_create_users.up.sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username      VARCHAR(64) UNIQUE NOT NULL,
    display_name  VARCHAR(128),
    srp_salt      BYTEA NOT NULL,
    srp_verifier  BYTEA NOT NULL,
    totp_secret   VARCHAR(64),
    identity_key  BYTEA,
    avatar_url    TEXT,
    status        VARCHAR(16) DEFAULT 'active',
    created_at    TIMESTAMPTZ DEFAULT NOW(),
    updated_at    TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_status ON users(status);
