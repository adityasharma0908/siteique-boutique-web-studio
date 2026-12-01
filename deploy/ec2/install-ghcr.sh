#!/usr/bin/env bash
set -euo pipefail

: "${GHCR_USERNAME:?Set GHCR_USERNAME before running this script}"
: "${GHCR_TOKEN:?Set GHCR_TOKEN to a GitHub token with read:packages access}"

printf '%s\n' "$GHCR_TOKEN" | docker login ghcr.io \
  --username "$GHCR_USERNAME" \
  --password-stdin

echo "GHCR login configured for this VM."
