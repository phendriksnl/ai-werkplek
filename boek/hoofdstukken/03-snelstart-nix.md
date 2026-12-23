# Snelstart met Nix

Heb je al een Linux-machine (Debian, Ubuntu, Fedora of NixOS) met Nix geïnstalleerd? Dan
hoef je geen VM of USB-stick te bouwen om direct te beginnen.

## Optie 1: Tijdelijke shell met `nix develop`

Met `nix develop` laad je de complete gereedschapskist in één shell, zonder iets blijvend
aan je systeem te veranderen:

```bash
git clone https://github.com/phendriksnl/ai-werkplek.git
cd ai-werkplek

# Volledige omgeving (incl. compilers en LSP's)
nix develop

# Of lichtgewicht (alleen AI-agents, CLI en tuios/ttyd)
nix develop .#kern
```

Dit is ook de veiligste manier om eerst te kijken welke tools erin zitten en of ze passen
bij jouw manier van werken.

## Optie 2: Blijvend met Home Manager

Wil je dat de tools, bash-aliases (`t`, `ll`, `lg`), `direnv`, `sccache`-configuratie,
Syncthing en de wekelijkse opschoontimer altijd klaarstaan op je bestaande Debian- of
Ubuntu-machine? Gebruik dan Home Manager:

```bash
home-manager switch --flake .#deck
```

Pas voor een andere gebruikersnaam of thuismap `home.username` en `home.homeDirectory`
aan, of importeer `homeModules.default` in je eigen flake:

```nix
{
  inputs.ai-werkplek.url = "github:phendriksnl/ai-werkplek";
  inputs.nixpkgs.follows = "ai-werkplek/nixpkgs";
  inputs.home-manager.follows = "ai-werkplek/home-manager";

  outputs = { home-manager, ai-werkplek, nixpkgs, ... }: {
    homeConfigurations.jouwnaam = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        ai-werkplek.homeModules.default
        {
          home.username = "jouwnaam";
          home.homeDirectory = "/home/jouwnaam";
          home.stateVersion = "26.05";
          aiWerkplek.enable = true;
          aiWerkplek.includeUnfree = false;
          aiWerkplek.profile = "volledig";
        }
      ];
    };
  };
}
```

## Optie 3: Volledige NixOS-machine

Op een NixOS-host importeer je `nixosModules.default`. Daarmee krijg je behalve alle
tools ook de gebruiker, Nix-tuning, SSH-basisconfig, OpenCode web-UI, `ttyd`/`tuios`,
`opencode-projecten`, `nieuw-project` en de opschoontimer:

```nix
services.aiWerkplek = {
  enable = true;
  user = "jouwnaam";
  profile = "volledig";
  includeUnfree = false;
  openFirewallForWeb = true;
  authorizedKeys = [ "ssh-ed25519 AAAA... jouwnaam" ];
  allowedCorsOrigins = [ "https://opencode.example.org" ];
  allowedWebSourceIPs = [ "192.0.2.10" ];
};
```

> **Tip:** `allowedWebSourceIPs` gebruikt de nftables-firewall van NixOS. Vul daar het
> IP-adres van je beveiligde reverse proxy in voor OpenCode. De terminal blijft lokaal.

## Eerste controle

Na installatie kun je met een paar korte commando's controleren of alles op zijn plek
staat:

```bash
opencode2 --version
tuios --version
nieuw-project --help
nix flake check --no-build
```
