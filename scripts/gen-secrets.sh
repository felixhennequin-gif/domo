#!/usr/bin/env bash
# Génère esphome/secrets.yaml (si absent) à partir d'un fichier WiFi : ligne 1 SSID, ligne 2 mot de passe.
# Usage : scripts/gen-secrets.sh [~/secrets/wifi-esp.txt]
set -euo pipefail
cd "$(dirname "$0")/.."
WIFI_FILE="${1:-$HOME/secrets/wifi-esp.txt}"
OUT=esphome/secrets.yaml
[[ -f $OUT ]] && { echo "$OUT existe déjà, rien à faire."; exit 0; }
[[ -f $WIFI_FILE ]] || { echo "Fichier WiFi introuvable : $WIFI_FILE" >&2; exit 1; }
mapfile -t W < "$WIFI_FILE"
q() { printf '"%s"' "$(printf '%s' "$1" | sed 's/["\\]/\\&/g')"; }
umask 077
cat > "$OUT" <<YAML
wifi_ssid: $(q "${W[0]}")
wifi_password: $(q "${W[1]}")
fallback_ap_password: "$(openssl rand -hex 8)"
ventilos_api_key: "$(openssl rand -base64 32)"
YAML
echo "$OUT généré."
