# Multi-user gastmodule voor ai-werkplek.
# Maakt een sterk afgeschermde werkplekgebruiker aan op dezelfde host (zonder sudo,
# zonder toegang tot de Nix-daemon, zonder zicht op /home/<beheerder> en zonder
# uitgaande toegang tot privé/LAN-netwerken behalve expliciet toegestane DNS/SSH-doelen).
{ opencode2Voor ? (_: null) }:
{ config, lib, pkgs, ... }:

let
  cfg = config.services.aiWerkplek;
  guests = cfg.guests or { };

  mkGuestNft = name: g:
    let
      dnsRules = lib.concatMapStringsSep "\n"
        (ip: "ip daddr ${ip} meta l4proto { tcp, udp } th dport 53 accept")
        g.allowedDnsIPs;
      sshRules = lib.concatMapStringsSep "\n"
        (ip: "ip daddr ${ip} tcp dport 22 accept")
        g.allowedSshTargets;
    in
    pkgs.writeText "ai-werkplek-guest-${name}.nft" ''
      table inet ai_werkplek_guest_${name} {}
      delete table inet ai_werkplek_guest_${name}
      table inet ai_werkplek_guest_${name} {
        chain output {
          type filter hook output priority filter; policy accept;
          meta skuid != "${name}" accept
          ct state established,related accept
          fib daddr type local tcp dport { ${toString g.opencodePort}, 30000-30999, 32768-60999 } accept
          fib daddr type local udp dport { 32768-60999 } accept
          fib daddr type local counter reject
          ${dnsRules}
          ${sshRules}
          ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16, 100.64.0.0/10, 224.0.0.0/4 } counter reject
          ip6 daddr { fc00::/7, fe80::/10, ff00::/8 } counter reject
        }
      }
    '';

  guestType = lib.types.submodule ({ name, ... }: {
    options = {
      enable = lib.mkEnableOption "geïsoleerde gastwerkplek voor ${name}" // { default = true; };

      opencodePort = lib.mkOption {
        type = lib.types.port;
        default = 4097;
        description = "Eigen OpenCode-poort voor deze gastgebruiker.";
      };

      allowedCorsOrigins = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Toegestane CORS-origins (bijv. https://opencode-gast.example.org).";
      };

      allowedDnsIPs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Interne DNS-servers (IPv4) die de gast mag bereiken op poort 53.";
      };

      allowedSshTargets = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Specifieke interne IPv4-adressen waar de gast via SSH (22) heen mag (bv. demoserver met forced command).";
      };

      extraBindPaths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra mappen die zichtbaar mogen zijn ondanks ProtectHome=tmpfs (bv. bare git-repo).";
      };

      authorizedKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Optionele publieke SSH-sleutels voor deze gastgebruiker.";
      };

      memoryMax = lib.mkOption {
        type = lib.types.str;
        default = "8G";
        description = "Systemd MemoryMax-limiet voor de OpenCode-dienst van deze gast.";
      };

      cpuQuota = lib.mkOption {
        type = lib.types.str;
        default = "400%";
        description = "Systemd CPUQuota-limiet (bv. 400% = max 4 cores).";
      };
    };
  });

  enabledGuests = lib.filterAttrs (_: g: g.enable) guests;
  oc2 = opencode2Voor pkgs.stdenv.hostPlatform.system;
  opencodeBin = if oc2 != null then "${oc2}/bin/opencode2" else "${pkgs.opencode}/bin/opencode";
in
{
  options.services.aiWerkplek.guests = lib.mkOption {
    type = lib.types.attrsOf guestType;
    default = { };
    description = "Afgeschermde gast-/teamgenootwerkplekken op dezelfde machine.";
  };

  config = lib.mkIf (enabledGuests != { }) {
    networking.nftables.enable = lib.mkDefault true;

    # Gastgebruikers: geen sudo, geen extra groepen, eigen afgeschermde thuismap.
    users.users = lib.mapAttrs (name: g: {
      isNormalUser = true;
      home = "/home/${name}";
      homeMode = "0700";
      description = "Geïsoleerde ai-werkplek gast (${name})";
      extraGroups = [ ];
      openssh.authorizedKeys.keys = g.authorizedKeys;
      shell = pkgs.bashInteractive;
    }) enabledGuests;

    systemd.tmpfiles.rules = lib.flatten (lib.mapAttrsToList (name: _: [
      "d /home/${name}/projecten 0700 ${name} users -"
      "d /home/${name}/.config/opencode 0700 ${name} users -"
    ]) enabledGuests);

    # Per gast: nftables-isolatiedienst + afgeschermde OpenCode-server.
    systemd.services =
      (lib.mapAttrs' (name: g: lib.nameValuePair "ai-werkplek-net-${name}" {
        description = "Uitgaande netwerkisolatie voor gastwerkplek ${name}";
        before = [ "opencode-${name}.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.nftables}/bin/nft -f ${mkGuestNft name g}";
          ExecStop = "${pkgs.nftables}/bin/nft delete table inet ai_werkplek_guest_${name}";
        };
      }) enabledGuests)
      //
      (lib.mapAttrs' (name: g: lib.nameValuePair "opencode-${name}" {
        description = "Afgeschermde OpenCode-server voor ${name}";
        after = [ "network-online.target" "ai-werkplek-net-${name}.service" ];
        wants = [ "network-online.target" ];
        requires = [ "ai-werkplek-net-${name}.service" ];
        wantedBy = [ "multi-user.target" ];
        environment = {
          HOME = "/home/${name}";
          XDG_RUNTIME_DIR = "/run/opencode-${name}";
          TERM = "xterm-256color";
          OPENCODE_DISABLE_AUTOUPDATE = "1";
          PATH = lib.mkForce "/run/current-system/sw/bin:/home/${name}/.cargo/bin:/home/${name}/.local/bin";
        };
        serviceConfig = {
          User = name;
          WorkingDirectory = "/home/${name}/projecten";
          RuntimeDirectory = "opencode-${name}";
          RuntimeDirectoryMode = "0700";
          ExecStart =
            let
              corsFlags = lib.concatMapStringsSep " " (o: "--cors ${lib.escapeShellArg o}") g.allowedCorsOrigins;
            in
            "${opencodeBin} serve --service --hostname 127.0.0.1 --port ${toString g.opencodePort} ${corsFlags}";
          Restart = "on-failure";
          RestartSec = 3;
          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectHome = "tmpfs";
          BindPaths = [ "/home/${name}" ] ++ g.extraBindPaths;
          ProtectProc = "invisible";
          ProtectSystem = "full";
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectControlGroups = true;
          MemoryMax = g.memoryMax;
          CPUQuota = g.cpuQuota;
          TasksMax = 2048;
        };
      }) enabledGuests);

    # Let op: gastgebruikers staan bewust NIET in nix.settings.allowed-users,
    # zodat zij via de Nix-daemon geen interne netwerktoegang kunnen krijgen.
  };
}
