# Home Manager module voor ai-werkplek.
# Werkt zowel op NixOS als op Debian/Ubuntu + Nix (zoals de referentie-werkplek).
{ opencode2Voor ? (_: null) }:
{ config, lib, pkgs, ... }:

let
  cfg = config.aiWerkplek;
  pakketten = import ../packages.nix {
    inherit pkgs;
    opencode2 = opencode2Voor pkgs.stdenv.hostPlatform.system;
    includeUnfree = cfg.includeUnfree;
    includeEmbedded = cfg.includeEmbedded;
  };
in
{
  options.aiWerkplek = {
    enable = lib.mkEnableOption "ai-werkplek gebruikersomgeving";

    profile = lib.mkOption {
      type = lib.types.enum [ "kern" "volledig" ];
      default = "volledig";
      description = "Pakketprofiel: 'kern' (licht, AI + CLI) of 'volledig' (incl. Rust/LSP/compilers).";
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

    projectDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/projecten";
      description = "Basismap waarin alle codeprojecten staan.";
    };

    sccacheMaxSize = lib.mkOption {
      type = lib.types.str;
      default = "30G";
      description = "Maximale grootte van de gedeelde sccache-cache.";
    };

    enableSyncthing = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activeer Syncthing user-service voor synchronisatie van gedeelde mappen.";
    };

    enableCleanupTimer = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Wekelijkse opschoontimer (cargo-sweep + nix-collect-garbage >30d).";
    };

    gitName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optionele Git user.name.";
    };

    gitEmail = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optionele Git user.email.";
    };

    instructionsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optioneel AGENTS.md / instructiebestand om te koppelen naar ~/.config/opencode/AGENTS.md.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages =
      if cfg.profile == "kern" then pakketten.kern else pakketten.volledig;

    home.sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.cargo/bin"
      "$HOME/.nix-profile/bin"
    ];

    home.sessionVariables = {
      EDITOR = lib.mkDefault "vi";
      OPENCODE_DISABLE_AUTOUPDATE = "1";
      SCCACHE_CACHE_SIZE = cfg.sccacheMaxSize;
    };

    programs.bash = {
      enable = true;
      shellAliases = {
        t = "tuios attach main -c";
        ll = "eza -la";
        lg = "lazygit";
      };
      initExtra = ''
        if [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
          . "$HOME/.nix-profile/etc/profile.d/nix.sh"
        fi
        if command -v direnv >/dev/null 2>&1; then
          eval "$(direnv hook bash)"
        fi
        if command -v zoxide >/dev/null 2>&1; then
          eval "$(zoxide init bash)"
        fi
      '';
    };

    programs.direnv = {
      enable = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
    };

    programs.git = lib.mkIf (cfg.gitName != null || cfg.gitEmail != null) {
      enable = true;
      settings = {
        init.defaultBranch = "main";
        user = lib.filterAttrs (_: v: v != null) {
          name = cfg.gitName;
          email = cfg.gitEmail;
        };
      };
    };

    # Gedeelde Rust build-cache en snellere dev-builds
    home.file.".cargo/config.toml" = lib.mkIf (cfg.profile == "volledig") {
      text = ''
        [build]
        rustc-wrapper = "${pkgs.sccache}/bin/sccache"

        [profile.dev]
        debug = "line-tables-only"

        [profile.dev.package."*"]
        debug = false

        [profile.test]
        debug = "line-tables-only"
      '';
    };

    home.file.".config/sccache/config" = lib.mkIf (cfg.profile == "volledig") {
      text = ''
        cache_dir = "${config.home.homeDirectory}/.cache/sccache"
        max_size = "${cfg.sccacheMaxSize}"
      '';
    };

    home.file.".config/opencode/AGENTS.md" = lib.mkIf (cfg.instructionsFile != null) {
      source = cfg.instructionsFile;
    };

    services.syncthing.enable = cfg.enableSyncthing;

    systemd.user.services.werkplek-opruimen = lib.mkIf cfg.enableCleanupTimer {
      Unit.Description = "Oude Rust-builds en Nix-generaties opruimen";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "werkplek-opruimen" (builtins.readFile ../scripts/werkplek-opruimen.sh)} ${lib.escapeShellArg cfg.projectDir}";
      };
    };

    systemd.user.timers.werkplek-opruimen = lib.mkIf cfg.enableCleanupTimer {
      Unit.Description = "Wekelijkse opschoonronde voor ai-werkplek";
      Timer = {
        OnCalendar = "Sun 04:00";
        Persistent = true;
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };
}
