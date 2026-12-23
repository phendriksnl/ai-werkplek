#!/usr/bin/env bash
# Bouwt Het Werkplekboek: boek/hoofdstukken/*.md -> boek/uit/werkplekboek.pdf (pandoc + XeLaTeX).
# Pandoc en TeX Live komen uit Nix als ze niet op het pad staan.
set -euo pipefail
cd "$(dirname "$0")"

NIX="$(command -v nix || echo /nix/var/nix/profiles/default/bin/nix) --extra-experimental-features nix-command --extra-experimental-features flakes"
pakket() { $NIX build --no-link --print-out-paths "nixpkgs#$1" | grep -v -- '-man$' | head -1; }

command -v pandoc >/dev/null || PATH="$(pakket pandoc)/bin:$PATH"
# shellcheck disable=SC2016
TEX=$($NIX build --impure --no-link --print-out-paths --expr \
  '(builtins.getFlake "nixpkgs").legacyPackages.${builtins.currentSystem}.texliveMedium.withPackages (ps: with ps; [ framed xurl upquote fvextra ])' \
  | grep -v -- '-man$' | head -1)
PATH="$TEX/bin:$PATH"

UIT=uit
WERK=uit/werk
rm -rf "$WERK"
mkdir -p "$WERK"

args=()
for f in hoofdstukken/*.md; do
  cp "$f" "$WERK/$(basename "$f")"
  case "$(basename "$f")" in
    00-*) sed -i '1s/^# \(.*\)$/# \1 {.unnumbered}/' "$WERK/$(basename "$f")" ;;
  esac
  args+=("$WERK/$(basename "$f")")
done

pandoc metadata.yaml "${args[@]}" \
  --from markdown+smart --to latex --standalone \
  --include-before-body=titelpagina.tex \
  -V title-meta="Het Werkplekboek" \
  -V author-meta="Patrick" \
  -M title="" -M subtitle="" -M author="" -M date="" \
  --lua-filter=bijlagen.lua \
  -o "$WERK/werkplekboek.tex"

# Twee keer draaien voor inhoudsopgave en kruisverwijzingen
( cd "$WERK" && for _ in 1 2; do
    xelatex -interaction=nonstopmode -halt-on-error werkplekboek.tex >/dev/null \
      || { grep -m5 -A4 '^!' werkplekboek.log; exit 1; }
  done )

mkdir -p "$UIT"
cp "$WERK/werkplekboek.pdf" "$UIT/werkplekboek.pdf"
mkdir -p ../site/boek
cp "$UIT/werkplekboek.pdf" ../site/boek/
echo "klaar: $(pwd)/$UIT/werkplekboek.pdf ($(du -h "$UIT/werkplekboek.pdf" | cut -f1))"
