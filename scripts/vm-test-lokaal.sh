#!/usr/bin/env bash
# Start een gebouwde ai-werkplek QCOW2-image lokaal in QEMU/KVM met port-forwarding.
#   SSH      : ssh -p 2222 deck@127.0.0.1
#   Webdiensten: via SSH-tunnel (docs/HYPERVISOR.md)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE="${1:-}"

if [ -z "$IMAGE" ]; then
  if [ -d "$ROOT/result-vm-qcow2" ]; then
    IMAGE="$(find -L "$ROOT/result-vm-qcow2" -name '*.qcow2' -print -quit)"
  elif [ -d "$ROOT/export" ]; then
    IMAGE="$(find "$ROOT/export" -name '*.qcow2' | head -n1)"
  fi
fi

if [ -z "$IMAGE" ] || [ ! -f "$IMAGE" ]; then
  echo "Geen QCOW2-image gevonden. Bouw eerst: ./scripts/exporteer.sh vm-qcow2" >&2
  exit 1
fi

OVMF="${OVMF:-/usr/share/OVMF/OVMF_CODE_4M.fd}"
[[ -r "$OVMF" ]] || { echo "Stel OVMF in op het pad naar OVMF_CODE.fd" >&2; exit 1; }
KOP="$(mktemp --suffix=.qcow2)"
trap 'rm -f "$KOP"' EXIT
qemu-img create -f qcow2 -F qcow2 -b "$(realpath "$IMAGE")" "$KOP" >/dev/null

KVM_FLAGS=()
if [ -e /dev/kvm ]; then
  KVM_FLAGS=(-enable-kvm -cpu host)
else
  echo "Waarschuwing: /dev/kvm ontbreekt; start traag via software-emulatie." >&2
fi

qemu-system-x86_64 -bios "$OVMF" \
  "${KVM_FLAGS[@]}" \
  -m 4096 -smp 4 \
  -nographic \
  -drive "file=$KOP,if=virtio,format=qcow2" \
  -netdev "user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22" \
  -device virtio-net-pci,netdev=net0
