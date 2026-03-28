#!/bin/bash
# GoShield Chat — Backup Script
# Backs up PostgreSQL + MinIO data

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEVOPS_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="${1:-$DEVOPS_DIR/backups/$(date +%Y%m%d_%H%M%S)}"

mkdir -p "$BACKUP_DIR"

echo "Backing up to: $BACKUP_DIR"

# Load env vars
set -a
source "$DEVOPS_DIR/.env"
set +a

# 1. PostgreSQL dump
echo "Backing up PostgreSQL..."
docker compose -f "$DEVOPS_DIR/docker-compose.yml" exec -T postgres \
  pg_dump -U "${DB_USER:-goshield}" "${DB_NAME:-goshield}" \
  | gzip > "$BACKUP_DIR/postgres.sql.gz"
echo "✓ PostgreSQL backup complete"

# 2. MinIO data via mc
echo "Backing up MinIO bucket..."
docker compose -f "$DEVOPS_DIR/docker-compose.yml" run --rm minio-init sh -c "
  mc alias set myminio http://minio:9000 ${MINIO_ACCESS_KEY:-minioadmin} ${MINIO_SECRET_KEY} &&
  mc mirror myminio/${MINIO_BUCKET:-goshield-files} /backup
" --volume "$BACKUP_DIR/minio:/backup"
echo "✓ MinIO backup complete"

echo ""
echo "Backup saved to: $BACKUP_DIR"
ls -lh "$BACKUP_DIR"
