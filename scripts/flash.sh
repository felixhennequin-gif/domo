#!/usr/bin/env bash
# Compile et flashe un appareil ESPHome.
# Usage : scripts/flash.sh <appareil> [usb|ota]   (usb = /dev/ttyUSB0 par défaut, ou PORT=/dev/ttyXXX)
set -euo pipefail
cd "$(dirname "$0")/.."
DEV="${1:?appareil, ex. ventilos}"; MODE="${2:-ota}"; PORT="${PORT:-/dev/ttyUSB0}"
IMG=ghcr.io/esphome/esphome:stable
if [[ $MODE == usb ]]; then
  docker run --rm --device "$PORT" -v "$PWD/esphome":/config "$IMG" run "$DEV.yaml" --device "$PORT" --no-logs
else
  docker run --rm --network host -v "$PWD/esphome":/config "$IMG" run "$DEV.yaml" --device OTA --no-logs
fi
