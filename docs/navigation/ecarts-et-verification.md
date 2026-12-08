---
title: Navigation - ecarts plan/realite, risques, non verifie
type: note
tags:
- navigation
- verification
permalink: temperedworks/navigation/ecarts-et-verification
---

# Ecarts entre le plan et le code, risques, non verifie

[[projet/PLAN-Navigation]] est le plan initial ; l'implementation a diverge :
| Plan | Realite |
|---|---|
| `Data/NavTransport.lua` ecrit a la main (quais, durees, periodes) | `Data/NavTravel.lua` **genere** depuis Polestar (transports avec temps d'attente et de traversee par sens, portails, auberges, noeuds de vol) |
| `UI/NavView.lua` (vue dans la fenetre principale) | pas de vue dediee : widget HUD + `/tw nav` + trace sur la carte (`UI/NavMap.lua`) |
| sonde `/tw nav probe` (phase 0) | sonde faite en jeu (resultats dans le plan, build 16001) ; commandes de diagnostic `here`, `nodes`, `map`, `status` |
| attente de transport = periode / 2 | attentes `waitA`/`waitB` des donnees |
| TomTom recoit l'etape courante | fleche propre du module (TomTom = source des points seulement) |
| marche : graphe de routes (phase 6) | toujours ligne droite x detour (130 %) |

## Verifie en jeu (sonde du plan, build 16001)
`C_Map.GetWorldPosFromMapPos(uiMap, CreateVector2D(x, y))` fonctionne (continent 1 Kalimdor, 0 Royaumes de l'Est, position en yards) ; `C_TaxiMap.GetTaxiNodesForMap(1414|1415)` repond sans fenetre ; `GetItemCooldown`/`GetSpellCooldown` globaux absents (utiliser `C_Item.`/`C_Spell.`) ; vitesse a pied 7 yd/s, nage 4,72 ; waypoint TomTom `uid = {map, x, y, title=...}`, x/y dans [0, 1].
## Non verifie / ouvert
- `isUndiscovered` hors fenetre non fiable ; etat decouvert confirme seulement fenetre ouverte (`TAXIMAP_OPENED`).
- Structure exacte de `uid` TomTom "a confirmer en jeu" (plan) ; `IsFlyableArea` et vol libre (Outreterre) : non implementes.
- Route sur la minimap, performance du redessin (1.97.0) ; skin de la fleche TomTom (1.39.0 : tout non verifie).
- Contenu Forever des bateaux/portails : dependant des donnees Polestar.
- Precision de la marche : sous-estimee (montagnes, lacs), pas de navmesh.
Voir [[navigation/index]].
