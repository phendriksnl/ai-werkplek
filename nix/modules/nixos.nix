# Herbruikbare NixOS-module voor een complete, declaratieve AI-werkplek.
# Omvat: gebruiker, Nix-tuning, SSH, OpenCode web-UI, ttyd+tuios webterminal,
# automatische projectregistratie, firewall (optioneel beperkt tot reverse proxy),
# wekelijkse opschoontimer en optioneel Syncthing.
{ opencode2Voor ? (_: null) }:
{ config, lib, pkgs, ... }:

let
  cfg = config.services.aiWerkplek;
  opencodePkg =
    let oc2 = opencode2Voor pkgs.stdenv.hostPlatform.system;
    in if cfg.useOpencode2 && oc2 != null then oc2 else pkgs.opencode;

  pakketten = import ../packages.nix {
    inherit pkgs;
    opencode2 = if cfg.useOpencode2 then opencode2Voor pkgs.stdenv.hostPlatform.system else null;
    includeUnfree = cfg.includeUnfree;
    includeEmbedded = cfg.includeEmbedded;
  };

  projectDir = "/home/${cfg.user}/projecten";

  opencodeProjectenScript = pkgs.writeShellApplication {
    name = "opencode-projecten";
    runtimeInputs = [ pkgs.bash pkgs.coreutils pkgs.curl pkgs.jq ];
    text = builtins.readFile ../scripts/opencode-projecten.sh;
  };

  opruimenScript = pkgs.writeShellApplication {
    name = "werkplek-opruimen";
    runtimeInputs = [ pkgs.bash pkgs.coreutils pkgs.cargo-sweep pkgs.nix ];
    text = builtins.readFile ../scripts/werkplek-opruimen.sh;
  };
