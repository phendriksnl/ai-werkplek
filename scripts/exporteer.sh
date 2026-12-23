#!/usr/bin/env bash
# Bouw export-artefacten voor ai-werkplek (hypervisor-VM, Proxmox LXC, Ventoy ISO).
# Gebruik: ./scripts/exporteer.sh [iso|proxmox-lxc|vm-qcow2|proxmox-vma|all]
set -euo pipefail

DOEL="${1:-iso}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UITVOER="$ROOT/export"
mkdir -p "$UITVOER"

bouw_doel() {
  local target="$1"
  echo "==> Bouwen: .#$target"
  if [[ ${AI_TCG:-0} == 1 && ( $target == vm-qcow2 || $target == proxmox-vma ) ]]; then
    # De vastgelegde nixpkgs-versie gebruikt QEMU met accel=kvm:tcg.
    # Alleen de helper-VM mag terugvallen op software-emulatie.
    (cd "$ROOT" && nix build --impure --expr "
      let f = builtins.getFlake (toString ./.);
      in f.inputs.nixpkgs.lib.overrideDerivation f.packages.x86_64-linux.$target
        (old: { requiredSystemFeatures = builtins.filter (s: s != \"kvm\") old.requiredSystemFeatures; })
    " --out-link "$ROOT/result-$target")
  else
    nix build "$ROOT#$target" --out-link "$ROOT/result-$target"
  fi
  if [ -f "$ROOT/result-$target" ]; then
    cp -Lf "$ROOT/result-$target" "$UITVOER/"
  else
    find -L "$ROOT/result-$target" -type f \
      \( -name '*.iso' -o -name '*.qcow2' -o -name '*.vma' -o -name '*.vma.zst' -o -name '*.tar.xz' \) \
      -exec cp -Lf {} "$UITVOER/" \;
  fi
  echo "==> Klaar: $target (zie $UITVOER/)"
}

case "$DOEL" in
  iso)
    bouw_doel iso
    echo "Kopieer de .iso naar de hoofdmap van je Ventoy USB-stick (zie docs/VENTOY.md)."
    ;;
  proxmox-lxc)
    bouw_doel proxmox-lxc
    echo "Upload de .tar.xz naar Proxmox (local:vztmpl) en maak een unprivileged LXC met nesting=1 (zie docs/HYPERVISOR.md)."
    ;;
  guest-lxc)
    bouw_doel guest-lxc
    echo "Upload de gast-template naar Proxmox (local:vztmpl) voor een geïsoleerde teamgenoot-LXC (zie docs/GASTWERKPLEK.md)."
    ;;
  vm-qcow2)
    bouw_doel vm-qcow2
    echo "Importeer de .qcow2 in Proxmox ('qm importdisk') of libvirt/QEMU (zie docs/HYPERVISOR.md)."
    ;;
  proxmox-vma)
    bouw_doel proxmox-vma
    echo "Zet de .vma.zst op Proxmox en voer uit: qmrestore <bestand> <vmid> --storage <pool> (zie docs/HYPERVISOR.md)."
    ;;
  all)
    for t in iso proxmox-lxc guest-lxc vm-qcow2 proxmox-vma; do
      bouw_doel "$t"
    done
    ;;
  *)
    echo "Onbekend doel: $DOEL" >&2
    echo "Gebruik: $0 [iso|proxmox-lxc|guest-lxc|vm-qcow2|proxmox-vma|all]" >&2
    exit 1
    ;;
esac

echo
ls -lh "$UITVOER"
