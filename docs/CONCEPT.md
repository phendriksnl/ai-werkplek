# Concept: ai-werkplek

## Probleem

Een moderne AI-ontwikkelwerkplek groeit al snel organisch: een Debian-container hier, los geïnstalleerde CLI-agents daar, een paar systemd-units, handmatige `nix.conf`-tuning, een webterminal en gedeelde build-caches. Dat werkt geweldig zolang die ene machine blijft draaien — maar bij een herinstallatie, een tweede laptop, een gastgebruiker of een test-VM kost het opnieuw opbouwen onnodig veel tijd.

## Kernidee

**Eén declaratieve Nix-flake als bron van waarheid**, met meerdere *delivery targets*:

```text
                    ┌──────────────────────────────────────┐
                    │       ai-werkplek (flake.nix)        │
                    │  packages + homeModules + nixosMod   │
                    └──────────────────┬───────────────────┘
          ┌────────────────────────────┼────────────────────────────┐
          ▼                            ▼                            ▼
  Bestaande Linux               Hypervisor / Server            Mobiel / USB
  • nix develop                 • Proxmox VMA (qmrestore)      • Ventoy Live ISO
  • Home Manager                • QCOW2 (QEMU/libvirt/PVE)     • UEFI + Legacy BIOS
  • (bv. Debian + Nix in LXC)   • Proxmox LXC tarball          • Direct bruikbaar
```

### Ontwerpprincipes

1. **Scheiding tussen omgeving en geheimen**
   - Alle software, diensten, timers, firewall-structuur en build-tuning zitten in git.
   - API-sleutels, OAuth-logins, SSH-privésleutels, Kanidm-tokens en reverse-proxy auth staan **altijd** buiten de flake.
2. **Terminal en browser delen dezelfde sessies**
   - `opencode2 serve --service` (`:4096`) fungeert tegelijk als achtergrondserver voor de CLI en de web-UI.
   - `ttyd` (`:7681`) koppelt aan de blijvende `tuios`-sessie `main` (met `linger` aan).
   - Een sessie die je in de browser start, hervat je naadloos via SSH of telefoon.
3. **Snelle herhaalbare builds**
   - Nix `max-jobs = auto`, `cores = 0`, 32 parallelle substituties, `nix-community` binary cache.
   - Rust-builds via gedeelde `sccache`-cache (`30G`) en lichtere debuginfo in `dev`.
   - Wekelijkse opschoonronde met `cargo-sweep` en `nix-collect-garbage`.
4. **Veilige grenzen & optionele multi-user isolatie**
   - Alleen SSH-sleutels als login; webpoorten kunnen via `allowedWebSourceIPs` beperkt worden tot je reverse proxy (bijv. Caddy + Kanidm/oauth2-proxy).
   - Voor gedeelde machines (bijvoorbeeld met een tweede gebruiker op dezelfde werkplek) is per-gebruiker isolatie mogelijk: eigen `opencode`-instantie, eigen poort, `ProtectHome=tmpfs`, nftables-beperking op uitgaand verkeer en geen toegang tot de Nix-daemon als die het interne netwerk bereikt.
5. **Twee pakketprofielen**
   - `kern`: lichtgewicht (AI-agents, CLI-tools, `tuios`, `ttyd`, `git`, `syncthing`) — ideaal voor de Ventoy live-ISO en kleine VM's.
   - `volledig`: alles voor dagelijks werk (incl. Rust, Zig, Node 22, Bun, Python/`uv`, LSP's, `sccache`, `esptool`).

## Roadmap

| Fase | Status | Doel |
|---|---|---|
| **0 — Inventarisatie** | Klaar | Referentie-setup van de werkplek in kaart (pakketten, systemd, tuning, firewall) |
| **1 — Nix-flake & modules** | Gestart | `flake.nix`, `homeModules.default`, `nixosModules.default`, `devShells` |
| **2 — Exports (VM & ISO)** | Gestart | `iso` (Ventoy), `proxmox-lxc`, `vm-qcow2`, `proxmox-vma`, `scripts/exporteer.sh` |
| **3 — Reverse-proxy & SSO sjablonen** | Gepland | Optionele Caddy/oauth2-proxy/Kanidm en multi-user module (tweede gebruiker met eigen instantie) |
| **4 — CI / Automatische releases** | Gepland | GitHub Actions die ISO/QCOW2/LXC controleert en als release publiceert |
| **5 — Persistentie op Ventoy** | Gepland | Optionele persistente partitie voor projecten/config vanaf USB |

## Oorsprong

Afgeleid van de echte **referentie-werkplek**, een LXC-container met Debian 13 + Nix (met OpenCode 2, Claude Code, `tuios`, `ttyd`, `sccache`, Syncthing).
