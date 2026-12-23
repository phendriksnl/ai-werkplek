# Gedeeld NixOS-basisprofiel voor alle ai-werkplek VM- en live-images.
{ lib, pkgs, ... }:
{
  system.stateVersion = "26.05";

  networking.hostName = lib.mkDefault "ai-werkplek";
  networking.useDHCP = lib.mkDefault true;

  time.timeZone = lib.mkDefault "Europe/Amsterdam";
  i18n.defaultLocale = lib.mkDefault "nl_NL.UTF-8";
  console.keyMap = lib.mkDefault "us";

  services.qemuGuest.enable = lib.mkDefault true;
  services.aiWerkplek = {
    enable = true;
    user = lib.mkDefault "deck";
    profile = lib.mkDefault "volledig";
    enableWebServices = lib.mkDefault true;
    openFirewallForWeb = lib.mkDefault true;
  };

  # Zorg dat seriële console op hypervisors (Proxmox, virsh console, QEMU) werkt
  boot.kernelParams = [ "console=ttyS0,115200" "console=tty0" ];
  boot.zfs.forceImportRoot = false;

  # Duidelijke welkomstmelding bij SSH/console-login
  users.motd = ''
    Welkom bij ai-werkplek (NixOS)!
      - OpenCode web-UI : http://<ip>:4096  (wachtwoord: ~/.config/opencode/service.json)
      - Webterminal     : http://<ip>:7681  (tuios-sessie 'main')
      - Projecten       : ~/projecten       (automatisch aangemeld in OpenCode)
      - Snelstart       : `t` (tuios attach) of `opencode2`
  '';
}
