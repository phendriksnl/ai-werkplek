{
  description = "ai-werkplek: reproduceerbare AI-ontwikkelwerkplek als Nix-flake, hypervisor-VM export en Ventoy live-ISO";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # OpenCode 2 (opencode2) komt uit numtide/llm-agents.nix; eigen input voor binary cache-hits.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs = { self, nixpkgs, home-manager, llm-agents, ... }:
    let
      lib = nixpkgs.lib;
      systemen = [ "x86_64-linux" "aarch64-linux" ];
      forSystemen = f: lib.genAttrs systemen f;

      # Unfree alleen expliciet voor claude-code toestaan.
      unfreeToegestaan = [ "claude-code" ];
      nixpkgsConfig.allowUnfreePredicate = p: builtins.elem (lib.getName p) unfreeToegestaan;

      pkgsVoor = system: import nixpkgs {
        inherit system;
        config = nixpkgsConfig;
      };

      opencode2Voor = system:
        llm-agents.packages.${system}.opencode2 or null;

      pakkettenVoor = system: import ./nix/packages.nix {
        pkgs = pkgsVoor system;
        opencode2 = opencode2Voor system;
      };
    in
    {
      # Direct te gebruiken in elke bestaande Linux/macOS-shell met Nix:
      #   nix develop
      #   nix develop .#kern
      devShells = forSystemen (system:
        let
          pkgs = pkgsVoor system;
          pakketten = pakkettenVoor system;
        in
        {
          default = pkgs.mkShell {
            name = "ai-werkplek";
            packages = pakketten.volledig;
            shellHook = ''
              export OPENCODE_DISABLE_AUTOUPDATE=1
              echo "ai-werkplek (volledig) geladen — start met: opencode2, claude, codex, gemini, of tuios"
            '';
          };

          kern = pkgs.mkShell {
            name = "ai-werkplek-kern";
            packages = pakketten.kern;
            shellHook = ''
              export OPENCODE_DISABLE_AUTOUPDATE=1
              echo "ai-werkplek (kern) geladen — lichtgewicht profiel"
            '';
          };
        });

      # Herbruikbare modules voor eigen dotfiles/hosts
      homeModules.default = import ./nix/modules/home.nix { inherit opencode2Voor; };
      nixosModules.default = { ... }: {
        imports = [
          (import ./nix/modules/nixos.nix { inherit opencode2Voor; })
          (import ./nix/modules/guest.nix { inherit opencode2Voor; })
        ];
      };
      nixosModules.guest = import ./nix/modules/guest.nix { inherit opencode2Voor; };

      # Kant-en-klare Home Manager-configuratie voor Debian/Ubuntu + Nix (zoals CT 126)
      homeConfigurations.deck = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsVoor "x86_64-linux";
        modules = [
          self.homeModules.default
          {
            home.username = "deck";
            home.homeDirectory = "/home/deck";
            home.stateVersion = "26.05";
            aiWerkplek.enable = true;
          }
        ];
      };

      # NixOS-configuraties voor VM's, LXC-templates en bootbare Ventoy ISO
      nixosConfigurations = {
        vm = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            {
              nixpkgs.config = nixpkgsConfig;
              boot.loader.systemd-boot.enable = lib.mkDefault true;
              boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;
              fileSystems."/" = lib.mkDefault {
                device = "/dev/disk/by-label/nixos";
                fsType = "ext4";
                autoResize = true;
              };
            }
            ./nix/profiles/vm.nix
          ];
        };

        proxmox-vma = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            { nixpkgs.config = nixpkgsConfig; }
            ./nix/profiles/proxmox-vma.nix
          ];
        };

        vm-qcow2 = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            { nixpkgs.config = nixpkgsConfig; }
            ./nix/profiles/qcow2.nix
          ];
        };

        proxmox-lxc = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            { nixpkgs.config = nixpkgsConfig; }
            ./nix/profiles/proxmox-lxc.nix
          ];
        };

        guest-lxc = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            { nixpkgs.config = nixpkgsConfig; }
            ./nix/profiles/guest-lxc.nix
          ];
        };

        live = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            self.nixosModules.default
            { nixpkgs.config = nixpkgsConfig; }
            ./nix/profiles/live-iso.nix
          ];
        };
      };

      packages.aarch64-linux.nieuw-project = (pakkettenVoor "aarch64-linux").starter;
      # Export-artefacten voor hypervisors en Ventoy
      packages.x86_64-linux = {
        nieuw-project = (pakkettenVoor "x86_64-linux").starter;
        iso = self.nixosConfigurations.live.config.system.build.isoImage;
        proxmox-lxc = self.nixosConfigurations.proxmox-lxc.config.system.build.tarball;
        guest-lxc = self.nixosConfigurations.guest-lxc.config.system.build.tarball;
        vm-qcow2 = self.nixosConfigurations.vm-qcow2.config.system.build.image;
        proxmox-vma = self.nixosConfigurations.proxmox-vma.config.system.build.VMA;
        vm-toplevel = self.nixosConfigurations.vm.config.system.build.toplevel;
        default = self.packages.x86_64-linux.iso;
      };

      # Snelle evaluatie- en rooktests: nix flake check --no-build (of volledig met KVM)
      checks.x86_64-linux =
        let
          pkgs = pkgsVoor "x86_64-linux";
        in
        {
          dev-shell-default = self.devShells.x86_64-linux.default;
          dev-shell-kern = self.devShells.x86_64-linux.kern;
          home-deck = self.homeConfigurations.deck.activationPackage;
          eval-exports = pkgs.writeText "eval-exports" (builtins.concatStringsSep "\n" [
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.iso.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.proxmox-lxc.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.vm-qcow2.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.proxmox-vma.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.vm-toplevel.drvPath)
          ]);
        };
    };
}
