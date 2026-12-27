#!/usr/bin/env bash
# Installs Kaffeepott for the current user (no sudo needed):
#   ~/.local/opt/kaffeepott      program
#   ~/.local/bin/kaffeepott      launcher
#   start menu entry             "Kaffeepott"
set -euo pipefail
SRC="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DEST="$HOME/.local/opt/kaffeepott"

if ! ldconfig -p 2>/dev/null | grep -q libgtk-3.so.0; then
  echo "GTK 3 is missing. Please install it:  sudo apt install libgtk-3-0"
  exit 1
fi

rm -rf "$DEST"
mkdir -p "$DEST" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor/256x256/apps"
cp -r "$SRC/bundle" "$SRC/kaffeepott.sh" "$DEST/"
chmod +x "$DEST/kaffeepott.sh" "$DEST/bundle/kaffeepott"
ln -sf "$DEST/kaffeepott.sh" "$HOME/.local/bin/kaffeepott"
cp "$SRC/kaffeepott.png" "$HOME/.local/share/icons/hicolor/256x256/apps/kaffeepott.png"

cat > "$HOME/.local/share/applications/kaffeepott.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Kaffeepott
Comment=Office coffee fund & tally sheet
Exec=$DEST/kaffeepott.sh
Icon=kaffeepott
Terminal=false
Categories=Office;Finance;
StartupWMClass=de.kaffeepott.kaffeepott
DESKTOP
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

echo "Kaffeepott installed. Start it from the start menu or with:  $DEST/kaffeepott.sh"
echo "Data is stored in: ~/.local/share/de.kaffeepott.kaffeepott/kaffeepott.db"
