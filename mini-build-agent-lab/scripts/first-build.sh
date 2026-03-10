#!/usr/bin/env bash
set -euo pipefail

echo "[first-build] Simulating a clean first build..."

echo "[first-build] 1) Installing dependencies with Bun"
bun install

echo "[first-build] 2) Running Turborepo build"
bunx turbo run build --cache-dir="${TURBO_CACHE_DIR:-.turbo/cache}"

echo "[first-build] 3) Done. This build should populate Bun and Turbo cache."
