#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f "environment.env" ]]; then
  cp environment.env.example environment.env
fi

rand_hex() {
  local n="$1"
  python3 - "$n" <<'PY'
import secrets
import sys
n = int(sys.argv[1])
print(secrets.token_hex(n))
PY
}

set_var_if_empty() {
  local key="$1"
  local value="$2"
  if grep -q "^${key}=" environment.env; then
    local current
    current="$(awk -F= -v k="$key" '$1==k{print $2}' environment.env | tail -n1)"
    if [[ -n "${current}" && "${current}" != "replace_with_64_hex_chars" && "${current}" != "replace_with_32_hex_chars" && "${current}" != "replace_with_32_plus_chars" ]]; then
      return
    fi
    # Replace existing line
    if [[ "$OSTYPE" == "darwin"* ]]; then
      sed -i '' "s|^${key}=.*|${key}=${value}|" environment.env
    else
      sed -i "s|^${key}=.*|${key}=${value}|" environment.env
    fi
  else
    echo "${key}=${value}" >> environment.env
  fi
}

set_var_if_empty "CREDS_KEY" "$(rand_hex 32)"
set_var_if_empty "CREDS_IV" "$(rand_hex 16)"
set_var_if_empty "JWT_SECRET" "$(rand_hex 32)"
set_var_if_empty "JWT_REFRESH_SECRET" "$(rand_hex 32)"
set_var_if_empty "MEILI_MASTER_KEY" "$(rand_hex 24)"

echo "Secrets generated/updated in environment.env"
