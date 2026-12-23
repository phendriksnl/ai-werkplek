{ pkgs, lib, ... }:
let
  # Houd de prioriteit hoger dan mkForce uit de console-ISO.
  live = lib.mkOverride 40;
  theme = pkgs.writeShellScriptBin "lab-thema" ''
    set -eu
    case "''${1:-raaf}" in
      raaf) image=${../../art/Raaf.jpg}; color='#14d9ef' ;;
      flux) image=${../../art/Flux.jpg}; color='#bf88ff' ;;
      *) echo 'Gebruik: lab-thema raaf|flux' >&2; exit 2 ;;
    esac
    plasma-apply-colorscheme BreezeDark
    plasma-apply-colorscheme --accent-color "$color"
    plasma-apply-wallpaperimage "$image"
  '';
  launcher = name: icon: exec: pkgs.writeText "${name}.desktop" ''
    [Desktop Entry]
    Type=Application
    Name=${name}
    Icon=${icon}
    Exec=${exec}
    Terminal=false
  '';
  shortcuts = {
    OpenCode = launcher "OpenCode" "applications-development" "chromium http://127.0.0.1:4096";
    Werkbank = launcher "Werkbank" "utilities-system-monitor" "chromium file://${../../voorbeelden/werkbank}/index.html";
    Handleiding = launcher "Handleiding" "help-contents" "kate ${../../voorbeelden/werkbank}/WERKBANK.md ${../../AGENTS.md}";
    Terminal = launcher "Terminal" "utilities-terminal" "konsole --workdir /home/deck/projecten";
    Raaf = launcher "Raaf" "preferences-desktop-wallpaper" "lab-thema raaf";
    Flux = launcher "Flux" "preferences-desktop-wallpaper" "lab-thema flux";
  };
in {
  image.baseName = live "ai-werkplek-lab";
  isoImage.volumeID = live "AI_LAB";
  isoImage.edition = "lab";
  services.getty.autologinUser = live null;
  services.desktopManager.plasma6 = { enable = true; enableQt5Integration = false; };
  services.displayManager = {
    plasma-login-manager.enable = true;
    autoLogin = { enable = true; user = "deck"; };
  };
  services.udisks2.enable = true;
  fonts.fontconfig.enable = true;
  xdg = {
    autostart.enable = true;
    icons.enable = true;
    mime.enable = true;
    sounds.enable = true;
  };
  programs.kde-pim.enable = false;
  environment.plasma6.excludePackages = [ pkgs.kdePackages.plasma-workspace-wallpapers ];
  environment.systemPackages = [ theme pkgs.chromium pkgs.kdePackages.kate pkgs.kdePackages.konsole ];
  environment.etc."xdg/autostart/ai-lab.desktop".source =
    launcher "AI-Lab" "preferences-desktop" "${theme}/bin/lab-thema raaf";
  systemd.tmpfiles.rules = [
    "d /home/deck/Desktop 0755 deck users -"
    "C /home/deck/.config/user-dirs.dirs 0644 deck users - ${pkgs.writeText "dirs" ''XDG_DESKTOP_DIR="$HOME/Desktop"''}"
  ] ++ lib.mapAttrsToList (name: file:
    "C /home/deck/Desktop/${name}.desktop 0755 deck users - ${file}") shortcuts;
}
