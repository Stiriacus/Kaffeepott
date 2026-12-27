#!/usr/bin/env bash
# Entfernt das Programm. Die Datenbank bleibt erhalten
# (~/.local/share/de.kaffeepott.kaffeepott).
rm -rf "$HOME/.local/opt/kaffeepott" "$HOME/.local/bin/kaffeepott" \
  "$HOME/.local/share/applications/kaffeepott.desktop" \
  "$HOME/.local/share/icons/hicolor/256x256/apps/kaffeepott.png"
echo "Kaffeepott entfernt. Daten wurden nicht gelöscht."
