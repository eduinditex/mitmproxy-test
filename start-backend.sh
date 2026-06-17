#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="test-backend:local"
CONTAINER_NAME="test-backend"

docker build -t "$IMAGE_NAME" "$ROOT_DIR/backend"

if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
    docker rm -f "$CONTAINER_NAME" >/dev/null
fi

docker run -d --rm \
    --name "$CONTAINER_NAME" \
    -p 127.0.0.1:8080:8080 \
    "$IMAGE_NAME"

echo "Backend is starting on http://127.0.0.1:8080"
