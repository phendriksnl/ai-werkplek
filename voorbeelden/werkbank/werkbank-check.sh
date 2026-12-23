#!/usr/bin/env bash
set -eu
case "$#:${1:-}" in
  0:)
    echo "Lokale gereedschappen (geen apparaatverbinding)"
    dfu-util --version
    openocd --version
    ;;
  1:--dfu)
    echo "Lokale DFU-lijst. Verwijder serienummers voordat je de uitvoer deelt." >&2
    exec dfu-util -l
    ;;
  *)
    echo "Gebruik: werkbank-check [--dfu]" >&2
    exit 2
    ;;
esac
