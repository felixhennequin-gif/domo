#!/usr/bin/env bash
# Crée/met à jour l'enregistrement A (NON proxifié) <DOMO_DOMAIN> → IP Tailscale du serveur.
# L'IP 100.x n'est routable que depuis le tailnet : le domaine est inutilisable ailleurs.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a
IP="${TS_IP:-$(tailscale ip -4)}"
API=https://api.cloudflare.com/client/v4
H=(-H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H "Content-Type: application/json")
ZONE_NAME="${DOMO_DOMAIN#*.}"
ZONE=$(curl -fsS "${H[@]}" "$API/zones?name=$ZONE_NAME" | jq -r '.result[0].id')
[[ $ZONE != null ]] || { echo "Zone $ZONE_NAME introuvable" >&2; exit 1; }
REC=$(curl -fsS "${H[@]}" "$API/zones/$ZONE/dns_records?type=A&name=$DOMO_DOMAIN" | jq -r '.result[0].id // empty')
BODY=$(jq -nc --arg n "$DOMO_DOMAIN" --arg ip "$IP" '{type:"A",name:$n,content:$ip,ttl:300,proxied:false,comment:"Domo (Tailscale only)"}')
if [[ -n $REC ]]; then
  curl -fsS -X PUT "${H[@]}" "$API/zones/$ZONE/dns_records/$REC" --data "$BODY" | jq -r '.success'
else
  curl -fsS -X POST "${H[@]}" "$API/zones/$ZONE/dns_records" --data "$BODY" | jq -r '.success'
fi
echo "$DOMO_DOMAIN → $IP (non proxifié)"
