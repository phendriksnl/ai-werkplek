# Leestijd: van Rust naar de browser

`src/lib.rs` berekent het aantal minuten. `web/index.html` leest twee getallen,
roept de Wasm-export aan en toont de uitkomst. Er is geen database of API nodig.
De naam `leestijd` in Cargo bepaalt de bestandsnaam, ook als je de map anders noemt.

## Met Nix op Linux

Voer dit uit in de voorbeeldmap of in het nieuwe project. Git moet de bestanden kennen.

```bash
git add flake.nix flake.lock Cargo.toml Cargo.lock src web test.mjs
nix flake check
nix build
nix develop -c python3 -m http.server 8080 --bind 127.0.0.1 --directory result
```

## Met Cargo, Node.js en Python zonder Nix

Gebruik Rust 1.85 of hoger. Controleer `rustup target list --installed`.
Installeer op een eigen machine zo nodig `rustup target add wasm32-unknown-unknown`.

```bash
cargo test --locked
cargo build --locked --release --target wasm32-unknown-unknown
mkdir -p dist
cp web/index.html target/wasm32-unknown-unknown/release/leestijd.wasm dist/
node test.mjs dist/leestijd.wasm
python3 -m http.server 8080 --bind 127.0.0.1 --directory dist
```

Open <http://127.0.0.1:8080>. Verwacht zes minuten. Verander 1200 in 201
en controleer of er twee minuten verschijnen. Controleer ook een leeg veld.
Stop met Ctrl+C. Voor een volgende versie: voeg een pauze toe na elke tien
minuten. Leg eerst vast of je na de laatste minuut nog een pauze meetelt.
