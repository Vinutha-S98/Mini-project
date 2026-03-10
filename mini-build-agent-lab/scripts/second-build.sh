#!/usr/bin/env bash
set -euo pipefail

echo "[second-build] Running a second build to observe cache reuse..."

echo "[second-build] 1) Bun install again (should be faster if cache is warm)"
bun install

echo "[second-build] 2) Turborepo build again (expect cache hits if inputs unchanged)"
bunx turbo run build --cache-dir="${TURBO_CACHE_DIR:-.turbo/cache}"

echo "[second-build] 3) Done. Compare output with first build for cache behavior."
