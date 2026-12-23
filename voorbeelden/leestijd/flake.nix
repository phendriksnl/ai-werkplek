{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.rust-overlay.url = "github:oxalica/rust-overlay";
  inputs.rust-overlay.inputs.nixpkgs.follows = "nixpkgs";

  outputs = { nixpkgs, rust-overlay, ... }:
    let
      each = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      tools = system:
        let
          pkgs = import nixpkgs { inherit system; overlays = [ rust-overlay.overlays.default ]; };
          rust = pkgs.rust-bin.stable.latest.minimal.override {
            targets = [ "wasm32-unknown-unknown" ];
          };
          site = pkgs.stdenv.mkDerivation {
            pname = "leestijd";
            version = "0.1.0";
            src = nixpkgs.lib.fileset.toSource {
              root = ./.;
              fileset = nixpkgs.lib.fileset.unions [ ./Cargo.toml ./Cargo.lock ./src ./web ];
            };
            nativeBuildInputs = [ rust ];
            buildPhase = ''
              export CARGO_HOME="$TMPDIR/cargo"
              cargo test --frozen
              cargo build --frozen --release --target wasm32-unknown-unknown
            '';
            installPhase = ''
              mkdir -p "$out"
              cp web/index.html target/wasm32-unknown-unknown/release/leestijd.wasm "$out/"
            '';
          };
        in { inherit pkgs rust site; };
    in {
      packages = each (system: { default = (tools system).site; });
      devShells = each (system:
        let t = tools system; in {
          default = t.pkgs.mkShell { packages = [ t.rust t.pkgs.nodejs t.pkgs.python3 ]; };
        });
      checks = each (system:
        let t = tools system; in {
          wasm = t.pkgs.runCommand "controleer-leestijd" { } ''
            ${t.pkgs.nodejs}/bin/node ${./test.mjs} ${t.site}/leestijd.wasm
            touch "$out"
          '';
        });
    };
}
