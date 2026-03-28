-- PostgreSQL initialization script
-- Runs automatically on first container start via /docker-entrypoint-initdb.d/

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Grant full privileges to goshield user on the database
-- (POSTGRES_USER already owns the DB, but explicit for clarity)
ALTER DATABASE goshield OWNER TO goshield;
