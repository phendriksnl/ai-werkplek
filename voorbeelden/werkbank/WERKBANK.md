# Werkbank · samen uitlezen, bouwen en testen

**Begin zo in OpenCode:**

> Lees AGENTS.md en WERKBANK.md. Begeleid me één proef tegelijk. Ik heb een
> apparaat met de volgende klacht: … Het hangt aan … Vraag eerst welke
> informatie ontbreekt. Geef bij elke stap aan wat ik moet zien en wanneer
> ik moet stoppen. Wacht op mijn meting voordat je verdergaat.

## 1. Waar zit de kabel?

De AI op de server kan code bouwen, voorbeelden analyseren en tests schrijven.
De browser op de computer met de kabel leest de poort. Open daar
[de werkbank](https://ai-werkplek.barfu.nl/werkbank/) in Chrome of Edge
op een desktop. De pagina heeft geen account nodig. Ze verstuurt geen meetdata.
Voor eigen aanpassingen op je laptop: kopieer `index.html` naar een lege map
en `WERKBANK.md` naar die map. Draai daar `python3 -m http.server 8080 --bind 127.0.0.1`. Open
<http://127.0.0.1:8080>. Serveer nooit de map met privégegevens.

Gebruik alleen apparatuur waarvoor je toestemming hebt. De lezer ondersteunt
USB-seriële tekstuitvoer met 8 databits, geen pariteit en 1 stopbit (8N1).
Een USB-stekker zegt niets over het protocol. Een schijf, HID-apparaat,
Bluetooth-apparaat of fabrikantinterface vraagt een andere aanpak.
Gebruik dan eerst de officiële uitleessoftware en een geanonimiseerde export.

## 2. Kies de juiste interface

| Wat zegt de handleiding? | Gereedschap | Eerste controle |
|---|---|---|
| Virtuele COM-poort, UART via USB | Web Serial | Gedocumenteerde baudrate en 8N1 |
| USB Device Firmware Upgrade (DFU) | `dfu-util` | Herkent de computer een DFU-interface? |
| SWD of JTAG met bijvoorbeeld ST-Link of CMSIS-DAP | OpenOCD | Zoek de exacte chip, printrevisie en ondersteunde probe op |
| Eigen bootloader, HID of onbekend | Fabrikantdocumentatie | Stel eerst protocol en model vast |

De browserlezer spreekt geen DFU of SWD. Start op de **Linux-computer bij het
apparaat** een kleine Nix-shell, ook zonder de volledige AI-omgeving:

```bash
nix develop github:phendriksnl/ai-werkplek#werkbank
werkbank-check
```

Dit toont versies zonder een apparaat te openen. Met lokaal geïnstalleerde
tools kun je in een reparatieproject ook `bash werkbank-check.sh` gebruiken.
Een server zonder lokale USB-aansluiting ziet alleen zijn eigen apparaten.

### Proef A: verschijnt de bootloader?

Vraag de eigenaar om toestemming. Koppel andere DFU-apparaten los als dat
veilig kan. Gebruik `werkbank-check --dfu` (alleen `dfu-util -l`).
De lijst kan serienummers bevatten. Noteer lokaal `Runtime` of `DFU`,
de USB-productcode en de interface. `Runtime` betekent dat de gewone
toepassing een DFU-interface aanbiedt. `DFU` duidt op de updatemodus.
Meerdere `alt`-regels kunnen bij één apparaat horen. De lijst is geen
bewijs dat een bepaalde firmware geschikt is.

Geen resultaat? Controleer de datakabel, de lokale USB-rechten en de
fabrikantdocumentatie. Vraag de beheerder zo nodig om gerichte apparaatregels.
Schakel nooit automatisch over naar de bootloader. Stop bij onduidelijkheid.

### Proef B: een print met debugconnector

Leg eerst chipopschrift, revisie, probe, connectororiëntatie, referentiespanning
en voedingsbron vast. Controleer die aan de hand van schema en datasheet.
Gebruik geen onbekende pinnen en voorkom dubbele voeding. `openocd --version`
test alleen de installatie. Laat de AI vóór een verbinding toelichten welke
configuratiebestanden nodig zijn en of hun initialisatie reset of halt uitvoert.
Voer die stap alleen uit na akkoord. Stop bij leesbeveiliging: ontgrendelen
kan alle gebruikersdata wissen. Laat debugdiensten lokaal.

Bronnen: [dfu-util](https://dfu-util.sourceforge.net/) en
[OpenOCD-handleiding](https://openocd.org/doc/html/).

## 3. Eerst oefenen met seriële tekst

Klik op **Voorbeeld laden**. De fictieve sensor geeft bijvoorbeeld
`t=10;temp_C=22.3;status=OK`. Vraag de AI:

> Maak een kleine parser voor deze voorbeeldregel. Gebruik Python met alleen
> de standaardbibliotheek of een losse Rust-functie. Geef per regel tijd,
> temperatuur en status. Schrijf eerst tests voor een ontbrekende temperatuur,
> een afgebroken regel en twee berichten in één blok. Houd een ontbrekende
> meting apart van de waarde nul. Laat de testuitvoer zien.

De demo heeft één ontbrekende meting. Dat bewijst geen defect. Vraag bij een
echt apparaat welke waarden de handleiding specificeert. Laat de AI de parser
pas na controle van het formaat aanpassen. Gebruik voor grafieken eventueel
dezelfde Rust-kern in WebAssembly.

## 4. Eén echte seriële meting

- Controleer handleiding, model, revisie, aansluiting en snelheid. Gebruik
  alleen een bekende, veilige serviceaansluiting. Stop bij onbekende bedrading,
  netspanning op open delen, een beschadigde accu of veiligheidskritische systemen.
- Sluit andere programma's die de poort gebruiken. Selecteer de gedocumenteerde
  snelheid. Kies **Poort kiezen** en selecteer zelf het juiste apparaat.
  De lezer schrijft geen commando's. Alleen openen of sluiten kan via
  DTR/RTS toch een reset veroorzaken. Bij risico op gegevensverlies: stop.
- Kijk maximaal 30 seconden. Stop eerder met **Stop**. Bij lege uitvoer:
  controleer of het apparaat spontaan berichten stuurt. Bij vreemde tekens:
  controleer snelheid en tekstformaat. Ga geen willekeurige commando's proberen.
- Selecteer zelf enkele regels, vervang persoonsgegevens, serienummers en
  sleutels door fictieve waarden en deel uitsluitend die selectie. Noteer
  omstandigheden en softwareversie in `prive/werkbon.md`. Sluit de sessie en
  wis het scherm. Git negeert de privémap; dat voorkomt geen lokale inzage.

## 5. Van vermoeden naar reparatie

Leg vooraf vast welke meting een vermoeden zou weerleggen. Bijvoorbeeld:
valt de meting ook weg met een bekende goede datakabel? Herhaal dezelfde
proef met alleen de kabel gewijzigd. Noteer de uitkomst, ook als niets verandert.

Programmeercode voor de uitleestool kun je nu samen wijzigen en testen.
Programmeren van de elektronica zelf is een aparte beslissing. Deze lezer
kan geen firmware schrijven. Controleer vóór zo'n stap de officiële tool,
exacte hardwareversie, passende firmware, stabiele voeding, herstelbare back-up
en toestemming voor die specifieke wijziging. Zonder herstelroute: stop.
Herhaal na de reparatie de oorspronkelijke proef en noteer resterende risico's.
