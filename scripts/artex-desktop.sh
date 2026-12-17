#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  zenity --error --text="Docker Engine and the Docker Compose plugin are required." 2>/dev/null || echo "Docker Engine and Compose are required." >&2
  exit 1
fi
if [[ ! -f .env ]]; then
  if [[ -f .env.example ]]; then
    cp .env.example .env
    echo "Created .env from .env.example. Set POSTGRES_PASSWORD and ARTEX_RUNNER_TOKEN before starting." >&2
    zenity --info --text="ARTEX configuration created. Edit .env and set POSTGRES_PASSWORD and ARTEX_RUNNER_TOKEN, then launch ARTEX again." 2>/dev/null || true
    xdg-open "file://$ROOT/.env" >/dev/null 2>&1 || true
    exit 0
  fi
  echo "Missing .env configuration." >&2
  exit 1
fi
docker compose build artex artex-runner
docker compose --profile build-only build artex-worker artex-egress-proxy
docker compose up -d
sleep 2
xdg-open "http://127.0.0.1:8787" >/dev/null 2>&1 || true
