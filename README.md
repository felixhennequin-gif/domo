# Domo

Hub domotique self-hosted : **Home Assistant** + **ESPHome** derrière **Caddy**, accessible
**uniquement depuis un tailnet Tailscale** sur un vrai nom de domaine avec un certificat Let's Encrypt.

Premier appareil : un ESP32 qui pilote **2 ventilateurs 3 broches en PWM** (via MOSFET), avec lecture des RPM.

## Architecture

```
 Appareil du tailnet ──HTTPS──▶ domo.example.com (A → 100.x.y.z, non proxifié)
                                     │
                         tailscale serve --tcp 443
                                     │
                              Caddy 127.0.0.1:8444  (TLS, DNS-01 Cloudflare)
                                     │
                       Home Assistant 127.0.0.1:8123 ◀──API native chiffrée── ESP32 (WiFi)
                                                                            ▲
                       ESPHome dashboard 127.0.0.1:6052 ──OTA──────────────┘
                       (tailnet : https://<machine>.<tailnet>.ts.net:8447)
```

- Rien n'écoute sur le LAN ni sur Internet : HA, ESPHome et Caddy sont liés à `127.0.0.1`.
- L'enregistrement DNS pointe vers l'IP Tailscale (100.64.0.0/10), injoignable hors tailnet.
- Le certificat est obtenu par **challenge DNS-01**, sans aucun port ouvert.
- Les ESP32 gardent leur dernier état (sauvegardé en flash) si le WiFi ou HA tombe ;
  une automatisation HA prévient par **ntfy** après 10 min hors ligne.

## Installation

Prérequis : Docker + Compose, Tailscale, un domaine géré par Cloudflare (token *Zone › DNS › Edit*).

```bash
cp .env.example .env                       # domaine + token Cloudflare
cp homeassistant/secrets.yaml.example homeassistant/secrets.yaml   # URL du topic ntfy
scripts/gen-secrets.sh ~/secrets/wifi.txt  # esphome/secrets.yaml (SSID, mdp, clés générées)

scripts/dns-cloudflare.sh                  # A <domaine> → IP Tailscale
docker compose up -d
scripts/ha-http-localhost.sh               # HA 2026.x : config HTTP en stockage, pas en YAML
sudo tailscale set --operator=$USER        # une fois
scripts/setup-tailscale.sh                 # expose :443 (et ESPHome sur :8447) au tailnet
```

Puis ouvrir `https://<domaine>` depuis un appareil du tailnet et créer le compte.

### Flasher un appareil

```bash
scripts/flash.sh ventilos usb   # premier flash en USB (PORT=/dev/ttyUSB0 par défaut)
scripts/flash.sh ventilos       # ensuite en OTA
```

Dans HA : *Paramètres › Appareils › Ajouter › ESPHome*, l'appareil est découvert automatiquement
(clé de chiffrement : `ventilos_api_key` dans `esphome/secrets.yaml`).

## Arborescence

| Chemin | Rôle |
|---|---|
| `docker-compose.yml` | HA, ESPHome, Caddy (réseau hôte, tout sur 127.0.0.1) |
| `caddy/Caddyfile` | Terminaison TLS + reverse proxy |
| `homeassistant/` | Config déclarative versionnée (le reste du `/config` est ignoré) |
| `esphome/` | Firmwares des appareils, en YAML |
| `docs/cablage.md` | Schéma et brochage des ventilos |
| `scripts/` | DNS, Tailscale, secrets, flash |

## Licence

MIT
