#!/usr/bin/env bash
set -euo pipefail

BUN_CACHE_PATH="${BUN_INSTALL_CACHE_DIR:-$HOME/.bun/install/cache}"
TURBO_PATH="${TURBO_CACHE_DIR:-.turbo/cache}"

echo "[inspect-cache] Bun cache path: $BUN_CACHE_PATH"
if [ -d "$BUN_CACHE_PATH" ]; then
  du -sh "$BUN_CACHE_PATH" || true
  find "$BUN_CACHE_PATH" -maxdepth 2 -type d | head -n 20
else
  echo "Bun cache directory does not exist yet."
fi

echo

echo "[inspect-cache] Turbo cache path: $TURBO_PATH"
if [ -d "$TURBO_PATH" ]; then
  du -sh "$TURBO_PATH" || true
  find "$TURBO_PATH" -maxdepth 2 -type d | head -n 20
else
  echo "Turbo cache directory does not exist yet."
fi
