# NextLAB (NixOS Live Desktop)

> Repo heette eerder `ai-werkplek`.

[![NextLAB 4K-achtergrond met zeshoekig embleem en oscilloscoopgolven](art/NextLAB.jpg)](docs/VENTOY.md)

`./scripts/exporteer.sh nextlab-iso` bouwt **NextLAB** (`export/nextlab-live.iso`): een eigen
NixOS-distributie op basis van AI Lab (KDE Plasma 6) met eigen OS-branding (`os-release`,
bootmenu, BIOS/EFI-splashes en KDE *Over dit systeem*-logo), 4K-wallpaper en `nextlab-thema`
(`nextlab` als standaard, plus `raaf` en `flux`).

## AI Lab · KDE Plasma 6

[![Raaf: geometrische vogel en blauwe printbanen](art/Raaf.jpg)](docs/VENTOY.md)

`./scripts/exporteer.sh lab-iso` bouwt een aparte grafische live-ISO.
Kies **Raaf** of [**Flux**](art/Flux.jpg) op het bureaublad. OpenCode,
de lokale seriële lezer en de werkbankgids hebben eigen snelkoppelingen.
Zie [Ventoy en de live-sessie](docs/VENTOY.md) voor de beperkingen.

## Reparatieproject

```bash
nix develop github:phendriksnl/nextlab#werkbank
nieuw-project --reparatie proefbank
werkbank-check
```

