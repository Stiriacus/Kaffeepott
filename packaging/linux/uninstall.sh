#!/usr/bin/env bash
# Removes the program. The database is kept
# (~/.local/share/de.kaffeepott.kaffeepott).
rm -rf "$HOME/.local/opt/kaffeepott" "$HOME/.local/bin/kaffeepott" \
  "$HOME/.local/share/applications/kaffeepott.desktop" \
  "$HOME/.local/share/icons/hicolor/256x256/apps/kaffeepott.png"
echo "Kaffeepott removed. Your data was not deleted."
