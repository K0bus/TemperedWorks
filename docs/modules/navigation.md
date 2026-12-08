---
title: Module - Navigation
type: note
tags:
- module
- navigation
permalink: temperedworks/modules/navigation
---

# Module Navigation (+ Flight)

`Modules/Navigation.lua` (396 l.), graphe `Nav/Graph.lua`, donnees `Data/NavTravel.lua` (issues de Polestar, GPL-3.0) et `Data/FlightRoutes.lua`.
But : ordonner plusieurs points **TomTom** en itineraire (marche/monture, chemins de vol, bateaux/zeppelins, portails/hearthstone) et guider avec sa propre fleche deplacable. TomTom n'est que la source des points (sans lui : waypoint natif). Module optionnel, zero dependance.

- Plan complet et **sonde en jeu (build 16001)** : [[projet/PLAN-Navigation]] (API existantes, `GetWorldPosFromMapPos`, `C_TaxiMap.GetTaxiNodesForMap` sans fenetre de vol, vitesses).
- **Flight timer** (`Modules/Flight.lua`) : le client ne donne pas de duree ; temps = longueur de route / vitesse, longueurs issues des donnees de taxi du jeu.
- Voir [[axes/qol]], [[projet/integrations]], [[blizzard-api/index]].

Documentation detaillee : [[navigation/index]] (planification, donnees, minuteur de vol, fleche et commandes, carte, ecarts au plan).
