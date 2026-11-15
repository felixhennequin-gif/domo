#!/usr/bin/env bash
# Force la config HTTP de Home Assistant (stockée dans .storage/http depuis HA 2026.x) :
# écoute 127.0.0.1 uniquement, Caddy en proxy de confiance. HA est arrêté pendant l'opération.
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose stop homeassistant -t 20
docker run --rm -v "$PWD/homeassistant":/c --entrypoint python3 ghcr.io/home-assistant/home-assistant:stable -c '
import json, os
p = "/c/.storage/http"
d = json.load(open(p)) if os.path.exists(p) else {"version": 3, "minor_version": 1, "key": "http", "data": {"yaml_migration_done": True}}
stable = d["data"].get("stable") or {"server_port": 8123}
stable.update({"server_host": ["127.0.0.1"], "use_x_forwarded_for": True,
               "trusted_proxies": ["127.0.0.1/32"], "error": None, "error_message": None})
d["data"].update({"stable": stable, "pending": None, "yaml_migration_done": True})
json.dump(d, open(p, "w"), indent=2)
print("stable :", stable["server_host"], stable["trusted_proxies"])'
docker compose start homeassistant
