# Voorwoord

Dit boek beschrijft **ai-werkplek**: een reproduceerbare AI-ontwikkelomgeving, opgebouwd als
één Nix-flake. Je gebruikt hem om dezelfde werkplek op te zetten bovenop een bestaande
Linux-machine, als complete VM of container in een hypervisor, als geïsoleerde werkplek
voor een teamgenoot, of als draagbare live-ISO op een Ventoy USB-stick.

## Voor wie is dit boek? {.unnumbered}

Dit boek is geschreven voor twee soorten lezers:

- **Jijzelf op een later moment.** Wanneer je over een jaar een nieuwe server of laptop
  inricht, hoef je niet meer uit te zoeken welke packages, services en tuning ooit nodig
  waren.
- **Teamgenoten en toekomstige gebruikers.** Als iemand anders op jouw server of op zijn
  eigen hardware met OpenCode, AI-agents, een leeslijst en een projecttaxonomie wil
  beginnen, staat de hele basis hier bij elkaar.

## Wat vind je waar? {.unnumbered}

Het boek begint met de totstandkoming en het ontwerp. Daarna volgen concrete handleidingen
voor de drie manieren om te starten: via Nix op bestaande Linux, via een hypervisor-export
(Proxmox VE, QEMU, libvirt) en via Ventoy vanaf USB.

Vervolgens gaat een apart hoofdstuk over het veilig inrichten van een **gastwerkplek** voor
een teamgenoot. Daarna volgt een praktisch hoofdstuk over de **AI-werkwijze**: welke tools
je waarvoor inzet en hoe je met een leeslijst en een taxonomie structuur aanbrengt voordat
je code laat schrijven.

Het boek sluit af met beheer, beveiliging en een naslagbijlage met begrippen en commando's.

> **December 2026.** De flake is geëvalueerd en de projectstarter is uitgeprobeerd.
> De eerste ISO en container zijn gebouwd. Een geslaagde build is nog geen
> opstarttest. Behandel de images en de gastmodule als proefversies.
