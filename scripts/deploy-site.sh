#!/usr/bin/env bash
# Rolt de statische NextLAB-website uit naar een webserver (rsync-doel, bv. host:/var/www/nextlab/).
# Doel, in volgorde van voorrang:
#   1. eerste argument:          ./scripts/deploy-site.sh host:/var/www/nextlab/
#   2. omgevingsvariabele DOEL:  DOEL=host:/var/www/nextlab/ ./scripts/deploy-site.sh
#   3. lokaal, niet-getrackt bestand ${XDG_CONFIG_HOME:-$HOME/.config}/nextlab/deploy.env
#      (zie deploy.env.example in de repo).
# Vereist SSH-toegang tot de webserver.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEPLOY_ENV="${XDG_CONFIG_HOME:-$HOME/.config}/nextlab/deploy.env"
if [[ -z "${1:-}" && -z "${DOEL:-}" && -f "$DEPLOY_ENV" ]]; then
  # shellcheck source=/dev/null
  . "$DEPLOY_ENV"
fi
DOEL="${1:-${DOEL:-}}"
if [[ -z "$DOEL" ]]; then
  echo "Fout: geen uitroldoel. Geef het als argument, zet DOEL, of maak $DEPLOY_ENV aan" >&2
  echo "      (voorbeeld: deploy.env.example in de repo)." >&2
  exit 1
fi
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
