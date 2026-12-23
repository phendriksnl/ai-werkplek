#!/usr/bin/env bash
# nieuw-project <naam> [doelmap]: maakt een nieuw project aan met een goede basis voor
# AI-gestuurd werken: README, AGENTS.md, LEESLIJST.md, TAXONOMIE.md en docs/BESLUITEN.md.
set -euo pipefail

umask 077
agents="${AI_AGENTS:-/usr/local/share/ai-werkplek/AGENTS.md}"
voorbeeld="${AI_WASM:-/usr/local/share/ai-werkplek/leestijd}"
wasm=0
reparatie=0
case "${1:-}" in
  --reparatie)
    reparatie=1
    voorbeeld="${AI_WERKBANK:-/usr/local/share/ai-werkplek/werkbank}"
    shift ;;
  --agents)
    cat "$agents"
    exit 0 ;;
  --wasm)
    wasm=1
    shift ;;
  --help|-h)
    echo "nieuw-project [--wasm|--reparatie] NAAM [BASISMAP] | --agents | --gids | --bron TITEL URL | --boom"
    exit 0 ;;
  --gids)
    cat "${AI_WERKWIJZE:-/usr/local/share/ai-werkplek/AI-WERKWIJZE.md}"
    exit 0 ;;
  --bron)
    [[ $# == 3 && -f LEESLIJST.md && -f TAXONOMIE.md && $3 == https://* &&
       "$2$3" != *'|'* && "$2$3" != *$'\n'* ]] ||
      { echo "Gebruik in je project: nieuw-project --bron TITEL https://..." >&2; exit 1; }
    added=0
    id="src-$(date +%s%N)"
    tmp=$(mktemp ./leeslijst.XXXXXXXX)
    trap 'rm -f "$tmp"' EXIT
    while IFS= read -r line || [[ -n $line ]]; do
      printf '%s\n' "$line"
      if [[ $line == '|---|---|---|---|---|' ]]; then
        printf '| %s | %s (%s) | web | te-lezen | Nog controleren |\n' "$id" "$2" "$3"
        added=1
      fi
    done < LEESLIJST.md > "$tmp"
    [[ ${added:-0} == 1 ]] || { echo "Leeslijst mist tabelkop" >&2; exit 1; }
    mv "$tmp" LEESLIJST.md
    printf '    - [%s] %s (nog te toetsen)\n' "$id" "$2" >> TAXONOMIE.md
    echo "$id"
    exit 0 ;;
  --boom)
    cat TAXONOMIE.md
    exit 0 ;;
