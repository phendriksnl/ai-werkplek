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

          werkbank = pkgs.mkShell {
            packages = [ pakketten.starter ] ++ pakketten.werkbank;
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

      # Kant-en-klare Home Manager-configuratie voor Debian/Ubuntu + Nix (zoals de referentie-werkplek)
      homeConfigurations.deck = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsVoor "x86_64-linux";
        modules = [
          self.homeModules.default
          ({ config, ... }: {
            home.username = "deck";
            home.homeDirectory = "/home/${config.home.username}";
            home.stateVersion = "26.05";
            aiWerkplek.enable = true;
          })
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

        nextlab = self.nixosConfigurations.lab.extendModules {
          modules = [ ./nix/profiles/nextlab.nix ];
        };
        lab = self.nixosConfigurations.live.extendModules {
          modules = [ ./nix/profiles/lab.nix ];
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
        lab-iso = self.nixosConfigurations.lab.config.system.build.isoImage;
        nextlab-iso = self.nixosConfigurations.nextlab.config.system.build.isoImage;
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
          werkbank = pkgs.runCommand "controleer-werkbank" {
            nativeBuildInputs = (pakkettenVoor "x86_64-linux").werkbank;
          } ''
            werkbank-check > "$out" 2>&1
            grep -F 'dfu-util' "$out"
            grep -F 'Open On-Chip Debugger' "$out"
          '';
          projectstarter = pkgs.runCommand "test-nieuw-project" {
            nativeBuildInputs = [ self.packages.x86_64-linux.nieuw-project pkgs.git ];
          } ''
            export HOME="$TMPDIR"
            nieuw-project --help
            test ! -e "$HOME/projecten/--help"
            nieuw-project proef
            if nieuw-project proef || nieuw-project ../buiten; then exit 1; fi
            cd "$HOME/projecten/proef"
            test "$(git branch --show-current)" = main
            test -s AGENTS.md
            nieuw-project --agents | cmp - AGENTS.md
            nieuw-project --wasm leestijd
            test -w "$HOME/projecten/leestijd/src/lib.rs"
            test -s "$HOME/projecten/leestijd/flake.lock"
            test -s "$HOME/projecten/leestijd/web/index.html"
            nieuw-project --reparatie proefbank
            bank="$HOME/projecten/proefbank"
            test -s "$bank/prive/werkbon.md"
            git -C "$bank" check-ignore prive/werkbon.md
            test -s "$bank/index.html"
            test -s "$bank/WERKBANK.md"
            test -s docs/BESLUITEN.md
            nieuw-project --gids | cmp - docs/AI-WERKWIJZE.md
            id=$(nieuw-project --bron 'Bron & test' https://example.org)
            grep -F "$id" LEESLIJST.md
            nieuw-project --boom | grep -F "[$id]"
            if nieuw-project --bron 'fout|veld' https://example.org; then exit 1; fi
            touch "$out"
          '';
          gastrechten =
            let
              gast = self.nixosConfigurations.guest-lxc.config;
              gedeeld = (self.nixosConfigurations.vm.extendModules {
                modules = [ { services.aiWerkplek.guests.teamgenoot.enable = true; } ];
              }).config;
            in
            assert gast.users.users.gast.extraGroups == [ ];
            assert gast.nix.settings.trusted-users == [ "root" ];
            assert gast.nix.settings.allowed-users == [ "root" ];
            assert !gast.services.aiWerkplek.openFirewallForWeb;
            assert lib.hasInfix "--hostname 127.0.0.1" gedeeld.systemd.services.opencode-teamgenoot.serviceConfig.ExecStart;
            assert lib.hasInfix "--interface lo" gast.systemd.services.claude-web.serviceConfig.ExecStart;
            pkgs.writeText "gast-controle" "ok";
          eval-exports = pkgs.writeText "eval-exports" (builtins.concatStringsSep "\n" [
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.nextlab-iso.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.lab-iso.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.iso.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.proxmox-lxc.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.vm-qcow2.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.proxmox-vma.drvPath)
            (builtins.unsafeDiscardStringContext self.packages.x86_64-linux.vm-toplevel.drvPath)
          ]);
        };
    };
}
