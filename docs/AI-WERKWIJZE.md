# Hoe ik AI gebruik — basis voor gebruikers van ai-werkplek

Dit document is een praktisch startpunt voor iedereen die op een **ai-werkplek** (eigen machine,
hypervisor-VM, gast-LXC of Ventoy live-stick) software wil bouwen, onderzoeken en documenteren met AI.
Patrick combineert een vaste server, OpenCode, Git, een leeslijst en een ideeënboom.
De taakverdeling hieronder is een suggestie. Kies één beschikbare agent om te beginnen.
Op een gedeelde server bepaalt de beheerder welke programma's beschikbaar zijn.

## Proefproject: wat staat er nog op mijn leeslijst?

```bash
nieuw-project leesproef
cd ~/projecten/leesproef
nieuw-project --bron "Python csv" https://docs.python.org/3/library/csv.html
nieuw-project --boom
opencode2
```

Vraag in je eigen project:

> Lees AGENTS.md en de leeslijst. Ontwerp een klein programma dat de regels
> met status te-lezen telt. Werk offline. Bespreek eerst wat er gebeurt met de
> tabelkop, lege regels en dubbele titels. Gebruik alleen de standaardbibliotheek.

Controleer de bron zelf. Noteer bij het bronnummer een vindplaats en wat je
geleerd hebt. Verplaats de bron in de boom naar het idee dat je ermee toetst.
Laat daarna één test per geval schrijven. Met één toegevoegde bron verwacht
je één open item. Verander de status in `toegepast` en controleer dat de teller
nul geeft. Leg in het besluit vast waarom je regels telt in plaats van titels.
Bekijk `git status` en de wijzigingen voordat je commit. Zet geen privékoppelingen
in een openbare leeslijst. `nieuw-project --gids` toont deze instructie opnieuw.

## 1. De vaste gereedschapskist

| Tool | Waar gebruik ik het voor? |
|---|---|
| **OpenCode (`opencode2`)** | Dagelijkse cockpit: gedeelde web-UI (`:4096`) en terminal-CLI met meerdere AI-providers naast elkaar |
| **Claude Code** | Grotere refactors, architectuur, doorlezen van meerdere repo's en netjes documenteren |
| **Codex** | Gerichte codewijzigingen, kleine features en snelle controles |
| **Gemini CLI** | Snelle tweede mening, samenvatten of alternatieve invalshoek |
| **tuios + ttyd** | Blijvende terminalsessies die je zowel via SSH als in de browser (`:7681`) oppakt |
| **Leeslijst (*Leeswerk*)** | Bronnen, boeken, papers en claims gestructureerd bijhouden buiten de code om |
| **Taxonomie / ideeënboom** | Problemen, technieken, oplossingen en bronnen aan elkaar koppelen voordat je gaat bouwen |
| **Nix + `sccache`** | Reproduceerbare builds en gedeelde compilecache, zodat projecten snel en voorspelbaar blijven |

> Tip: gebruik **nooit** blind één model voor alles. Laat de ene agent bouwen en een andere kritisch
> meelezen bij lastige architectuur- of veiligheidsvragen.

## 2. Eerst structuur, dan pas code

Een nieuw project op de werkplek start je met één commando:

```bash
nieuw-project mijn-project
```

Dat zet direct vier ankers neer:
1. **`AGENTS.md`** — vaste spelregels (taal, scope, geen geheimen in git, altijd testen).
2. **`LEESLIJST.md`** — boeken, artikelen, specs en verifieerbare claims (geïnspireerd op *Leeswerk*).
3. **`TAXONOMIE.md`** — een lichte graaf/ideeënboom met knoopsoorten (*Probleem*, *Concept*, *Techniek*,
   *Oplossing*, *Bron*) en relaties (*lost-op*, *gebruikt*, *onderbouwt*, *botst-met*).
4. **`docs/BESLUITEN.md`** — korte besluiten zodat je over drie maanden nog weet *waarom* iets zo is gebouwd.

### De vaste lus: verkennen → vastleggen → bouwen → verifiëren
1. **Verkennen:** verzamel bronnen in `LEESLIJST.md` en schets de hoofdvraag en opties in `TAXONOMIE.md`.
   Vraag de AI eerst om *kritische vragen* en *afwegingen*, nog niet om code.
2. **Vastleggen:** kies één kleine eerste stap en noteer die in `docs/BESLUITEN.md`.
3. **Bouwen:** werk in kleine, overzichtelijke commits. Eén onderwerp per sessie houdt de context scherp.
4. **Verifiëren:** laat tests, linters (`shellcheck`, `cargo test`, `nix flake check`), en `gitleaks` echt
   draaien. Vertrouw pas op een wijziging als je de uitvoer hebt gezien.

## 3. Van losse sessies naar blijvende kennis

Chatgesprekken zijn vluchtig; wat telt moet terug in de repo of je kennislaag:
- **In het project zelf:** besluiten in `docs/BESLUITEN.md`, bronnen in `LEESLIJST.md`, structuur in `TAXONOMIE.md`.
- **In een eigen lees-/notitietool (*Leeswerk* + SilverBullet):** losse ideeën uitwerken naar Zettels en
  projectpagina's met `[[wikilinks]]`. Zo bouw je over tijd een eigen naslagwerk op dat je ook met andere
  projecten kunt delen.
- **Als boek of handleiding:** voor grotere onderwerpen genereer je rechtstreeks vanuit Markdown een strakke
  PDF met Pandoc + XeLaTeX (zie de map `boek/` in deze repo als voorbeeld).

## 4. Veilig en netjes werken (zeker op een gedeelde server)

- **Geen geheimen in git:** API-sleutels, tokens en wachtwoorden staan in aparte env-bestanden buiten de repo.
  Draai `gitleaks detect` voordat je iets publiek zet.
- **Eigen AI-accounts:** op een gedeelde server of gastwerkplek logt iedere gebruiker in OpenCode in met
  zijn eigen provideraccount.
- **Eerlijk over status:** schrijf in README en docs altijd expliciet wat *werkt*, wat *experimenteel* is
  en wat nog *idee* is.
- **Kleine prompt-gewoonte die veel tijd bespaart:** geef bij elke opdracht mee:
  1. het doel,
  2. de grenzen (wat mag *niet* veranderen),
  3. hoe je controleert dat het gelukt is.

## 5. Aanbevolen startvolgorde voor nieuwe gebruikers

1. Open OpenCode (`:4096`) of start via SSH `tuios` (`t`).
2. Koppel je eigen AI-provider(s) (`opencode2 auth login ...`).
3. Run `nieuw-project proefproject` en vul in 5 minuten `README.md`, `TAXONOMIE.md` en `LEESLIJST.md`.
4. Vraag je AI-agent om op basis van `TAXONOMIE.md` een eerste klein prototype te ontwerpen en te testen.
5. Noteer het resultaat in `docs/BESLUITEN.md` en commit je voortgang.
