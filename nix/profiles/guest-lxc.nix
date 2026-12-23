# Proxmox LXC-profiel voor een losse, afgeschermde gast-/teamgenootwerkplek (bijv. voor Ian).
# Voordeel t.o.v. een gedeelde host: eigen kernel-namespace, eigen RAM/CPU/schijflimiet en eigen IP.
# Bouwen (zonder KVM): nix build .#guest-lxc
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

  services.qemuGuest.enable = lib.mkForce false;
  boot.kernelParams = lib.mkForce [ ];
  image.baseName = lib.mkForce "ai-werkplek-gast-lxc";

  # Aparte container voor een teamgenoot: standaard kernprofiel zonder wachtwoordloze sudo
  # en zonder onbedoelde toegang tot beheertools.
  services.aiWerkplek = {
    user = lib.mkForce "gast";
    profile = lib.mkForce "kern";
    allowPasswordlessSudo = lib.mkForce false;
    enableSyncthing = false;
    openFirewallForWeb = false;
  };

  users.users.gast.extraGroups = lib.mkForce [ ];
  nix.settings.trusted-users = lib.mkForce [ "root" ];
  nix.settings.allowed-users = lib.mkForce [ "root" ];
}