in
{
  options.services.aiWerkplek = {
    enable = lib.mkEnableOption "ai-werkplek (OpenCode web, ttyd+tuios, dev- & AI-tooling)";

    user = lib.mkOption {
      type = lib.types.str;
      default = "deck";
      description = "Primaire werkplekgebruiker.";
    };

    profile = lib.mkOption {
      type = lib.types.enum [ "kern" "volledig" ];
      default = "volledig";
      description = "Pakketprofiel: 'kern' (lichter, sneller) of 'volledig' (incl. compilers/LSP/Rust).";
    };

    useOpencode2 = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Gebruik opencode2 (indien beschikbaar via input) voor de achtergrondserver.";
    };

    includeUnfree = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Neem unfree pakketten (zoals claude-code) op.";
    };

    includeEmbedded = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Neem embedded tools (zoals esptool) op.";
    };

    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Publieke SSH-sleutels voor de werkplekgebruiker.";
    };

    allowPasswordlessSudo = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Sta sudo zonder wachtwoord toe voor de werkplekgebruiker.";
    };

    enableWebServices = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start opencode-web (:4096) en claude-web ttyd+tuios (:7681).";
    };

    opencodePort = lib.mkOption {
      type = lib.types.port;
      default = 4096;
      description = "Poort voor opencode serve --service.";
    };

    terminalPort = lib.mkOption {
      type = lib.types.port;
      default = 7681;
      description = "Poort voor ttyd (tuios attach -c main).";
    };

    allowedCorsOrigins = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Toegestane CORS-origins voor de OpenCode web-UI (bijv. https://opencode.example.org).";
    };

    allowedWebSourceIPs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Beperk poorten 4096/7681 in de firewall tot deze IP's (leeg = open op vertrouwde interface).";
    };

    openFirewallForWeb = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Open poorten voor opencode-web en terminal-web in de NixOS firewall.";
    };

    enableSyncthing = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Start Syncthing als systeemdienst voor de werkplekgebruiker.";
    };

    enableCleanupTimer = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Wekelijkse timer voor cargo-sweep en nix-collect-garbage (>30 dagen).";
    };

    nixMaxCacheMB = lib.mkOption {
      type = lib.types.int;
      default = 256;
      description = "download-buffer-size in MB voor Nix.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Gebruiker met linger zodat user-services/tuios-daemon doorlopen zonder SSH-sessie
    users.users.${cfg.user} = {
      isNormalUser = true;
      home = "/home/${cfg.user}";
      description = "AI-werkplek gebruiker";
      extraGroups = [ "wheel" "networkmanager" "dialout" ];
      linger = true;
      openssh.authorizedKeys.keys = cfg.authorizedKeys;
      shell = pkgs.bashInteractive;
    };

    security.sudo.wheelNeedsPassword = !cfg.allowPasswordlessSudo;

    # Nix build-optimalisaties (afgeleid van CT 126 tuning)
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [ "root" cfg.user ];
      allowed-users = [ "root" cfg.user ];
      max-jobs = "auto";
      cores = 0;
      max-substitution-jobs = 32;
      http-connections = 64;
      download-buffer-size = cfg.nixMaxCacheMB * 1024 * 1024;
      keep-outputs = true;
      keep-derivations = true;
      auto-optimise-store = true;
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };

    # Pakketten op systeemniveau zodat ook niet-login shells/services alles vinden
    environment.systemPackages =
      (if cfg.profile == "kern" then pakketten.kern else pakketten.volledig)
      ++ [ opencodeProjectenScript opruimenScript ];

    # SSH standaard aan (sleutel-login aanbevolen)
    services.openssh = {
      enable = lib.mkDefault true;
      settings = {
        PermitRootLogin = lib.mkDefault "no";
        PasswordAuthentication = lib.mkDefault false;
        KbdInteractiveAuthentication = lib.mkDefault false;
      };
    };

    # Maak ~/projecten en ~/.config/opencode aan bij activatie
    systemd.tmpfiles.rules = [
      "d /home/${cfg.user}/projecten 0755 ${cfg.user} users -"
      "d /home/${cfg.user}/.config/opencode 0755 ${cfg.user} users -"
      "d /home/${cfg.user}/.cache/sccache 0755 ${cfg.user} users -"
    ];

    # Handige shell-integratie voor alle gebruikers
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # OpenCode web-UI en gedeelde achtergrondserver (:4096)
    systemd.services.opencode-web = lib.mkIf cfg.enableWebServices {
      description = "OpenCode server en web-UI (ai-werkplek)";
      after = [ "network-online.target" "nix-daemon.service" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      environment = {
        HOME = "/home/${cfg.user}";
        TERM = "xterm-256color";
        OPENCODE_DISABLE_AUTOUPDATE = "1";
        OPENCODE_URL = "http://127.0.0.1:${toString cfg.opencodePort}";
        PATH = lib.mkForce "/run/current-system/sw/bin:/home/${cfg.user}/.local/bin:/home/${cfg.user}/.cargo/bin";
      };
      serviceConfig = {
        User = cfg.user;
        WorkingDirectory = projectDir;
        ExecStart =
          let
            corsFlags = lib.concatMapStringsSep " " (o: "--cors ${lib.escapeShellArg o}") cfg.allowedCorsOrigins;
          in
          "${opencodePkg}/bin/${if cfg.useOpencode2 && (opencode2Voor pkgs.stdenv.hostPlatform.system) != null then "opencode2" else "opencode"} serve --service --hostname 0.0.0.0 --port ${toString cfg.opencodePort} ${corsFlags}";
        ExecStartPost = "${opencodeProjectenScript}/bin/opencode-projecten ${projectDir}";
        Restart = "on-failure";
        RestartSec = 3;
      };
    };

    # Automatisch nieuwe projecten uit ~/projecten aanmelden
    systemd.services.opencode-projecten = lib.mkIf cfg.enableWebServices {
      description = "Projecten in ~/projecten aanmelden bij OpenCode";
      after = [ "opencode-web.service" ];
      requisite = [ "opencode-web.service" ];
      environment = {
        HOME = "/home/${cfg.user}";
        OPENCODE_URL = "http://127.0.0.1:${toString cfg.opencodePort}";
      };
      serviceConfig = {
        Type = "oneshot";
        User = cfg.user;
        ExecStart = "${opencodeProjectenScript}/bin/opencode-projecten ${projectDir}";
      };
    };

    systemd.timers.opencode-projecten = lib.mkIf cfg.enableWebServices {
      description = "Elke 10 minuten nieuwe projecten aanmelden bij OpenCode";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitActiveSec = "10min";
      };
    };

    # Webterminal via ttyd → tuios-sessie "main" (:7681)
    systemd.services.claude-web = lib.mkIf cfg.enableWebServices {
      description = "ttyd webterminal naar tuios-sessie main (ai-werkplek)";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      environment = {
        HOME = "/home/${cfg.user}";
        TERM = "xterm-256color";
        PATH = lib.mkForce "/run/current-system/sw/bin:/home/${cfg.user}/.local/bin:/home/${cfg.user}/.cargo/bin";
      };
      serviceConfig = {
        User = cfg.user;
        WorkingDirectory = "/home/${cfg.user}";
        ExecStart = "${pkgs.ttyd}/bin/ttyd --port ${toString cfg.terminalPort} --writable --check-origin --max-clients 3 -t titleFixed=ai-werkplek -t fontSize=15 ${pkgs.tuios}/bin/tuios attach -c main";
        Restart = "on-failure";
        RestartSec = 3;
      };
    };

    # Optionele Syncthing-daemon
    services.syncthing = lib.mkIf cfg.enableSyncthing {
      enable = true;
      user = cfg.user;
      dataDir = "/home/${cfg.user}";
      configDir = "/home/${cfg.user}/.config/syncthing";
    };

    # Wekelijkse opschoontimer
    systemd.services.werkplek-opruimen = lib.mkIf cfg.enableCleanupTimer {
      description = "Oude Rust-builds en Nix-generaties opruimen";
      serviceConfig = {
        Type = "oneshot";
        User = cfg.user;
        ExecStart = "${opruimenScript}/bin/werkplek-opruimen ${projectDir}";
      };
    };

    systemd.timers.werkplek-opruimen = lib.mkIf cfg.enableCleanupTimer {
      description = "Wekelijkse opschoonronde voor ai-werkplek";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "Sun 04:00";
        Persistent = true;
      };
    };

    # Firewall: open SSH + (indien gewenst) beperkte toegang tot webpoorten
    networking.nftables.enable = lib.mkIf (cfg.enableWebServices && cfg.openFirewallForWeb && cfg.allowedWebSourceIPs != [ ]) (lib.mkDefault true);
    networking.firewall = {
      enable = lib.mkDefault true;
      allowedTCPPorts = lib.optionals (cfg.enableWebServices && cfg.openFirewallForWeb && cfg.allowedWebSourceIPs == [ ]) [
        cfg.opencodePort
        cfg.terminalPort
      ];
      extraInputRules = lib.mkIf (cfg.enableWebServices && cfg.openFirewallForWeb && cfg.allowedWebSourceIPs != [ ]) ''
        ${lib.concatMapStringsSep "\n" (ip: ''
          ip saddr ${ip} tcp dport { ${toString cfg.opencodePort}, ${toString cfg.terminalPort} } accept
        '') cfg.allowedWebSourceIPs}
      '';
    };
  };
}