esac
if [[ $# -lt 1 || $# -gt 2 || ! $1 =~ ^[[:alnum:]][[:alnum:]_.-]*$ ]]; then
  echo "Gebruik: nieuw-project [--wasm|--reparatie] <projectnaam> [doelmap]" >&2
  exit 1
fi

NAAM="$1"
BASIS="${2:-$HOME/projecten}"
DIR="$BASIS/$NAAM"

if [ -e "$DIR" ]; then
  echo "Bestaat al: $DIR" >&2
  exit 1
fi

[[ -r $agents ]] || { echo "Instructies ontbreken: $agents" >&2; exit 1; }
if (( wasm )); then
  bestanden=(.gitignore Cargo.toml Cargo.lock flake.nix flake.lock WASM.md src/lib.rs web/index.html test.mjs)
elif (( reparatie )); then
  bestanden=(index.html WERKBANK.md werkbank-check.sh werkbon.md)
fi
if (( wasm || reparatie )); then
  for bestand in "${bestanden[@]}"; do
    [[ -r "$voorbeeld/$bestand" ]] || { echo "Voorbeeld mist $bestand" >&2; exit 1; }
  done
fi
mkdir -p -- "$BASIS"
mkdir -- "$DIR"
mkdir -- "$DIR/docs" "$DIR/src"
cat "${AI_WERKWIJZE:-/usr/local/share/ai-werkplek/AI-WERKWIJZE.md}" > "$DIR/docs/AI-WERKWIJZE.md"

cat >"$DIR/README.md" <<EOF
# $NAAM

Korte omschrijving van het doel van dit project.

## Status
- Fase: verkenning
- Gestart: $(date +%Y-%m-%d)

## Structuur
- \`AGENTS.md\` — spelregels en context voor AI-agents in deze map
- \`LEESLIJST.md\` — boeken, artikelen, specs en bronnen met status
- \`TAXONOMIE.md\` — begrippen, knoop-/relatietypes en ideeënboom
- \`docs/BESLUITEN.md\` — architectuur- en ontwerpbeslissingen
- \`src/\` — broncode of ontwerpen

## Snelstart
Vul hier aan hoe je het project bouwt, test en draait.
EOF

cat "$agents" > "$DIR/AGENTS.md"
if (( reparatie )); then
  install -Dm600 "$voorbeeld/werkbon.md" "$DIR/prive/werkbon.md"
  install -m600 "$voorbeeld/index.html" "$voorbeeld/WERKBANK.md" "$voorbeeld/werkbank-check.sh" "$DIR/"
  printf '/prive/\n*.log\n*.bin\n*.hex\n*.dfu\n*.uf2\n*.elf\n' > "$DIR/.gitignore"
  printf '# %s\n\nBegin met [WERKBANK.md](WERKBANK.md). Bewaar metingen alleen in de map prive/. De werkbon staat in prive/werkbon.md.\n' "$NAAM" > "$DIR/README.md"
fi
if (( wasm )); then
  for bestand in "${bestanden[@]}"; do
    install -Dm600 -- "$voorbeeld/$bestand" "$DIR/$bestand"
  done
  printf '# %s\n\nZie [WASM.md](WASM.md) voor de leestijd-app, tests en lokale preview.\n' "$NAAM" > "$DIR/README.md"
fi

cat >"$DIR/LEESLIJST.md" <<EOF
# Leeslijst — $NAAM

Geïnspireerd op *Leeswerk*: houd per bron bij waarom je hem leest, de status en wat je meeneemt.
Gebruik één regel per bron; zet volledige boeken of auteursrechtelijk beschermde teksten nooit in git.

| ID | Titel / bron | Soort | Status | Kerninzicht / koppeling |
|---|---|---|---|---|
| src-001 | Voorbeeld: officiële documentatie | docs | lezen | Vul aan |

## Statussen
- \`te-lezen\` — gevonden, nog niet gestart
- \`lezen\` — bezig
- \`samengevat\` — kernpunten genoteerd (evt. als claim/zettel)
- \`toegepast\` — gebruikt in ontwerp of code

## Claims & notities
Leg korte verifieerbare uitspraken vast met bron-ID en vindplaats:
- **[clm-001]** (bron: \`src-001\`) Korte uitspraak of citaat, gevolgd door eigen parafrase.
EOF

cat >"$DIR/TAXONOMIE.md" <<EOF
# Taxonomie & ideeënboom — $NAAM

Een lichte kennistaxonomie (geïnspireerd op *Kennisboom* en *Veldlab*) zodat ideeën,
problemen, technieken en bronnen overzichtelijk gekoppeld blijven.

## Knoopsoorten
- **Probleem** (\`prob-*\`) — wat willen we oplossen en voor wie?
- **Concept / Idee** (\`idee-*\`) — mogelijke aanpak of hypothese
- **Techniek / Materiaal** (\`tech-*\`) — tool, protocol, library of hardware
- **Oplossing** (\`opl-*\`) — concreet ontwerp of werkend onderdeel
- **Bron / Claim** (\`src-*\` / \`clm-*\`) — onderbouwing met vindplaats

## Relaties
- \`lost-op\`: Oplossing -> Probleem
- \`gebruikt\`: Oplossing -> Techniek
- \`verfijnt\`: Concept -> Concept
- \`onderbouwt\`: Bron/Claim -> Probleem of Concept
- \`botst-met\`: Concept -> Concept (afweging)

## Boom (startschets)
- [prob-001] Hoofdvraag van $NAAM
  - [idee-001] Eerste oplossingsrichting (status: idee)
    - [tech-001] Mogelijke bouwsteen / tool
    - [src-001] Onderbouwende bron uit LEESLIJST.md
EOF

cat >"$DIR/docs/BESLUITEN.md" <<EOF
# Besluitenlog — $NAAM

Korte architectuur- en ontwerpbeslissingen (ADR-stijl).

## $(date +%Y-%m-%d) — Project gestart
- **Status:** aangenomen
- **Besluit:** Project opgezet met \`nieuw-project\` (README, AGENTS.md, LEESLIJST.md, TAXONOMIE.md).
- **Reden:** Vaste structuur zodat mens en AI direct dezelfde context en bronnen delen.
EOF

git -C "$DIR" init -b main

echo "Nieuw project aangemaakt in: $DIR"
echo "Volgende stap: cd $DIR && opencode2 (of open in de OpenCode web-UI)"
