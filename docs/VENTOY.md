# Starten vanaf een Ventoy USB-stick

De `iso`-export van `ai-werkplek` is een hybride **UEFI + Legacy BIOS** live- en installatie-ISO met `zstd`-compressie. Je hoeft hem niet met `dd` of Rufus te flashen: plaats hem gewoon op je Ventoy-stick naast andere ISO's.

## 1. ISO bouwen

```bash
./scripts/exporteer.sh iso
```

De ISO staat daarna in `export/` (bijv. `ai-werkplek-live-26.05-...-x86_64-linux.iso`).

## 2. Op de Ventoy-stick zetten

1. Zorg dat je USB-stick is ingericht met [Ventoy](https://www.ventoy.net).
2. Kopieer de `.iso` naar de hoofdmap (of submap zoals `/ISO/`) van de Ventoy-datapartitie.
3. Veilig uitwerpen en booten vanaf de USB-stick.
4. Kies in het Ventoy-menu `ai-werkplek-live-...iso` (**Normal mode** werkt voor zowel UEFI als BIOS).

## 3. Direct gebruiken (Live-modus)

Na het opstarten:
- Je wordt automatisch ingelogd als gebruiker **`deck`** op `tty1` (met sudo zonder wachtwoord op de live-sessie).
- Netwerk werkt via **NetworkManager** — bekabeld via DHCP of wifi via `nmtui`.
- **OpenCode web-UI** draait op `http://<ip>:4096` (wachtwoord staat in `~/.config/opencode/service.json`).
- **Webterminal** (`ttyd` → `tuios`) draait op `http://<ip>:7681`.
- In de live-ISO wordt het lichte **`kern`**-profiel gebruikt zodat RAM-gebruik en ISO-grootte beperkt blijven.

> Veiligheid: wachtwoord-login via **SSH** staat standaard uit. Voeg eerst je publieke SSH-sleutel toe aan `~/.ssh/authorized_keys` als je op afstand wilt inloggen.

## 4. Opslaan op vaste schijf (optioneel)

Omdat een live-ISO uit RAM draait, gaan wijzigingen bij herstart verloren tenzij je installeert of projecten op een aparte partitie zet.

Wil je een blijvende installatie op een SSD/NVMe of VM-schijf?
1. Partitioneer de schijf met `parted` / `gdisk` (bijv. 512 MB ESP op `/boot` + ext4 root `/` met label `nixos`).
2. Formatteer en mount onder `/mnt` en `/mnt/boot`.
3. Genereer je hardwareconfig: `sudo nixos-generate-config --root /mnt`.
4. Neem `github:phendriksnl/ai-werkplek` (of de lokale repo) op als flake-input in `/mnt/etc/nixos/flake.nix` en activeer `aiWerkplek.nixosModules.default` met je eigen SSH-sleutel en instellingen.
5. Voer `sudo nixos-install --flake /mnt/etc/nixos#<host>` uit en herstart.

## Tips voor Ventoy

- **Secure Boot:** zet Secure Boot uit in het BIOS/UEFI, of gebruik de Ventoy MOK-sleutel in combinatie met een eigen gesigneerde kernel.
- **Minimaal geheugen:** 4 GB RAM voor het `kern`-profiel; 8 GB+ aanbevolen als je lokaal grotere projecten kloont of buildt.
- **Testen zonder USB:** je kunt de ISO ook direct in een VM (Proxmox/QEMU) als CD-ROM mounten.
