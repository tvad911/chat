#!/bin/bash
# GoShield Chat — First-time setup script
# Usage: ./setup.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEVOPS_DIR="$SCRIPT_DIR"

echo "═══════════════════════════════════════════"
echo "  GoShield Chat — Server Setup"
echo "═══════════════════════════════════════════"

# 1. Create .env from template if not exists
if [ ! -f "$DEVOPS_DIR/.env" ]; then
  echo "Creating .env from .env.example..."
  cp "$DEVOPS_DIR/.env.example" "$DEVOPS_DIR/.env"

  # Generate random secrets
  JWT_SECRET=$(openssl rand -base64 32)
  DB_PASSWORD=$(openssl rand -base64 16 | tr -d '=+/')
  MINIO_SECRET=$(openssl rand -base64 16 | tr -d '=+/')

  sed -i "s|changeme_jwt_secret_at_least_32_chars|$JWT_SECRET|g" "$DEVOPS_DIR/.env"
  sed -i "s|changeme_db_password|$DB_PASSWORD|g" "$DEVOPS_DIR/.env"
  sed -i "s|changeme_minio_password|$MINIO_SECRET|g" "$DEVOPS_DIR/.env"

  echo "✓ .env created with auto-generated secrets"
else
  echo "✓ .env already exists, skipping"
fi

# 2. Build and start services
echo ""
echo "Starting infrastructure services..."
cd "$DEVOPS_DIR"
docker compose up -d postgres redis scylla minio

echo ""
echo "Waiting for services to be healthy..."
docker compose up -d --wait scylla-init minio-init

# 3. Run PostgreSQL migrations
echo ""
echo "Running database migrations..."
docker compose run --rm server sh -c '
  if command -v migrate > /dev/null 2>&1; then
    migrate -path /migrations -database "postgres://$DB_USER:$DB_PASSWORD@postgres:5432/$DB_NAME?sslmode=disable" up
  else
    echo "⚠ migrate tool not in image, run migrations manually:"
    echo "  make migrate-up"
  fi
'

# 4. Start GoShield server
echo ""
echo "Starting GoShield server..."
docker compose up -d server

echo ""
echo "═══════════════════════════════════════════"
echo "  ✓ GoShield Chat Server is running!"
echo ""
echo "  gRPC:           localhost:50051"
echo "  WebSocket:      localhost:8080/ws"
echo "  Health:         localhost:8080/health"
echo "  Admin:          localhost:8080/admin"
echo "  MinIO Console:  localhost:9001"
echo ""
echo "  Logs:  docker compose -f $DEVOPS_DIR/docker-compose.yml logs -f server"
echo "═══════════════════════════════════════════"
