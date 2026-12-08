---
title: Navigation - donnees (NavTravel, FlightRoutes)
type: note
tags:
- navigation
- donnees
permalink: temperedworks/navigation/donnees
---

# Donnees de Navigation

| Fichier | Contenu | Generation |
|---|---|---|
| `Data/NavTravel.lua` (161 l.) | `taxi` (noeuds de vol : id, position, faction, nom), `transports` (`kind` = boat, zeppelin, airship ou tram ; deux extremites, `ab`/`ba` traversee, `waitA`/`waitB` attente, faction), `portals` (portails a pied, `item`/`race` optionnels, `seconds`), `inns` (auberges, pour la pierre de foyer) | `Tools/import_travel.lua <Polestar/Nav/TravelData.lua>` (luajit), source Polestar v0.4.4.2, 1.15.9.70576 |
| `Data/FlightRoutes.lua` (299 l.) | yards voles par saut de chemin de vol, cle `fromNodeID * 10000 + toNodeID` | `Tools/import_flight_routes.py` a partir de la table d'un minuteur de vol Forever |

- Une extremite = `{ nom, continent, x monde, y monde, uiMapID, x carte %, y carte %, zone (AreaTable) }`. `N.DataPlace` recalcule la position de carte via `C_Map.GetMapPosFromWorldPos` (Forever a redessine certaines cartes) ; `N.EndName` donne le nom dans la langue du client (`C_Map.GetAreaInfo`), anglais sinon.
- **Licences** (voir `TemperedWorks/LICENSES-DATA.md`) : Polestar (GPL-3.0) -> tables client Blizzard, CMaNGOS classic-db (GPL-3.0), pfQuest (MIT), Shortest Path Forever de Cillian Berragan (GPL-3.0-or-later, utilise avec permission). **Ne pas editer a la main.**
- Noeuds de vol : noms localises par `C_TaxiMap.GetTaxiNodesForMap(1414|1415)` (repond sans fenetre de vol : 38 + 36 noeuds), positions depuis `NavTravel`. Etat "decouvert" : seulement appris a l'ouverture de la carte de vol (`isUndiscovered` lu hors fenetre valait `false` partout : non fiable).
- Ecart avec le plan initial : pas de `Data/NavTransport.lua` ecrit a la main - voir [[navigation/ecarts-et-verification]].
Voir [[navigation/index]], [[projet/outils-hors-jeu]].
