#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$HOME/.local/share/artex"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$HOME/.local/share/applications"
mkdir -p "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR"
cp -a "$ROOT/." "$APP_DIR/"
chmod +x "$APP_DIR/scripts/artex-desktop.sh"
cat > "$BIN_DIR/artex" <<EOF
#!/usr/bin/env bash
exec "$APP_DIR/scripts/artex-desktop.sh" "\$@"
EOF
chmod +x "$BIN_DIR/artex"
cat > "$DESKTOP_DIR/artex.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=ARTEX
Comment=Open your self-hosted ARTEX security console
Exec=$BIN_DIR/artex
Icon=applications-internet
Terminal=false
Categories=Network;Security;
StartupNotify=true
EOF
chmod 644 "$DESKTOP_DIR/artex.desktop"
echo "ARTEX desktop launcher installed. Ensure $BIN_DIR is on PATH and configure $APP_DIR/.env before first launch."
