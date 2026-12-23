# Proxmox VE VM-export (VMA-backup, klaar voor `qmrestore`).
# Bouwen: nix build .#proxmox-vma
{ modulesPath, lib, ... }:
{
  imports = [
    (modulesPath + "/virtualisation/proxmox-image.nix")
    ./vm.nix
  ];

  proxmox = {
    filenameSuffix = "ai-werkplek";
    qemuConf = {
      name = "ai-werkplek";
      cores = 4;
      memory = 8192;
      bios = "seabios";
      net0 = "virtio=00:00:00:00:00:00,bridge=vmbr0";
    };
    qemuExtraConf.balloon = 2048;
    cloudInit.enable = true;
  };

  # Cloud-init beheert netwerk en SSH-sleutels op Proxmox
  networking.useDHCP = lib.mkForce false;
  services.openssh.settings.PasswordAuthentication = lib.mkDefault false;
  virtualisation.diskSize = 24576;
}
