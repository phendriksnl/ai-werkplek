# AI-werkwijze, leeslijst en taxonomie

Een snelle AI-werkplek is pas echt waardevol als je er een heldere werkwijze naast legt.
Dit hoofdstuk vat samen hoe de verschillende tools samenkomen en vormt een praktisch
startpunt voor iedere nieuwe gebruiker.

## Welke tool gebruik je waarvoor?

| Tool | Sterk in |
|---|---|
| **OpenCode (`opencode2`)** | Dagelijkse cockpit in browser en terminal; meerdere AI-providers naast elkaar |
| **Claude Code** | Architectuur, grotere refactors, lezen over meerdere repo's en documenteren |
| **Codex** | Gerichte codewijzigingen, kleine features en snelle controles |
| **Gemini CLI** | Tweede mening, samenvatten of alternatieve invalshoek |
| **tuios + ttyd** | Blijvende terminalsessies die je overal hervat |
| **Leeslijst (*Leeswerk*)** | Bronnen, boeken, artikelen en verifieerbare claims bijhouden |
| **Taxonomie / ideeënboom** | Problemen, technieken en oplossingen koppelen vóórdat je code schrijft |

> **Praktijktip:** gebruik niet blind één model voor elke taak. Laat één agent bouwen en
> vraag een ander model kritisch mee te kijken bij ontwerp- of beveiligingskeuzes.

## Een nieuw project starten met `nieuw-project`

Op elke ai-werkplek staat het commando `nieuw-project` klaar:

```bash
nieuw-project mijn-idee
```

Dat maakt direct een overzichtelijke map met `git init` en vier vaste ankers:

1. **`AGENTS.md`** — spelregels voor AI-agents in dat project (taal, kleine stappen,
   geen geheimen in git, eerst testen dan pas afronden).
2. **`LEESLIJST.md`** — een lichte leeslijst met bron-ID, type, status (`te-lezen`,
   `lezen`, `samengevat`, `toegepast`) en korte, verifieerbare claims.
3. **`TAXONOMIE.md`** — een eenvoudige graaf met knoopsoorten (*Probleem*, *Concept*,
   *Techniek*, *Oplossing*, *Bron*) en relaties (*lost-op*, *gebruikt*, *verfijnt*,
   *onderbouwt*, *botst-met*).
4. **`docs/BESLUITEN.md`** — korte ontwerpbeslissingen zodat de redenering achter een
   keuze later altijd terug te vinden is.

## De vaste werkcyclus

In plaats van meteen "bouw dit maar" te typen, werkt deze lus van vier stappen merkbaar
beter:

```
  1. Verkennen  →  2. Vastleggen  →  3. Bouwen  →  4. Verifiëren
  (leeslijst +     (besluiten +     (kleine        (tests, linters,
   taxonomie)       eerste stap)     commits)       gitleaks)
```

1. **Verkennen:** verzamel bronnen in `LEESLIJST.md` en schets de hoofdvraag in
   `TAXONOMIE.md`. Vraag de AI eerst om ontbrekende vragen en afwegingen.
2. **Vastleggen:** kies één kleine eerste stap en noteer die in `docs/BESLUITEN.md`.
3. **Bouwen:** houd één onderwerp per sessie aan en commit regelmatig.
4. **Verifiëren:** laat tests, linters (`shellcheck`, `nix flake check`) en `gitleaks`
   echt draaien. Vertrouw pas op een wijziging als je de uitvoer hebt gezien.

## Van chats naar blijvende kennis

AI-gesprekken zijn vluchtig. Wat waardevol is, hoort terug in een blijvende laag:

- **In de repository:** beslissingen, bronnen, architectuur en korte handleidingen.
- **In een eigen kennis- en leestool (zoals *Leeswerk* met SilverBullet):** losse
  ideeën, notities en Zettels die met `[[wikilinks]]` aan elkaar geknoopt zijn.
- **In een eigen boek:** voor grotere projecten genereer je vanuit Markdown een verzorgde
  PDF met Pandoc en XeLaTeX — precies zoals dit boek is gemaakt (`boek/bouw.sh`).

## Goede prompt-gewoonte

Een korte, duidelijke opdracht geeft bijna altijd een beter resultaat dan een lange
opsomming. Geef drie dingen mee:

