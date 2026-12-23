# Universele hypervisor QCOW2-export voor QEMU, KVM/libvirt, Proxmox (`qm importdisk`) en OpenStack.
# Bouwen: nix build .#vm-qcow2
{ modulesPath, ... }:
{
  imports = [
    (modulesPath + "/virtualisation/disk-image.nix")
    ./vm.nix
  ];

  virtualisation.diskSize = 24576;
  image = {
    baseName = "ai-werkplek";
    format = "qcow2";
    efiSupport = true;
  };

  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
    "virtio_scsi"
    "virtio_net"
    "ahci"
    "sd_mod"
    "uas"
  ];
}
