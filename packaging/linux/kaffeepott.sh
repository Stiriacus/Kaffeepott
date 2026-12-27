#!/usr/bin/env bash
# Starts Kaffeepott from the unpacked folder.
# Full screen/kiosk:  ./kaffeepott.sh --kiosk
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
exec "$DIR/bundle/kaffeepott" "$@"
