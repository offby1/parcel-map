# Local dev recipes, plus deploy recipes meant to be run on the actual
# target host (the VPS) after a git pull. Same shape as the 911-map project's
# justfile, so the deploy host's hook can call `just check` and `just up`.

set dotenv-load := true

# List available recipes.
default:
    @just --list

# --- development: run these on your own machine ---

# Serve the site at http://localhost:8765 (needs only python3).
[group('development')]
run:
    python3 -m http.server 8765

# Syntax-check the page's script and make sure the vendored files exist.
[group('development')]
test:
    node tests/check.mjs

# Run all checks inside Docker, so no local Node is needed. We also build the
# production image, so that a Dockerfile mistake in the final stage rejects the
# push in pre-receive instead of failing the deploy after git accepted it.
[group('development')]
check:
    docker build --target test -t parcelmap:test .
    docker build -t parcelmap:check .

# The native equivalent of `check`, run inside the Docker test stage.
[group('development')]
check-native: test

# Build the production image locally (doesn't push or deploy).
[group('development')]
docker-build:
    docker build -t parcelmap:dev .

# --- deployment ---
# `push-deploy` runs on your own machine; the rest run on the VPS. Those need
# the shared `web` Docker network and a running Traefik, and a .env with
# DOMAIN set (see .env.example).

# Only commits are pushed, so commit first if you want a change deployed.
[group('deployment')]
[doc('Run the checks and, only if they pass, push main to the `deploy` remote, whose hook deploys.')]
push-deploy: check
    git push deploy main

[group('deployment')]
[doc('Bring the container up, or rebuild and restart it after a git pull.')]
up:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! docker network inspect web >/dev/null 2>&1; then
        echo "No shared 'web' Docker network on this machine, so this is" >&2
        echo "probably not the deploy host. Run 'just up' on the VPS, where" >&2
        echo "Traefik creates that network. For local use, run 'just run'." >&2
        exit 1
    fi
    docker compose up -d --build

# Stop and remove the container.
[group('deployment')]
down:
    docker compose down

# Follow the running container's logs.
[group('deployment')]
logs:
    docker compose logs -f
