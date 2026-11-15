#!/usr/bin/env bash
# Expose Domo sur le tailnet uniquement :
#   IP tailnet:443  → Caddy (127.0.0.1:8444, TLS Let's Encrypt du domaine)
#   ts.net:8447     → tableau de bord ESPHome (127.0.0.1:6052)
# Prérequis (une fois) : sudo tailscale set --operator=$USER
set -euo pipefail
tailscale serve --bg --tcp 443 tcp://127.0.0.1:8444
tailscale serve --bg --https 8447 http://127.0.0.1:6052
tailscale serve status