[Werkbankgids](voorbeelden/werkbank/WERKBANK.md) · [Seriële lezer met demo](https://nextlab.barfu.nl/werkbank/).
Gebruik de tools lokaal op de Linux-machine met de kabel. De standaardcontrole
toont de versies van dfu-util en OpenOCD. Alleen `werkbank-check --dfu` vraagt
de DFU-lijst op. Er is geen automatische reset of firmware-upload.

**Voor mens en AI:** [AGENTS.md](AGENTS.md) beschrijft Patricks werkwijze,
de tools en de route van een Rust-idee naar een draaiende toepassing.
`nieuw-project --agents` toont de instructies. Elk nieuw project krijgt een
bewerkbare kopie. Bestaande projecten blijven intact.

```bash
nix develop .#kern
nieuw-project --wasm leestijd
cd ~/projecten/leestijd
cat WASM.md
```

[Bekijk het complete Rust/Wasm-voorbeeld](voorbeelden/leestijd/WASM.md).

[Het Werkplekboek (PDF)](https://nextlab.barfu.nl/boek/werkplekboek.pdf) ·
[Hoe ik AI gebruik](docs/AI-WERKWIJZE.md) · [Gastwerkplek](docs/GASTWERKPLEK.md)

```bash
nix develop .#kern
nieuw-project leesproef
cd ~/projecten/leesproef
nieuw-project --bron "Pro Git" https://git-scm.com/book/nl/v2
nieuw-project --boom
nieuw-project --gids
```

Elke starter maakt een eigen Git-map met leeslijst, taxonomie, agentinstructies,
besluitenlog en een offline kopie van de gids. De volledige Leeswerk-server is apart.
Voor de site: bouw eerst `./boek/bouw.sh`, daarna `./scripts/deploy-site.sh` (uitroldoel: zie `deploy.env.example`).

Een reproduceerbare **AI-ontwikkelwerkplek** als **Nix-flake**, gebaseerd op de dagelijkse setup van de referentie-werkplek (een Debian 13 + Nix LXC-container).
Eén bron van waarheid om dezelfde werkplek op te zetten als:

1. **Nix-laag op bestaande Linux** (bijv. Debian 13 + Nix met Home Manager of `nix develop`).
2. **Hypervisor-VM of LXC-container** (Proxmox VMA, universele QCOW2 voor QEMU/libvirt/Proxmox, of Proxmox LXC tarball).
3. **Bootbare Live/Installer ISO voor Ventoy** (UEFI + Legacy BIOS, direct vanaf USB te starten).

- **Conceptsite:** https://nextlab.barfu.nl
- **Documentatie:** [docs/CONCEPT.md](docs/CONCEPT.md) · [docs/HYPERVISOR.md](docs/HYPERVISOR.md) · [docs/VENTOY.md](docs/VENTOY.md)

## Wat zit erin?

| Laag | Inhoud |
|---|---|
| **AI-agents** | OpenCode (`opencode` + `opencode2` uit `numtide/llm-agents.nix`), Claude Code, Codex, Gemini CLI |
| **Web & terminal** | `opencode serve --service` (`:4096`), `ttyd` + `tuios` webterminal (`:7681`), automatische projectregistratie (`opencode-projecten`) |
| **Dev & talen** | Rust (`rustup`, `sccache`, `cargo-sweep`, `cargo-zigbuild`), Node 22, Bun, Python/`uv`, Zig, GCC, LSP's (`pyright`, `gopls`, `typescript-language-server`, `clang-tools`), optioneel `esptool` |
| **CLI & workflow** | `git`, `gh`, `gitleaks`, `ripgrep`, `fd`, `fzf`, `bat`, `eza`, `delta`, `lazygit`, `btop`, `zoxide`, `jq`, `yq-go`, `direnv` + `nix-direnv`, `shellcheck`, `ast-grep`, `syncthing` |
| **Beheer & tuning** | Nix build-tuning (`max-jobs=auto`, `nix-community` cache, `auto-optimise-store`), wekelijkse opschoontimer (`werkplek-opruimen`), SSH-sleutelbeheer, firewall-opties |

> Geheimen, tokens en wachtwoorden zitten **nooit** in deze repo. Reverse proxy/SSO (zoals Caddy + Kanidm/oauth2-proxy) blijft optioneel buiten de flake te koppelen via `allowedCorsOrigins` en `allowedWebSourceIPs`.

## Snelstart

### 1. Direct in een shell (overal waar Nix draait)
```bash
nix develop                # volledig profiel
nix develop .#kern         # lichtgewicht (AI + CLI, zonder compilers/LSP)
```

### 2. Blijvend op een bestaande Debian/Ubuntu/NixOS-machine
```bash
home-manager switch --flake .#deck
```
Of importeer `self.homeModules.default` / `self.nixosModules.default` in je eigen flake.

### 3. Exports bouwen voor hypervisor of Ventoy
```bash
./scripts/exporteer.sh iso           # Bootbare Live/Installer ISO (Ventoy, bouwt zonder KVM)
./scripts/exporteer.sh proxmox-lxc   # Proxmox LXC template .tar.xz (bouwt zonder KVM)
./scripts/exporteer.sh guest-lxc     # Gastcontainer met kernprofiel
./scripts/exporteer.sh vm-qcow2      # Universele QCOW2 VM-image (QEMU/libvirt/Proxmox)
./scripts/exporteer.sh proxmox-vma   # Proxmox VMA-backup voor `qmrestore`
./scripts/exporteer.sh lab-iso       # KDE Plasma 6 voor Ventoy
./scripts/exporteer.sh nextlab-iso   # NextLAB distro (KDE Plasma 6 + eigen branding/wallpaper)
AI_TCG=1 ./scripts/exporteer.sh all  # Alle zes, ook op een bouwmachine zonder KVM
(cd export && sha256sum -c SHA256SUMS)
```

Zie [docs/HYPERVISOR.md](docs/HYPERVISOR.md) voor importeren in Proxmox VE, QEMU/libvirt en VirtualBox, en [docs/VENTOY.md](docs/VENTOY.md) voor starten vanaf een Ventoy USB-stick.

## Structuur

```text
flake.nix                    Hoofdflake: devShells, home/nixos modules, VM/LXC/ISO exports
nix/packages.nix             Gedeelde pakketlijsten (kern / volledig)
nix/modules/home.nix         Home Manager module (tools, bash, cargo/sccache, direnv, timers)
nix/modules/nixos.nix        NixOS module `services.aiWerkplek` (diensten, firewall, Nix-tuning)
nix/profiles/                vm, proxmox-vma, qcow2, proxmox-lxc, live-iso
nix/scripts/                 opencode-projecten en werkplek-opruimen
scripts/                     exporteer.sh, vm-test-lokaal.sh, deploy-site.sh
docs/                        Concept, Hypervisor-gids, Ventoy-gids
site/                        Statische conceptsite (nextlab.barfu.nl)
```

## Controles draaien

```bash
nix flake check --no-build   # controleer evaluatie van alle outputs en exports
```

## Licentie

MIT (zie [LICENSE-MIT](LICENSE-MIT)).
