#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PID_FILE="$ROOT_DIR/.backend.pid"

if [[ -f "$PID_FILE" ]]; then
  PID="$(cat "$PID_FILE")"
  if kill -0 "$PID" >/dev/null 2>&1; then
    echo "Stopping Network AI Hub backend (PID $PID)..."
    kill "$PID" || true
  fi
  rm -f "$PID_FILE"
fi

# Fallback in case PID file was lost.
pkill -f "api/server/index.js" >/dev/null 2>&1 || true
if [[ -f "$ROOT_DIR/nginx/local.conf" ]]; then
  nginx -s quit -p "$ROOT_DIR/" -c "$ROOT_DIR/nginx/local.conf" >/dev/null 2>&1 || true
fi
echo "Stop signal sent."
