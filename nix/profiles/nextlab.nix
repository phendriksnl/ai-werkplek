# NextLAB: eigen NixOS-distributie op basis van ai-werkplek (KDE Plasma 6).
# Bouwen: ./scripts/exporteer.sh nextlab-iso
{ pkgs, lib, ... }:
let
  live = lib.mkOverride 30;
  logo = ../../art/nextlab-logo.svg;
  theme = pkgs.writeShellScriptBin "nextlab-thema" ''
    set -eu
    case "''${1:-nextlab}" in
      nextlab) image=${../../art/NextLAB.jpg}; color='#14e7fd' ;;
      raaf) image=${../../art/Raaf.jpg}; color='#14d9ef' ;;
      flux) image=${../../art/Flux.jpg}; color='#bf88ff' ;;
      *) echo 'Gebruik: nextlab-thema nextlab|raaf|flux' >&2; exit 2 ;;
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
in
{
  # OS-identiteit & /etc/os-release
  system.nixos = {
    distroId = live "nextlab";
    distroName = live "NextLAB";
    variantName = live "NextLAB Live Desktop";
    variant_id = live "nextlab-desktop";
  };

  networking.hostName = live "nextlab";

  # ISO-metadata & boot-branding (Ventoy / BIOS / UEFI)
  image.baseName = live "nextlab-desktop";
  isoImage = {
    volumeID = live "NEXTLAB";
    edition = live "nextlab";
    appendToMenuLabel = live " — NextLAB Live";
    splashImage = live ../../art/nextlab-boot-bios.png;
    efiSplashImage = live ../../art/nextlab-boot-efi.png;
    grubTheme = live null;
  };

  # Welkomstmelding bij SSH/console-login
  users.motd = live ''
    Welkom bij NextLAB (NixOS Live Desktop)!
      - OpenCode web-UI : http://127.0.0.1:4096
      - Webterminal     : http://127.0.0.1:7681  (tuios-sessie 'main')
      - Projecten       : ~/projecten       (automatisch aangemeld in OpenCode)
      - Thema wisselen  : `nextlab-thema nextlab|raaf|flux`
      - Snelstart       : `t` (tuios attach) of `opencode2`
  '';

  # KDE Plasma theming, logo en "Over dit systeem"
  environment.systemPackages = [ theme ];
  environment.etc = {
    "xdg/autostart/ai-lab.desktop".source = live (pkgs.writeText "ai-lab-hidden.desktop" ''
      [Desktop Entry]
      Type=Application
      Name=AI-Lab
      Hidden=true
    '');
    "xdg/autostart/nextlab.desktop".source =
      launcher "NextLAB" "${logo}" "${theme}/bin/nextlab-thema nextlab";
    "xdg/kcm-about-distrorc".text = ''
      [General]
      LogoPath=${logo}
      Website=https://ai-werkplek.barfu.nl
      Variant=Live Desktop (KDE Plasma 6)
    '';
    "pixmaps/nextlab-logo.svg".source = logo;
  };

  systemd.tmpfiles.rules = [
    "C /home/nextlab/Desktop/NextLAB.desktop 0755 nextlab users - ${launcher "NextLAB" "${logo}" "${theme}/bin/nextlab-thema nextlab"}"
  ];
}
