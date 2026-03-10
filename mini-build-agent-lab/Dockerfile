# Use an official Bun image as our Linux base.
# Think of this like a simple self-hosted build agent container.
FROM oven/bun:1

# Set a working directory where repository files will live in the container.
WORKDIR /workspace

# Install basic troubleshooting tools often helpful in CI/build agents.
# - bash: shell scripting
# - curl: fetch URLs
# - git: source control operations
# - ca-certificates: TLS cert bundle
RUN apt-get update \
  && apt-get install -y --no-install-recommends bash curl git ca-certificates \
  && rm -rf /var/lib/apt/lists/*

# Configure cache directories explicitly.
# In Kubernetes we will mount PVCs to these locations.
ENV BUN_INSTALL_CACHE_DIR=/cache/bun \
    TURBO_CACHE_DIR=/cache/turbo

# Create cache directories so volume mounts have clear targets.
RUN mkdir -p /cache/bun /cache/turbo

# Default command keeps the container alive for learning/demo usage.
# In real CI, an agent process or build command would run instead.
CMD ["bash", "-lc", "sleep infinity"]