1. **Doel:** wat moet er veranderen of uitgezocht worden?
2. **Grenzen:** wat mag *niet* veranderen (en wat moet buiten git blijven)?
3. **Controle:** hoe bewijzen we dat het gelukt is (commando, test of uitvoer)?

## Oefening: van leesvraag naar eerste test

Maak een proefproject en voeg een echte bron toe:

```bash
nieuw-project leesproef
cd ~/projecten/leesproef
nieuw-project --bron "Python csv" https://docs.python.org/3/library/csv.html
nieuw-project --boom
```

In de tabel staat een nieuw nummer met de status `te-lezen`. Zoek hetzelfde
nummer in de boom. De starter zet het onderaan. Verplaats het naar de vraag
waar het bij hoort. Een bron opnemen betekent nog niet dat ze je idee bevestigt.

Stel dat je wilt weten hoeveel bronnen je nog moet lezen. Geef je agent deze
opdracht in de projectmap:

> Lees de tabel en het besluitenlog. Geef drie voorbeelden waarbij regels
> tellen een fout resultaat geeft. Verander nog geen bestanden. Stel daarna
> één test voor die ik met de hand kan controleren.

De voorbeeldregel heeft status `lezen`, de nieuwe regel `te-lezen`. Je verwacht
dus één open bron. Vraag een teller die alleen de statuskolom beoordeelt.
Zet de woorden `te-lezen` ook in het notitieveld van de voorbeeldregel.
Blijft de uitkomst één? Zet nu de nieuwe bron op `toegepast`. Je verwacht nul.

Leg het verschil vast: “We tellen open bronregels. Dezelfde titel kan bij twee
edities horen. Vrije tekst heeft geen invloed.” Noteer de test en de uitkomst
erbij. Zo kan een volgende gebruiker het besluit toetsen zonder je chat te lezen.

## De volgende dag

Open de projectmap opnieuw. Laat de agent in drie regels opschrijven wat het
doel was, welke test slaagde en welke vraag nog open is. Vergelijk dat met
`docs/BESLUITEN.md`. Als het antwoord alleen uit je geheugen te halen is,
ontbreekt er iets in het project. Vul dat aan voordat je verder bouwt.

## Een Rust-programma voor de browser

```bash
nieuw-project --wasm leestijd
cd ~/projecten/leestijd
cat WASM.md
```

Volg in `WASM.md` de route met Nix of Cargo. De functie in `src/lib.rs`
berekent de leestijd. WebAssembly laat diezelfde berekening in de browser
draaien. `web/index.html` verzorgt de invoer. Probeer 201 woorden met een
tempo van 200 per minuut. Je verwacht twee minuten. Verander daarna het
tempo in nul. Het scherm hoort een ongeldige invoer te melden.

## Een reparatie begeleiden

```bash
nieuw-project --reparatie proefbank
cd ~/projecten/proefbank
cat WERKBANK.md
werkbank-check
```

De laatste opdracht toont de versies van `dfu-util` en OpenOCD. De ingebouwde
gereedschappen staan in beide standaardprofielen. Wie alleen de gereedschappen
nodig heeft, gebruikt op een Linux-laptop met Nix:

```bash
nix develop github:phendriksnl/ai-werkplek#werkbank
```

De computer met de kabel doet de meting. Een AI-sessie op de server kan
helpen de uitvoer te verklaren. Open op de laptop de
[seriële lezer](https://ai-werkplek.barfu.nl/werkbank/) en kies eerst
*Voorbeeld laden*. Eén temperatuur ontbreekt. Vraag de AI een test te maken
die een ontbrekende meting onderscheidt van nul graden.

Voor een echte proef bepaal je eerst welk protocol de fabrikant beschrijft.
Web Serial leest seriële tekst. `werkbank-check --dfu` vraagt de lijst van
USB-DFU-interfaces op. OpenOCD werkt met een passende debugadapter en
chipconfiguratie. Zelfs verbinden kan een apparaat resetten. Controleer
vooraf de toestemming en de gevolgen. De versietest opent geen apparaat.

Bewaar je aantekeningen in `prive/werkbon.md`. Die map wordt door Git
genegeerd. Deel alleen geanonimiseerde metingen en vraag apart toestemming
voor elke wijziging aan het apparaat. Herhaal de oorspronkelijke proef.
Documenteer zowel de uitkomst als de onzekerheden.
