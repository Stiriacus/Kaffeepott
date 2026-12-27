#!/usr/bin/env bash
# Installiert Kaffeepott für den aktuellen Benutzer (kein sudo nötig):
#   ~/.local/opt/kaffeepott      Programm
#   ~/.local/bin/kaffeepott      Startbefehl
#   Startmenü-Eintrag            "Kaffeepott"
set -euo pipefail
SRC="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
DEST="$HOME/.local/opt/kaffeepott"

if ! ldconfig -p 2>/dev/null | grep -q libgtk-3.so.0; then
  echo "GTK 3 fehlt. Bitte installieren:  sudo apt install libgtk-3-0"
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
Comment=Kaffeekasse & Strichliste
Exec=$DEST/kaffeepott.sh
Icon=kaffeepott
Terminal=false
Categories=Office;Finance;
DESKTOP
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

echo "Kaffeepott installiert. Starten über das Startmenü oder mit:  $DEST/kaffeepott.sh"
echo "Daten liegen in: ~/.local/share/de.kaffeepott.kaffeepott/kaffeepott.db"
