# Onderhoud en beveiliging

Een werkplek die je elke dag gebruikt, moet voorspelbaar blijven en niet langzaam
volstromen of verouderen. Dit hoofdstuk bundelt de vaste onderhouds- en
veiligheidsgewoonten.

## Pakketten en flake bijwerken

Alle versies zitten vast in `flake.lock`. Bijwerken doe je bewust en in één stap:

```bash
nix flake update
nix flake check --no-build
```

Bevalt de update? Commit dan het vernieuwde `flake.lock` en voer op NixOS of met Home
Manager de switch opnieuw uit. Gaat er iets mis, dan rol je met Nix direct terug naar de
vorige generatie.

## Schijfruimte beheren

De wekelijkse timer `werkplek-opruimen` draait elke zondagochtend om 04:00:

- **`cargo-sweep`:** verwijdert Rust `target`-bestanden die ouder zijn dan 30 dagen.
- **`nix-collect-garbage`:** verwijdert oude profielgeneraties en ruimt daarna
  ongebruikte store-paden op. Die paden kunnen jonger zijn dan 30 dagen.

De gedeelde `sccache`-cache kun je op elk moment inspecteren met:

```bash
sccache --show-stats
```

## Geheimenbeleid

Regel één: **nooit een geheim in git.** Concreet betekent dat:

- API-sleutels, OAuth-credentials en reverse-proxy-wachtwoorden staan in aparte
  bestanden met strenge rechten (`0600`) buiten elke repository.
- Draai vóór elke publieke push of zichtbaarheidswijziging:

```bash
gitleaks detect --source . --verbose
```

- Gebruik op gedeelde machines altijd aparte AI-provideraccounts per gebruiker.

## Netwerk en toegang

De standaardinstellingen zijn bewust streng:

- **SSH:** alleen inloggen met sleutels (`PasswordAuthentication = false`,
  `PermitRootLogin = "no"`).
- **Webdiensten:** houd de terminal lokaal. Gebruik voor OpenCode een SSH-tunnel
  of een beveiligde proxy met expliciete bronadressen.
- **Reverse-proxy headers:** strip in de proxy binnenkomende `Authorization`- en
  identiteitsheaders voordat de authenticatie-check draait.

## Back-ups

Omdat de configuratie in git staat, hoef je alleen je **data** veilig te stellen:

- Je projecten in `~/projecten` (bij voorkeur gepusht naar git).
- Gedeelde documenten via Syncthing (met versiehistorie op je server).
- Lokale OpenCode-sessies in `~/.local/share/opencode/`.
- Eventuele eigen geheimenbestanden in `~/.config/` (versleuteld buiten publieke repos).

## Checklist voor een nieuwe installatie

1. Repository gekloond of image/ISO gestart.
2. Eigen SSH-sleutel toegevoegd (en wachtwoordlogin uit gelaten).
3. Eigen AI-provider(s) gekoppeld in OpenCode.
4. Reverse proxy en firewall ingesteld als de webdiensten op afstand bereikbaar zijn.
5. `nieuw-project` en `nix flake check --no-build` kort getest.
