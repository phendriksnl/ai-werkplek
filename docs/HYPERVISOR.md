# Importeren in een hypervisor

De standaard VM-builds vereisen KVM. Voeg voor QCOW2 vóór de bouw een eigen publieke sleutel toe via `services.aiWerkplek.authorizedKeys` in `nix/profiles/qcow2.nix`. Er is geen standaardwachtwoord. Gebruik voor LXC `pct enter` om je sleutel te installeren. Zie ook [de gastgids](GASTWERKPLEK.md).

| Commando | Uitvoer | Beste voor | Bouwt zonder KVM? |
|---|---|---|---|
| `./scripts/exporteer.sh proxmox-lxc` | `*.tar.xz` | Proxmox VE LXC-container (lichtgewicht, zoals de referentie-werkplek) | Ja |
| `./scripts/exporteer.sh iso` | `*.iso` | Ventoy USB of nieuwe VM vanaf CD booten & installeren | Ja |
| `./scripts/exporteer.sh vm-qcow2` | `*.qcow2` | QEMU, KVM/libvirt, Proxmox (`qm importdisk`) | Meestal KVM aanbevolen |
| `./scripts/exporteer.sh proxmox-vma` | `*.vma.zst` | Proxmox VE kant-en-klare VM-restore (`qmrestore`) | Meestal KVM aanbevolen |

> Let op: in een LXC-container zonder `/dev/kvm` (zoals de referentie-werkplek) bouwen `iso` en `proxmox-lxc` soepel zonder KVM. `vm-qcow2` en `proxmox-vma` draai je bij voorkeur op een machine met `/dev/kvm` (zoals je Linux-desktop of een Proxmox-host met Nix).

### Bouwen zonder KVM

Met de vastgelegde nixpkgs-versie kan QEMU de helper-VM in software uitvoeren:

```bash
AI_TCG=1 ./scripts/exporteer.sh vm-qcow2
AI_TCG=1 ./scripts/exporteer.sh proxmox-vma
```

Dit duurt langer. De uitzondering geldt alleen voor de bouw van de twee schijfimages.
Controleer na een update van nixpkgs of QEMU nog steeds TCG ondersteunt.

## Proxmox VE — Optie A: VMA-restore (snelste VM)

```bash
# 1. Kopieer het bestand naar je Proxmox-host
scp export/vzdump-qemu-ai-werkplek.vma.zst root@<proxmox>:/var/lib/vz/dump/

# 2. Herstel als nieuwe VM (bijv. VMID 200)
qmrestore /var/lib/vz/dump/vzdump-qemu-ai-werkplek.vma.zst 200 --storage local-zfs

# 3. Cloud-init instellen (netwerk + SSH-sleutel)
qm set 200 --ciuser deck --sshkeys ~/.ssh/id_ed25519.pub --ipconfig0 ip=dhcp
qm start 200
```

## Proxmox VE — Optie B: QCOW2 importeren

```bash
# 1. Maak lege VM aan
qm create 201 --name ai-werkplek --memory 8192 --cores 4 --bios ovmf \
  --efidisk0 local-zfs:0,efitype=4m --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci

# 2. Importeer QCOW2-schijf
qm importdisk 201 export/ai-werkplek.qcow2 local-zfs
qm config 201 # gebruik hieronder het werkelijk toegewezen volume
qm set 201 --scsi0 local-zfs:vm-201-disk-1,discard=on
qm set 201 --boot order=scsi0 --serial0 socket --vga serial0
qm start 201
```

Vergroot de schijf eventueel via de Proxmox GUI of `qm resize 201 scsi0 +50G`; het root-bestandssysteem groeit automatisch mee (`autoResize = true`).

## Proxmox VE — Optie C: LXC template (lichtgewicht)

```bash
# 1. Kopieer template
scp export/ai-werkplek-lxc*.tar.xz root@<proxmox>:/var/lib/vz/template/cache/

# 2. Maak unprivileged container met nesting aan
pct create 202 local:vztmpl/ai-werkplek-lxc.tar.xz \
  --hostname ai-werkplek --cores 4 --memory 8192 --rootfs local-zfs:40 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp --unprivileged 1 --features nesting=1
pct start 202
```

## QEMU / KVM / libvirt (lokaal testen)

```bash
# Direct testen met copy-on-write overlay (laat het origineel heel):
./scripts/vm-test-lokaal.sh
```

Voor de lokale webdiensten gebruik je een SSH-tunnel:
`ssh -p 2222 -L 14096:127.0.0.1:4096 -L 17681:127.0.0.1:7681 deck@127.0.0.1`.
Open daarna `http://127.0.0.1:14096` of `http://127.0.0.1:17681`.

## VirtualBox / Hyper-V

Converteer de `qcow2` naar `vdi` of `vhdx` met `qemu-img`:
```bash
qemu-img convert -f qcow2 -O vdi export/ai-werkplek.qcow2 ai-werkplek.vdi
qemu-img convert -f qcow2 -O vhdx -o subformat=dynamic export/ai-werkplek.qcow2 ai-werkplek.vhdx
```
Zet in de VM-instellingen **EFI** aan (voor `vm-qcow2`), minimaal 4 GB RAM (8 GB aanbevolen) en een netwerkadapter (NAT of Bridged).
