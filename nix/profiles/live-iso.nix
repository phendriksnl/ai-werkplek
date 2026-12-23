# Bootbare Live/Installer ISO, geschikt voor Ventoy (UEFI + Legacy BIOS) en VM CD-boot.
# Bouwen (werkt zonder KVM!): nix build .#iso
{ modulesPath, lib, pkgs, ... }:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
    ./vm.nix
  ];

  image.baseName = lib.mkForce "nextlab-live";
  isoImage = {
    volumeID = lib.mkDefault "NEXTLAB";
    makeEfiBootable = true;
    makeUsbBootable = true;
    squashfsCompression = "zstd";
  };

  # In live-omgeving gebruiken we het kernprofiel om ISO-grootte en RAM-gebruik vriendelijk te houden
  services.aiWerkplek = {
    profile = lib.mkForce "kern";
    enableWebServices = true;
    openFirewallForWeb = false;
    # Op een live-stick is wachtwoordloos inloggen op de lokale console handig; SSH blijft beperkt
    allowPasswordlessSudo = true;
  };

  # Auto-login op lokale tty1 zodat je direct op de live-werkplek zit
  services.getty.autologinUser = lib.mkForce "nextlab";
  services.qemuGuest.enable = lib.mkDefault true;

  # Netwerk direct actief via NetworkManager (makkelijk wifi op laptop via `nmtui`)
  networking.useDHCP = lib.mkForce false;
  networking.networkmanager.enable = true;
  networking.wireless.enable = lib.mkForce false;

  # ZFS uitschakelen is niet nodig; laat ext4/vfat/exfat (Ventoy!) aan
  boot.supportedFilesystems = [ "ext4" "vfat" "exfat" "btrfs" ];

  # Extra live-gemak: partitie- & installatietools
  environment.systemPackages = with pkgs; [
    parted
    gptfdisk
    dosfstools
    exfatprogs
  ];

  services.openssh.settings = {
    PermitRootLogin = lib.mkForce "no";
    PasswordAuthentication = lib.mkForce false;
  };
}
