# Hypervisor: VM en LXC

Draai je een hypervisor zoals **Proxmox VE**, **QEMU/KVM**, **libvirt** of
**VirtualBox**? Dan bouw je met ai-werkplek een kant-en-klare image zonder handmatige
installatiewizard.

## Overzicht van de exportformaten

Gebruik `./scripts/exporteer.sh` met één van de volgende doelen.

| Doel | Uitvoer | Beste keuze voor | Zonder KVM? |
|---|---|---|---|
| `proxmox-lxc` | `.tar.xz` | Proxmox LXC | Ja |
| `guest-lxc` | `.tar.xz` | Gast-LXC | Ja |
| `iso` | `.iso` | USB of VM | Ja |
| `lab-iso` | `.iso` | KDE Plasma 6 | Ja |
| `vm-qcow2` | `.qcow2` | QEMU, libvirt | Via TCG |
| `proxmox-vma` | `.vma.zst` | Proxmox | Via TCG |

> **Waarom KVM bij QCOW2 en VMA?** NixOS gebruikt `make-disk-image.nix` met een korte
> helper-VM om de schijf te partitioneren en te formatteren. Op een desktop of
> Proxmox-host met `/dev/kvm` gaat dat snel. Zonder KVM kan QEMU de processor
> in software nabootsen met TCG. Dit kost meer tijd.

```bash
AI_TCG=1 ./scripts/exporteer.sh all
(cd export && sha256sum -c SHA256SUMS)
```

De controle vergelijkt de bestanden met de lokale lijst. Test vervolgens
het opstarten op de beoogde hardware en controleer de aanmelding apart.

## Proxmox VE: LXC-template importeren

Dit is de lichtste en snelste manier om een werkplek op Proxmox te draaien:

Vervang `pve.example.org` door je eigen host. Voer alleen de kopieeropdracht
op de bouwmachine uit. Controleer op de host of het nummer vrij is en de
opslag bestaat. Gebruik voor de volgende voorbeelden een afgeschermd testnet.

```bash
# Kopieer het bestand naar de template-map van je Proxmox-host
scp export/ai-werkplek-lxc.tar.xz root@pve.example.org:/var/lib/vz/template/cache/

# Maak een unprivileged container aan met nesting aan
pct create 202 local:vztmpl/ai-werkplek-lxc.tar.xz \
  --hostname ai-werkplek --cores 4 --memory 8192 \
  --rootfs local-zfs:40 --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --unprivileged 1 --features nesting=1
pct start 202
pct enter 202
```

Installeer als beheerder je publieke sleutel voor `deck` vanuit de containerconsole.
Gebruik een eigen sleutel per gebruiker. Test SSH voordat je de console sluit.

## Proxmox VE: VMA-restore (volledige VM)

De VMA-export bevat al de schijf, het cloud-init-profiel en de standaard VM-instellingen:

```bash
scp export/vzdump-qemu-ai-werkplek.vma.zst root@pve.example.org:/var/lib/vz/dump/
qmrestore /var/lib/vz/dump/vzdump-qemu-ai-werkplek.vma.zst 200 --storage local-zfs
qm set 200 --ciuser deck --sshkeys ~/.ssh/id_ed25519.pub --ipconfig0 ip=dhcp
qm start 200
```

## Proxmox VE: QCOW2 importeren

De losse schijf vereist UEFI. Voeg vóór de bouw je publieke sleutel toe via
`services.aiWerkplek.authorizedKeys` in `nix/profiles/qcow2.nix`. Zonder
sleutel is er geen standaardlogin. Controleer na import het toegewezen
schijfnummer met `qm config 201`.

```bash
qm create 201 --name ai-werkplek --memory 8192 --cores 4 --bios ovmf \
  --efidisk0 local-zfs:0,efitype=4m --net0 virtio,bridge=vmbr0 \
  --scsihw virtio-scsi-pci
qm importdisk 201 export/ai-werkplek.qcow2 local-zfs
qm set 201 --scsi0 local-zfs:vm-201-disk-1,discard=on
qm set 201 --boot order=scsi0 --serial0 socket --vga serial0
qm start 201
```

Vergroot je de schijf later met `qm resize`, dan groeit het root-bestandssysteem vanzelf
mee bij de volgende start (`autoResize = true`).

## Lokaal testen in QEMU/KVM

Kies in de VM-beheerder UEFI en een kopie van je schijf. Als de VM een adres
heeft en je sleutel is ingesteld, kun je de webpoorten via SSH doorsturen:

```bash
ssh -L 14096:127.0.0.1:4096 -L 17681:127.0.0.1:7681 deck@vm.example.org
```

Open lokaal `http://127.0.0.1:14096` of `http://127.0.0.1:17681`.
Stop de tunnel na gebruik. Iedereen met toegang tot de terminal kan opdrachten uitvoeren.
