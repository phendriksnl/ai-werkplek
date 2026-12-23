# Centrale pakketlijsten voor ai-werkplek.
# Wordt gedeeld door devShell, Home Manager, NixOS-module, hypervisor-VM en Ventoy live-ISO.
{ pkgs, opencode2 ? null, includeUnfree ? true, includeEmbedded ? true }:

let
  werkbank = with pkgs; [
    dfu-util
    openocd
    (writeShellApplication {
      name = "werkbank-check";
      runtimeInputs = [ dfu-util openocd ];
      text = builtins.readFile ../voorbeelden/werkbank/werkbank-check.sh;
    })
  ];
  starter = pkgs.writeShellApplication {
    name = "nieuw-project";
    runtimeInputs = [ pkgs.coreutils pkgs.git ];
    runtimeEnv.AI_WERKWIJZE = ../docs/AI-WERKWIJZE.md;
    runtimeEnv.AI_AGENTS = ../AGENTS.md;
    runtimeEnv.AI_WASM = ../voorbeelden/leestijd;
    runtimeEnv.AI_WERKBANK = ../voorbeelden/werkbank;
    text = builtins.readFile ./scripts/nieuw-project.sh;
  };
  basis = with pkgs; [
    starter
    git
    gh
    gitleaks
    jq
    yq-go
    ripgrep
    fd
    fzf
    bat
    eza
    delta
    lazygit
    btop
    zoxide
    zstd
    curl
    rsync
    openssh
    tmux
    direnv
    nix-direnv
    shellcheck
    ast-grep
    websocat
    syncthing
  ];

  webEnMultiplexer = with pkgs; [
    tuios
    ttyd
  ];

  aiAgents = with pkgs; [
    opencode
    codex
    gemini-cli
  ]
  ++ pkgs.lib.optionals (opencode2 != null) [ opencode2 ]
  ++ pkgs.lib.optionals includeUnfree [ claude-code ];

  devEnLsp = with pkgs; [
    gcc
    nodejs_22
    bun
    uv
    python3
    typescript
    typescript-language-server
    pyright
    gopls
    clang-tools
    rustup
    sccache
    cargo-sweep
    cargo-zigbuild
    zig
  ];

  embedded = with pkgs; [
    esptool
  ];

in
{
  inherit basis webEnMultiplexer aiAgents devEnLsp embedded starter werkbank;

  # Lichte set voor snelle devShell of live-ISO op beperkte hardware
  kern = basis ++ webEnMultiplexer ++ aiAgents ++ pkgs.lib.optionals includeEmbedded werkbank;

  # Volledige set zoals op de referentie-werkplek (CT 126)
  volledig = basis ++ webEnMultiplexer ++ aiAgents ++ devEnLsp
    ++ pkgs.lib.optionals includeEmbedded (embedded ++ werkbank);
}
