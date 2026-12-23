# Totstandkoming

Goede werkomgevingen worden zelden op een leeg vel ontworpen. Ze groeien in de praktijk,
telkens wanneer je tegen een klein ongemak aanloopt en het meteen oplost. Precies zo is
**ai-werkplek** ontstaan.

## Hoe het begon

De basis was een vaste Linux-ontwikkelcontainer met Nix erbovenop. Daarmee kon je vanaf
een desktop, laptop of telefoon dezelfde projecten blijven openen, zonder telkens lokaal
alles opnieuw te installeren.

Stap voor stap kwamen daar vaste bouwstenen bij:

1. **Blijvende terminalsessies.** Met een terminal-multiplexer (`tuios`) blijft werk
   gewoon doorlopen als een SSH-verbinding wegvalt. Via `ttyd` werd diezelfde sessie ook
   in de browser bruikbaar.
2. **Eén gedeelde OpenCode-server.** Door OpenCode als achtergrondserver te draaien, delen
   de terminal en de webinterface dezelfde sessies, projecten en provider-koppelingen.
3. **Snel bouwen en automatisch opruimen.** Met een gedeelde Rust-compilecache (`sccache`),
   parallelle Nix-downloads en een wekelijkse opschoontimer bleef de machine vlot en de
   schijf schoon.
4. **Aanmelden van projecten.** Een klein script meldt elke submap in de projectenmap
   automatisch aan bij OpenCode, zodat nieuwe repo's vanzelf in de webinterface verschijnen.
5. **Kennis en structuur naast de code.** Naast code ontstond behoefte aan een vaste plek
   voor bronnen (*Leeswerk* / leeslijst) en verbanden tussen problemen, technieken en
   oplossingen (*Kennisboom* en taxonomieën).

## Waarom naar een eigen Nix-flake?

Na verloop van tijd zat die werkplek verspreid over losse scripts, systemd-bestanden,
profiel-installaties en documentatie. Dat werkt zolang die ene machine blijft draaien.
Zodra je een tweede machine wilt inrichten, een teamgenoot een afgeschermde werkplek wilt
geven of alles snel wilt kunnen testen in een VM, merk je de nadelen:

- Je moet handmatig bijhouden welke pakketten in de juiste volgorde nodig zijn.
- Kleine verschillen tussen machines zorgen voor lastige fouten.
- Een gastgebruiker isoleren kost extra zorg als alles door elkaar staat.

Door de hele opzet onder te brengen in één publieke **Nix-flake** ontstaat één bron van
waarheid. Wat eerder losse aantekeningen waren, wordt reproduceerbare configuratie.

## Wat er bewust buiten blijft

Vanaf de eerste dag is één grens strak aangehouden: **omgeving en geheimen blijven
gescheiden.** In de repo van ai-werkplek staan dus nooit:

- API-sleutels of OAuth-tokens van AI-providers;
- SSH-privésleutels of gebruikerswachtwoorden;
- interne IP-adressen, hostnamen of reverse-proxy-geheimen.

Die koppel je pas bij het uitrollen op je eigen machine of server.

## Van een los scherm naar een gedeeld lab

In november 2026 verhuisde het werk van een draagbare computer naar een vaste
Linux-container. Een telefoon hoefde alleen het scherm en toetsenbord te leveren.
Daar kwam een belangrijk verschil aan het licht: de verbinding verbreken laat een
programma lopen, het laatste paneel sluiten kan het stoppen. Eind november werd
`tuios` de vaste manier om hetzelfde werk vanaf verschillende apparaten te openen.

Bij de herbouw in december kwamen de projecten terug uit een reservekopie.
De ontwikkeltools konden weer worden geïnstalleerd, maar daarmee waren de
gesprekken, bouwinstellingen en toegangsregels nog niet terug. Daarom zijn er nu
drie afzonderlijke taken: software opnieuw bouwen, eigen gegevens terugzetten en
toegang per persoon regelen. Test ze ook afzonderlijk.

De eerste proef met een teamgenoot begon bij één project en een eigen Git-tak.
Met een apart account kon hij zijn eigen model kiezen. Een nieuw probleem volgde:
hoe begin je zelfstandig aan het tweede project? `nieuw-project` legt daarom ook
een leeslijst, een eerste vraag en een plek voor besluiten klaar.

## Wat de eerste builds leerden

De installatie-cd en de werkplek hadden verschillende regels voor SSH als root.
De live-configuratie verbiedt dat nu expliciet. De gastcontainer kreeg eerst twee
hostnamen. Nu bepaalt Proxmox de naam. Zulke conflicten vind je al bij evaluatie.
De ontbrekende virtualisatie op de bouwmachine bleek pas bij de bouw van de
virtuele schijf. Een echte start vanaf USB vraagt weer een andere controle.

Ook een werkende webpagina kan een verkeerde uitkomst zijn. Voor een privéwerkplek
hoort een bezoeker zonder sessie eerst de aanmelding te zien. Controleer daarnaast
dat een aangemelde teamgenoot alleen zijn eigen projecten ziet.
