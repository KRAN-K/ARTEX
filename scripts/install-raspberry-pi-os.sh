#!/usr/bin/env bash
# One-command installer for ARTEX on Raspberry Pi OS (64-bit).
set -Eeuo pipefail

REPO="https://github.com/KRAN-K/ARTEX.git"
BRANCH="feature/android-apk-raspberry-pi-app"
APP_DIR="${HOME}/.local/share/artex"
BIN_DIR="${HOME}/.local/bin"

if [[ "${EUID}" -eq 0 ]]; then
  echo "Run this as your normal desktop user, not with sudo." >&2
  exit 1
fi
if [[ ! -e /etc/rpi-issue ]] && ! grep -Eqi 'raspberry|raspbian' /etc/os-release 2>/dev/null; then
  echo "This installer is intended for Raspberry Pi OS." >&2
  exit 1
fi
if [[ "$(getconf LONG_BIT)" != "64" ]]; then
  echo "64-bit Raspberry Pi OS is required for this installer." >&2
  exit 1
fi

echo "Installing ARTEX prerequisites..."
sudo apt-get update
sudo apt-get install -y git docker.io docker-compose-v2 curl ca-certificates xdg-utils

sudo systemctl enable --now docker
if ! id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
  sudo usermod -aG docker "$USER"
  echo
  echo "Your account was added to the docker group."
  echo "Log out of Raspberry Pi OS and log back in, then run this installer again."
  exit 0
fi

if [[ -d "$APP_DIR/.git" ]]; then
  git -C "$APP_DIR" fetch origin
  git -C "$APP_DIR" checkout "$BRANCH"
  git -C "$APP_DIR" pull --ff-only origin "$BRANCH"
else
  mkdir -p "$(dirname "$APP_DIR")"
  git clone --branch "$BRANCH" --depth 1 "$REPO" "$APP_DIR"
fi

# Install the desktop menu entry and launcher from the checked-out project.
bash "$APP_DIR/scripts/install-raspberry-pi-app.sh"

if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is not available. Install docker-compose-v2 and retry." >&2
  exit 1
fi

echo
echo "ARTEX is installed in the Raspberry Pi OS application menu."
echo "Open ARTEX once to create its configuration, then set POSTGRES_PASSWORD and ARTEX_RUNNER_TOKEN in:"
echo "$APP_DIR/.env"
echo "After saving the configuration, launch ARTEX again."
