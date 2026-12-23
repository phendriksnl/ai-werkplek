# Gastwerkplek voor een teamgenoot

Een gast krijgt eigen projecten en een eigen AI-account. Test de grenzen zelf. LXC deelt de hostkernel en de template bevat geen firewallregels voor je LAN. Houd de netwerkkaart los tot de hostfirewall is ingesteld.

Je hebt twee keuzes:

## Optie A: Aparte Proxmox LXC-container (aanbevolen)

De schoonste isolatie: eigen filesystem, eigen RAM/CPU/schijflimiet, eigen IP-adres en eenvoudig weg te gooien of opnieuw op te bouwen.

```bash
# 1. Bouw de gast-template (werkt zonder KVM)
nix build .#guest-lxc

# 2. Upload de .tar.xz naar Proxmox (local:vztmpl) en maak een unprivileged LXC
pct create <vmid> local:vztmpl/ai-werkplek-gast-lxc.tar.xz \
  --hostname ai-werkplek-gast \
  --cores 4 --memory 8192 --rootfs local-zfs:32 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --unprivileged 1 --features nesting=1
```

Zet in je firewall (Proxmox of router) een uitgaande regel op deze container:
- Sta internet (443/80/22) en DNS toe.
- Blokkeer RFC1918 / je eigen LAN- en VPN-bereiken.
- Sta eventueel alleen SSH (22) toe naar een specifieke demoserver met een *forced command*.

Start daarna met `pct start <vmid>`. Gebruik `pct enter <vmid>` voor beheer. De webpoorten luisteren alleen lokaal. Gebruik een lokale reverse proxy met aanmelding of een SSH-tunnel met je eigen sleutel. Geef de gast een eigen AI-provideraccount. In het gastprofiel mag alleen root de Nix-daemon gebruiken; de starter en OpenCode zijn vooraf geïnstalleerd.

## Optie B: Extra geïsoleerde gebruiker op dezelfde machine

`services.aiWerkplek.guests` is experimenteel. De sandbox geldt alleen voor het dienstproces. Geef op een gedeelde host geen extra SSH-toegang. Controleer andere lokale diensten, gedeelde mappen en eigen netwerkbereiken.

```nix
{
  imports = [ ai-werkplek.nixosModules.default ];

  services.aiWerkplek = {
    enable = true;
    user = "beheerder";

    guests.teamgenoot = {
      enable = true;
      opencodePort = 4097;
      allowedCorsOrigins = [ "https://opencode-gast.example.org" ];
      allowedDnsIPs = [ "<dns-server-ip>" ];
      allowedSshTargets = [ "<demo-server-ip>" ];
      extraBindPaths = [ "/srv/git/project-gast.git" ];
      memoryMax = "12G";
      cpuQuota = "600%";
    };
  };
}
```

Wat deze module automatisch regelt:
- Eigen Linux-gebruiker zonder `sudo` en met thuismap `0700`.
- **Geen** toegang tot de Nix-daemon (niet in `nix.settings.allowed-users`), zodat de gast niet via builds het interne netwerk kan bereiken.
- Systemd-sandboxing op `opencode-<naam>.service`: `NoNewPrivileges`, `PrivateTmp`, `ProtectHome=tmpfs` (alleen eigen home + `extraBindPaths` zichtbaar), `ProtectProc=invisible`, `ProtectSystem=full`, `MemoryMax` en `CPUQuota`.
- `nftables`-keten `ai_werkplek_guest_<naam>` die uitgaand verkeer voor die gebruiker beperkt tot internet, eigen lokale dev-poorten en de opgegeven DNS/SSH-doelen.

## Checklist voor het openstellen

1. Publieke reverse proxy met SSO (bijv. Caddy + oauth2-proxy/Kanidm met aparte groep).
2. Reverse proxy stuurt het Basic-auth wachtwoord uit `~/.config/opencode/service.json` mee naar de gast-instantie (buiten git!).
3. Houd `4097` op localhost. Test dat een bezoek zonder sessie naar de login gaat.
4. De teamgenoot koppelt zijn eigen AI-account (nooit de sleutels van de beheerder).
5. Code-uitwisseling via een bare git-repo met `pre-receive` hook en `gitleaks`-controle voordat je naar GitHub pusht.
