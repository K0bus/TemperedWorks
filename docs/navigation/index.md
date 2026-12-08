---
title: Navigation - vue d'ensemble
type: note
tags:
- navigation
- index
permalink: temperedworks/navigation/index
---

# Navigation : vue d'ensemble

Module `Navigation` (`Modules/Navigation.lua`, 396 l., categorie `world`, desactive par defaut) : ordonne vos points **TomTom** en un itineraire (marche, chemins de vol, bateaux, zeppelins, portails, pierre de foyer) et vous guide avec sa propre fleche. TomTom n'est que la source des points ; sans lui, `C_Map.GetUserWaypoint` (un seul point). Aucune dependance. Commande `/tw nav`. Voir aussi [[modules/navigation]] (resume) et [[projet/PLAN-Navigation]] (plan initial + sonde).

## Sous-ensembles
| Sujet | Fichiers | Note |
|---|---|---|
| Planification (graphe, Dijkstra, ordre des points) | `Nav/Graph.lua` (258 l.), `Navigation.lua` `N:Plan` | [[navigation/planification]] |
| Donnees (transports, portails, auberges, noeuds de vol) | `Data/NavTravel.lua` (161 l.), `Data/FlightRoutes.lua` (299 l.), `Tools/import_*` | [[navigation/donnees]] |
| Minuteur de vol (sous-module Flight) | `Modules/Flight.lua` (239 l.) | [[navigation/minuteur-de-vol]] |
| Fleche, etapes, commandes, reglages | `Navigation.lua` (widget HUD), commandes `/tw nav` | [[navigation/fleche-et-commandes]] |
| Trajet sur la carte et la minimap | `UI/NavMap.lua` (244 l.) | [[navigation/carte-et-minimap]] |
| Skin de la fleche TomTom (module separe) | `Modules/TomTomSkin.lua` (230 l.) | [[navigation/fleche-et-commandes]] |
| Ecarts plan / realite, risques, non verifie | - | [[navigation/ecarts-et-verification]] |

## Flux
Points TomTom (`N.Points`) + position du joueur (`N.PlayerPlace`) -> graphe (marche + vols connus + transports + portails + foyer) -> `Nav.Plan` -> etapes `{kind = walk|fly|hearth|portal|<type du transport>, to, secs}` (`Nav.Steps`) -> etape courante guidee par la fleche (`N:Tick`) et dessinee par `NavMap`. Un seul etape active a la fois ; avance a l'arrivee (distance `arrival`, defaut 25 yd).

## Faits API (in-game)
`C_Map.GetWorldPosFromMapPos`, `C_Map.GetMapPosFromWorldPos`, `C_TaxiMap.GetTaxiNodesForMap`/`GetAllTaxiNodes`, `GetBindLocation`, `C_Item.GetItemCooldown`, `C_Map.GetAreaInfo` : voir [[blizzard-api/index]] et la sonde de [[projet/PLAN-Navigation]].
Tests : `tests/test_nav.lua` (graphe pur, enUS et frFR via `run.sh`).
