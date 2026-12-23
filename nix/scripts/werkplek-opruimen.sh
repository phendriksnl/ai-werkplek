#!/usr/bin/env bash
# Ruimt oude Rust-buildartefacten (>30 dagen) en verlopen Nix-generaties op.
set -euo pipefail

PROJECTEN="${1:-$HOME/projecten}"
DAGEN="${SWEEP_DAYS:-30}"

if command -v cargo-sweep >/dev/null 2>&1 && [ -d "$PROJECTEN" ]; then
  echo "cargo-sweep: ruim target-mappen ouder dan ${DAGEN} dagen op in $PROJECTEN"
  cargo-sweep --time "$DAGEN" --recursive "$PROJECTEN" || true
fi

if command -v nix-collect-garbage >/dev/null 2>&1; then
  echo "nix-collect-garbage: verwijder store-paden ouder dan ${DAGEN}d"
  nix-collect-garbage --delete-older-than "${DAGEN}d" || true
fi
