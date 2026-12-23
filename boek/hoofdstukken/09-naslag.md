# Naslag en begrippen

## Begrippenlijst

- **Nix-flake:** een zelfstandige Nix-projectdefinitie (`flake.nix` + `flake.lock`) die
  pakketten, shells, modules en images reproduceerbaar vastlegt.
- **Home Manager:** een tool om de persoonlijke gebruikersomgeving (pakketten, shell,
  dotfiles, user-services) declaratief met Nix te beheren.
- **devShell:** een tijdelijke shell-omgeving via `nix develop` zonder blijvende
  systeemwijzigingen.
- **LXC:** een lichtgewicht Linux-container op een hypervisor zoals Proxmox VE. Deelt
  de hostkernel maar heeft een eigen bestandssysteem en netwerk.
- **QCOW2 / VMA:** schijf- en backupformaten voor virtuele machines. VMA is specifiek
  voor Proxmox VE (`qmrestore`); QCOW2 werkt breed op QEMU, libvirt en Proxmox.
- **Ventoy:** een bootloader voor USB-sticks waarop je ISO-bestanden direct kopieert
  zonder de stick steeds opnieuw te flashen.
- **tuios:** terminal-windowmanager en multiplexer met daemon en gedeelde sessies over
  SSH en browser.
- **ttyd:** lichtgewicht webterminal die een terminalcommando (zoals `tuios attach`)
  via de browser beschikbaar maakt.
- **sccache:** gedeelde compiler-cache (onder andere voor Rust) waardoor dependencies
  over meerdere projecten maar één keer gebouwd worden.
- **Taxonomie:** een vaste indeling van knoop- en relatiesoorten (Probleem, Concept,
  Techniek, Oplossing, Bron) om kennis en projectkeuzes overzichtelijk te koppelen.
- **Leeslijst / claim:** gestructureerd overzicht van bronnen met status en korte,
  verifieerbare uitspraken inclusief vindplaats.
- **Forced command:** een SSH-sleutelbeperking waardoor een sleutel aan de serverkant
  maar één vooraf gekozen commando mag uitvoeren.

## Belangrijkste poorten en paden

| Onderdeel | Standaard |
|---|---|
| OpenCode web-UI / achtergrondserver | poort `4096` (eerste gast standaard `4097`) |
| `ttyd` webterminal (`tuios attach -c main`) | poort `7681` |
| Projectenmap | `~/projecten` |
| OpenCode wachtwoordbestand | `~/.config/opencode/service.json` |
| OpenCode sessiedatabase | `~/.local/share/opencode/` |
| Gedeelde Rust build-cache | `~/.cache/sccache` |

## Veelgebruikte commando's

```bash
# Direct in een shell werken
nix develop
nix develop .#kern

# Nieuw project starten met AGENTS.md, leeslijst en taxonomie
nieuw-project <naam>

# Exports bouwen
./scripts/exporteer.sh iso
./scripts/exporteer.sh lab-iso
./scripts/exporteer.sh proxmox-lxc
./scripts/exporteer.sh guest-lxc
./scripts/exporteer.sh vm-qcow2
./scripts/exporteer.sh proxmox-vma

# Controles draaien
nix flake check --no-build
gitleaks detect --source . --verbose

# Dit boek opnieuw bouwen
./boek/bouw.sh
```

## Links

- **Repository:** `https://github.com/phendriksnl/ai-werkplek`
- **Overzichtssite:** `https://ai-werkplek.barfu.nl`
- **Ventoy:** `https://www.ventoy.net`
- **Nix:** `https://nixos.org`
- **OpenCode:** `https://opencode.ai`
- **tuios:** `https://github.com/Gaurav-Gosain/tuios`
