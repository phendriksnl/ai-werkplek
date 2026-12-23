# Starten vanaf Ventoy (Live en Installer ISO)

Met **Ventoy** maak je één bootbare USB-stick waarop je simpelweg ISO-bestanden kopieert.
Je hoeft niets te overschrijven met `dd` of Rufus: plaats de ISO van `ai-werkplek` erbij
en kies hem in het bootmenu.

## De ISO bouwen

```bash
./scripts/exporteer.sh iso
```

Het resultaat (`export/ai-werkplek-live.iso`) is een hybride **UEFI + Legacy BIOS**
ISO met `zstd`-compressie. Hij gebruikt standaard het lichte `kern`-profiel zodat hij
vlot opstart en niet te veel werkgeheugen vraagt.

## AI Lab: de grafische variant

Met `./scripts/exporteer.sh lab-iso` maak je `export/ai-werkplek-lab.iso`.
Zet die naast de compacte ISO op dezelfde stick. Kies de lab-ISO voor KDE
Plasma 6. Je wordt automatisch aangemeld als `deck` met lokale beheerrechten.
Gebruik een vertrouwde computer en bewaar je werk apart voor je afsluit.

Kies op het bureaublad **Raaf** voor cyaan of **Flux** voor violet.
In Konsole kan dit ook met `lab-thema raaf` en `lab-thema flux`.
Open **Werkbank** om de fictieve sensor zonder internet uit te proberen.
**Handleiding** opent de instructies in Kate. Start **Terminal** voor
`werkbank-check` of kies **OpenCode** voor de lokale AI-omgeving.
Een externe AI-dienst heeft een verbinding en een eigen account nodig.

## De consoleversie op de Ventoy-stick zetten

1. Richt een USB-stick in met Ventoy (via `ventoy.net`).
2. Kopieer `ai-werkplek-live.iso` naar de hoofdmap of naar een map zoals `/ISO/`.
3. Werp de stick veilig uit en start de doelcomputer op vanaf USB.
4. Kies `ai-werkplek-live.iso` in het Ventoy-menu. Probeer eerst *Normal mode*.

> **Secure Boot:** deze proefversie heeft geen geteste ondertekeningsketen.
> Controleer bij twijfel eerst in een VM of de ISO opstart.

## Werken in de live-omgeving

Na het opstarten ben je direct klaar:

- Automatische login als gebruiker **`deck`** op het eerste scherm (`tty1`).
- **NetworkManager** staat aan: bekabeld netwerk werkt via DHCP, wifi stel je in met
  `nmtui`.
- OpenCode en de terminal luisteren lokaal op 4096 en 7681. De ISO heeft
  een tekstconsole. Start `opencode2` of gebruik de SSH-tunnel uit het vorige hoofdstuk.
- **`nieuw-project`** staat klaar om direct een project met `AGENTS.md`, leeslijst en
  taxonomie aan te maken.

Wachtwoordlogin via **SSH** blijft in de live-ISO bewust uitgeschakeld. Wil je op afstand
inloggen, zet dan eerst je publieke SSH-sleutel in `~/.ssh/authorized_keys`.

## Blijvend installeren op schijf

In de live-modus draait alles vanuit het werkgeheugen. Na een herstart zijn lokale
wijzigingen dus weg. Wil je er een vaste installatie van maken?

1. Partitioneer de doel-SSD met `parted` of `gdisk` (512 MB EFI-partitie voor `/boot` en
   een ext4-partitie voor `/` met label `nixos`).
2. Mount beide onder `/mnt` en `/mnt/boot`.
3. Genereer je hardwareconfiguratie: `sudo nixos-generate-config --root /mnt`.
4. Neem `ai-werkplek` op in `/mnt/etc/nixos/flake.nix` en schakel
   `services.aiWerkplek` in met je eigen gebruiker en SSH-sleutel.
5. Voer `sudo nixos-install --flake /mnt/etc/nixos#<host>` uit en herstart.

## Let op bestandsgrootte bij releases

De huidige live-ISO met `zstd` is ongeveer 2,2 GB groot. Dat past moeiteloos op elke
moderne Ventoy-stick. Wil je hem ooit publiceren op een dienst met een 2,0 GiB
bestandslimiet, schakel dan in `nix/profiles/live-iso.nix` over op
`squashfsCompression = "xz"` of laat extra pakketten weg.
