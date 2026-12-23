# Starten vanaf een Ventoy USB-stick

De `iso`-export van `ai-werkplek` is een hybride **UEFI + Legacy BIOS** live- en installatie-ISO met `zstd`-compressie. Je hoeft hem niet met `dd` of Rufus te flashen: plaats hem gewoon op je Ventoy-stick naast andere ISO's.

## 1. ISO bouwen

```bash
./scripts/exporteer.sh iso
```

De consoleversie staat in `export/ai-werkplek-live.iso`.

## NextLAB (eigen distro-branding)

`./scripts/exporteer.sh nextlab-iso` maakt `export/nextlab-live.iso` met volume-ID `NEXTLAB`.
Dit is een eigen NixOS-distributie op basis van AI Lab (KDE Plasma 6) met:

- eigen `os-release` (`NextLAB`), hostnaam `nextlab` en welkomstmelding;
- eigen BIOS/EFI-bootachtergronden (`art/nextlab-boot-bios.png` en `art/nextlab-boot-efi.png`)
  en bootmenu-label `— NextLAB Live`;
- eigen **4K-wallpaper** (`art/NextLAB.jpg`), vectorlogo (`art/nextlab-logo.svg`) en
  KDE *Over dit systeem*-profiel (`kcm-about-distrorc`);
- thema-switcher `nextlab-thema nextlab|raaf|flux` (start standaard met **NextLAB**, met
  **Raaf** en **Flux** als keuze op het bureaublad).

## AI Lab met KDE Plasma 6

`./scripts/exporteer.sh lab-iso` maakt `export/ai-werkplek-lab.iso`.
Beide ISO's passen naast elkaar op een voldoende grote Ventoy-stick.
Kies voor de grafische versie de lab-ISO. Start bij een VM bij voorkeur
met 8 GiB RAM en een virtuele grafische adapter.

De live-sessie meldt `deck` automatisch aan met lokaal wachtwoordloos sudo.
Gebruik de stick alleen op een vertrouwde computer. Sla werk vóór afsluiten
apart op. De console-instructies verderop gelden voor de compacte ISO.

- **Raaf** (cyaan) en **Flux** (violet): wissel met de bureaubladpictogrammen
  of `lab-thema raaf` en `lab-thema flux`. Elke aanmelding begint met Raaf.
- **Terminal** opent Konsole in `~/projecten`. Probeer `werkbank-check`.
- **Werkbank** opent de lokale seriële lezer in Chromium. Kies eerst de demo.
  Een virtuele machine ziet een adapter pas na gerichte USB-doorgifte.
- **Handleiding** opent de werkbankgids en AI-instructies in Kate.
- **OpenCode** opent de lokale webdienst. Voor externe AI-modellen zijn een
  netwerkverbinding en eigen toegang nodig.

## 2. Op de Ventoy-stick zetten

1. Zorg dat je USB-stick is ingericht met [Ventoy](https://www.ventoy.net).
2. Kopieer de `.iso` naar de hoofdmap (of submap zoals `/ISO/`) van de Ventoy-datapartitie.
3. Veilig uitwerpen en booten vanaf de USB-stick.
4. Kies in het Ventoy-menu `ai-werkplek-live.iso` of `ai-werkplek-lab.iso`. Probeer eerst **Normal mode**.

## 3. Direct gebruiken (consoleversie)

Na het opstarten:
- Je wordt automatisch ingelogd als gebruiker **`deck`** op `tty1` (met sudo zonder wachtwoord op de live-sessie).
- Netwerk werkt via **NetworkManager** — bekabeld via DHCP of wifi via `nmtui`.
- OpenCode en ttyd luisteren alleen lokaal. Start `opencode2` op de console of gebruik met een eigen sleutel een SSH-tunnel (zie Het Werkplekboek).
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
