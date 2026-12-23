# Een gastwerkplek voor een teamgenoot

Soms wil je een teamgenoot een eigen AI-werkplek op jouw server geven, bijvoorbeeld om
samen aan een project of demo te bouwen. Dan wil je twee dingen tegelijk:

1. Hij krijgt een fijne, complete omgeving met OpenCode, `nieuw-project`, leeslijst en
   taxonomie.
2. Hij kan **niet** bij jouw thuismap, jouw geheimen, jouw AI-accounts of de rest van
   je interne netwerk.

In `ai-werkplek` kun je dat op twee manieren aanpakken.

## Optie A: Aparte Proxmox LXC-container (aanbevolen)

De schoonste grens is een eigen unprivileged container. Daarmee krijgt de teamgenoot
een eigen bestandssysteem, eigen CPU- en geheugenlimieten en een eigen IP-adres. Is het
experiment klaar, maak dan eerst een reservekopie van het werk. LXC deelt de kernel
met de host. Voor onbekende gebruikers verdient een aparte VM de voorkeur.

```bash
# 1. Bouw de gast-template (zonder KVM)
./scripts/exporteer.sh guest-lxc

# 2. Upload naar Proxmox en maak een unprivileged container
scp export/ai-werkplek-gast-lxc.tar.xz root@<proxmox>:/var/lib/vz/template/cache/
pct create <vmid> local:vztmpl/ai-werkplek-gast-lxc.tar.xz \
  --hostname ai-werkplek-gast --cores 4 --memory 8192 \
  --rootfs local-zfs:32 --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --unprivileged 1 --features nesting=1
```

Belangrijke firewallregels voor de gast-LXC:

- **Uitgaand:** sta internet (HTTPS/HTTP/SSH naar buiten) en DNS toe; blokkeer alle
  privé- en VPN-bereiken.
- **Uitzondering (optioneel):** sta alleen SSH (poort 22) toe naar een specifieke
  demoserver waar een *forced command* de uitrol beperkt.
- **Inkomend:** beide webdiensten luisteren standaard lokaal. Gebruik SSH met een
  eigen publieke sleutel voor `gast` of een lokale proxy met aanmelding.
  Start pas na het instellen van de netwerkregels. Gebruik `pct enter` voor beheer.

## Optie B: Geïsoleerde gebruiker op dezelfde host

De experimentele module `nix/modules/guest.nix` beperkt het dienstproces.
Een gewone SSH-shell valt buiten die sandbox. Activeer ook de hoofdmodule
en geef gasten op een gedeelde host geen aparte shelltoegang.

```nix
services.aiWerkplek.guests.teamgenoot = {
  enable = true;
  opencodePort = 4097;
  allowedCorsOrigins = [ "https://opencode-gast.example.org" ];
  allowedDnsIPs = [ "192.0.2.53" ];
  allowedSshTargets = [ "192.0.2.20" ];
  extraBindPaths = [ "/srv/git/project-gast.git" ];
  memoryMax = "8G";
  cpuQuota = "400%";
};
```

Wat deze module automatisch afdwingt:

- **Geen sudo en dichte thuismap:** `homeMode = "0700"`, geen extra groepen.
- **Nix-daemon geblokkeerd:** de gast staat bewust **niet** in
  `nix.settings.allowed-users`. Zo kan hij niet via de build-daemon ongemerkt het
  interne netwerk bereiken.
- **Systemd-sandboxing:** `NoNewPrivileges`, `PrivateTmp`, `ProtectHome = "tmpfs"`
  (alleen eigen map en `extraBindPaths` zichtbaar), `ProtectProc = "invisible"` en
  vaste RAM/CPU-grenzen.
- **Netwerkfilter per gebruiker:** een `nftables`-keten laat alleen eigen lokale
  lokale poortbereiken, internet en de opgegeven DNS/SSH-doelen door.
  Controleer ook de eigen netwerkroutes en overige diensten op die poortbereiken.

## Inloggen en code delen

- **Browsertoegang:** zet een reverse proxy met SSO (zoals Caddy met oauth2-proxy en
  een aparte gebruikersgroep) voor de OpenCode-poort.
- **Eigen AI-account:** de teamgenoot koppelt in OpenCode altijd zijn eigen
  provideraccount, nooit dat van de beheerder.
- **Veilig samenwerken in Git:** laat de gast pushen naar een aparte branch of bare
  git-repo met een `pre-receive` hook. Voer daarna een `gitleaks`-controle uit voordat
  je wijzigingen naar een publieke repository doorzet.
