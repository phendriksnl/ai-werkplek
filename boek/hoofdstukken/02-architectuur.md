# Architectuur

Het kernidee van **ai-werkplek** is eenvoudig: definieer de software, diensten en
gewoontes één keer in Nix, en exporteer dezelfde basis naar verschillende doelen.

## Overzicht in één plaatje

```
                  ┌──────────────────────────────────────┐
                  │       ai-werkplek (flake.nix)        │
                  │  packages + homeModules + nixosMod   │
                  └──────────────────┬───────────────────┘
        ┌────────────────────────────┼────────────────────────────┐
        ▼                            ▼                            ▼
 Bestaande Linux              Hypervisor / Server            Mobiel / USB
 - nix develop                - Proxmox VMA (qmrestore)      - Ventoy Live ISO
 - Home Manager               - QCOW2 (QEMU/libvirt/PVE)     - UEFI + BIOS
 - Nix-laag op Debian         - Proxmox LXC (+ gast-LXC)     - Direct bruikbaar
```

## De onderdelen in de repository

Elke map heeft één duidelijke taak:

| Map of bestand | Taak |
|---|---|
| `flake.nix` | Hoofdingang: shells, modules, NixOS-configuraties en exports |
| `nix/packages.nix` | Gedeelde pakketlijsten (`kern` en `volledig`) |
| `nix/modules/home.nix` | Home Manager-laag voor bestaande Linux-systemen |
| `nix/modules/nixos.nix` | Systeemmodule `services.aiWerkplek` met diensten en tuning |
| `nix/modules/guest.nix` | Isolatiemodule `services.aiWerkplek.guests` voor teamgenoten |
| `nix/profiles/` | Profielen voor VM, VMA, QCOW2, LXC, gast-LXC en live-ISO |
| `nix/scripts/` | Hulpscripts: `opencode-projecten`, `werkplek-opruimen`, `nieuw-project` |
| `scripts/` | Bouw-, test- en uitrolscripts voor exports en website |
| `docs/` en `boek/` | Korte handleidingen, AI-werkwijze en bron van dit boek |

## Twee pakketprofielen

Niet elke machine heeft dezelfde schijf- en geheugenruimte. Daarom kent ai-werkplek twee
profielen:

- **`kern`** (lichtgewicht): basis-CLI (`git`, `gh`, `ripgrep`, `fd`, `fzf`, `jq`,
  `gitleaks`, `syncthing`, enz.), de terminal- en webtools (`tuios`, `ttyd`) en de
  AI-agents (`opencode2`, `opencode`, `codex`, `gemini-cli`, optioneel `claude-code`).
  Dit profiel wordt standaard gebruikt voor de Ventoy live-ISO en de gast-LXC.
- **`volledig`**: alles uit `kern`, aangevuld met compilers en language servers:
  Rust (`rustup`, `sccache`, `cargo-sweep`, `cargo-zigbuild`), Node 22, Bun, Python met
  `uv`, Zig, GCC, `pyright`, `gopls`, `typescript-language-server`, `clang-tools` en
  optioneel embedded tooling (`esptool`).

## Browser en terminal delen dezelfde sessies

Op een NixOS-werkplek draaien standaard twee webdiensten naast SSH:

- **OpenCode-server (poort 4096):** gestart met `serve --service`. Daardoor kunnen
  terminal en browser dezelfde sessies, projecten en AI-providers gebruiken.
- **Webterminal (poort 7681):** `ttyd` opent de vaste `tuios`-sessie `main`. Sluit je
  de browser of valt je verbinding weg, dan draaien je agents en builds gewoon door.

> **Tip:** zet deze poorten richting het internet altijd achter een reverse proxy met
> eigen inloglaag (bijvoorbeeld Caddy met SSO). Open poort 4096 en 7681 in de firewall
> alleen voor het adres van die proxy.

## Build-optimalisaties en onderhoud

Zware ontwikkelprojecten (zoals Rust) vreten schijfruimte en tijd. Daarom schakelt
ai-werkplek standaard drie verbeteringen in:

1. **Nix-tuning:** parallelle builds (`max-jobs = auto`, `cores = 0`), extra binary cache
   van `nix-community`, ruime downloadbuffer en `auto-optimise-store`.
2. **Gedeelde Rust-cache:** `sccache` als compiler-wrapper met compactere debuginfo in
   dev-profielen. Zo compileer je gedeelde dependencies maar één keer.
3. **Wekelijks opruimen:** een systemd-timer draait `werkplek-opruimen` (oude
   `target`-mappen met `cargo-sweep` en oude Nix-generaties ouder dan 30 dagen).
