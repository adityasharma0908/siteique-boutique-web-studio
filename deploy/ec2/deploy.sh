#!/usr/bin/env bash
set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/siteique}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

cd "$DEPLOY_DIR"
IMAGE_TAG="$IMAGE_TAG" docker compose --env-file .env -f docker-compose.prod.yml pull
IMAGE_TAG="$IMAGE_TAG" docker compose --env-file .env -f docker-compose.prod.yml up -d --remove-orphans
docker image prune --force

echo "Siteique deployed with image tag $IMAGE_TAG."
