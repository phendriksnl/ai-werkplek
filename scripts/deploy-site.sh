#!/usr/bin/env bash
# Rolt de statische NextLAB-website uit naar hetzner (/var/www/nextlab).
# Vereist SSH-toegang tot `hetzner` (zie ~/projecten/homelab/deploy/caddy/sites/60-nextlab.caddy).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOEL="${1:-hetzner:/var/www/nextlab/}"
[[ -s "$ROOT/site/boek/werkplekboek.pdf" ]] || "$ROOT/boek/bouw.sh"
NIX=$(command -v nix || echo /nix/var/nix/profiles/default/bin/nix)
demo=$("$NIX" build "$ROOT/voorbeelden/leestijd" --no-link --print-out-paths)
mkdir -p "$ROOT/site/leestijd"
mkdir -p "$ROOT/site/werkbank"
install -m644 "$ROOT/voorbeelden/werkbank/"{index.html,WERKBANK.md} "$ROOT/site/werkbank/"
install -m644 "$demo/index.html" "$demo/leestijd.wasm" "$ROOT/site/leestijd/"
install -m644 "$ROOT/AGENTS.md" "$ROOT/site/AGENTS.md"
install -m644 "$ROOT/art/"{NextLAB,Raaf,Flux}.jpg "$ROOT/art/nextlab-logo.svg" "$ROOT/site/"

echo "==> Uitrollen $ROOT/site/ -> $DOEL"
rsync -a --delete "$ROOT/site/" "$DOEL"
echo "==> Klaar: https://nextlab.barfu.nl"
