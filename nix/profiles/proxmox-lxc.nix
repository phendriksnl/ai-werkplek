# Proxmox LXC template tarball (.tar.xz) — lichtgewicht NixOS-container variant (zoals de referentie-werkplek).
# Bouwen (werkt zonder KVM!): nix build .#proxmox-lxc
{ modulesPath, lib, ... }:
{
  imports = [
    (modulesPath + "/virtualisation/proxmox-lxc.nix")
    ./vm.nix
  ];

  proxmoxLXC = {
    enable = true;
    manageNetwork = false;
    privileged = false;
  };

  # In LXC zijn qemu-guest en kernel-params niet nodig
  services.qemuGuest.enable = lib.mkForce false;
  boot.kernelParams = lib.mkForce [ ];
  image.baseName = lib.mkForce "nextlab-lxc";
}
