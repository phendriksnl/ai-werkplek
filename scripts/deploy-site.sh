#!/usr/bin/env bash
# Rolt de statische conceptwebsite uit naar hetzner (/var/www/ai-werkplek).
# Vereist SSH-toegang tot `hetzner` (zie ~/projecten/homelab/deploy/caddy/sites/60-ai-werkplek.caddy).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOEL="${1:-hetzner:/var/www/ai-werkplek/}"
[[ -s "$ROOT/site/boek/werkplekboek.pdf" ]] || "$ROOT/boek/bouw.sh"

echo "==> Uitrollen $ROOT/site/ -> $DOEL"
rsync -a --delete "$ROOT/site/" "$DOEL"
echo "==> Klaar: https://ai-werkplek.barfu.nl"
