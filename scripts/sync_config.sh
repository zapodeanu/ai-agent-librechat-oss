#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${SRC_DIR:-$ROOT_DIR/librechat-src}"

if [[ ! -d "$SRC_DIR" ]]; then
  echo "ERROR: LibreChat source not found at: $SRC_DIR"
  echo "Run: bash scripts/setup_local.sh"
  exit 1
fi

if [[ ! -f "$ROOT_DIR/environment.env" ]]; then
  echo "ERROR: missing $ROOT_DIR/environment.env"
  echo "Create it from template: cp environment.env.example environment.env"
  exit 1
fi

cp "$ROOT_DIR/environment.env" "$SRC_DIR/.env"
cp "$ROOT_DIR/librechat.yaml" "$SRC_DIR/librechat.yaml"
echo "Synced environment.env and librechat.yaml into $SRC_DIR"
