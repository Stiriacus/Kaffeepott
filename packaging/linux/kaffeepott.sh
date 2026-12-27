#!/usr/bin/env bash
# Startet Kaffeepott aus dem entpackten Ordner.
# Vollbild/Kiosk:  ./kaffeepott.sh --kiosk
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
exec "$DIR/bundle/kaffeepott" "$@"
