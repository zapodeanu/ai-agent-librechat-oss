#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="${SRC_DIR:-$ROOT_DIR/librechat-src}"
LIBRECHAT_REPO="${LIBRECHAT_REPO:-https://github.com/danny-avila/LibreChat.git}"
LIBRECHAT_REF="${LIBRECHAT_REF:-main}"

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required."
  exit 1
fi
if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: node is required for LibreChat."
  echo "Install Node 20.19+ (or newer)."
  exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
  echo "ERROR: npm is required for LibreChat."
  exit 1
fi

if [[ ! -f "$ROOT_DIR/environment.env" ]]; then
  cp "$ROOT_DIR/environment.env.example" "$ROOT_DIR/environment.env"
  echo "Created environment.env from template."
fi

if [[ ! -d "$SRC_DIR/.git" ]]; then
  echo "Cloning LibreChat into $SRC_DIR ..."
  git clone "$LIBRECHAT_REPO" "$SRC_DIR"
fi

cd "$SRC_DIR"
git fetch --all --tags
git checkout "$LIBRECHAT_REF"
git pull --ff-only

cd "$ROOT_DIR"
bash "$ROOT_DIR/scripts/gen_secrets.sh"
bash "$ROOT_DIR/scripts/sync_config.sh"

cd "$SRC_DIR"
echo "Installing dependencies (npm ci)..."
npm ci

echo "Building frontend artifacts..."
npm run frontend

echo ""
echo "Setup complete."
echo "Start with: bash scripts/start_suite_ssl.sh"
