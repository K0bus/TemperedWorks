---
title: Navigation - planification (graphe)
type: note
tags:
- navigation
- algorithme
permalink: temperedworks/navigation/planification
---

# Planification

## `Nav/Graph.lua` (pur Lua, aucune API WoW, teste hors jeu ; couts en **secondes**)
- Graphe : `Nav.NewGraph()`, `Nav.Link(g, a, b, secs, kind, data[, oneway])`.
- Marche : `Nav.WalkSecs(p, q, opts)` = distance euclidienne x `detour` / `speed` ; **nil si continents differents** (non joignables a pied). `Nav.AddWalking(g, places, opts)`. Un lieu = `{ cont, x, y }` en yards (`C_Map.GetWorldPosFromMapPos`).
- Plus court chemin : `Nav.Dijkstra(g, src)`, `Nav.Path`. Vols : `Nav.AddFlights(g, known, routes, secsFn)` (seulement les sauts dont les **deux extremites sont connues**, cle `from*10000+to`, chaque sens separe). Transports/portails : `Nav.AddLinks(g, items)` (chaque sens a ses secondes ; un portail est a sens unique).
- Ordre des points : `Nav.Order(cost, n, opts)` (force brute pour N <= 8, sinon plus proche voisin + amelioration) ; options `fixed` (ordre impose) et `back` (retour au depart). `Nav.Plan(g, start, points, opts)` -> `{ order, legs, total }` ou `nil, ids inaccessibles`.
- `Nav.Steps(plan)` : marches consecutives **fusionnees**, un vol reste une etape ; un point intermediaire reste une etape (chaque point est un arret).
- Aides d'affichage : `Nav.Bearing`, `Nav.Smooth`, `Nav.ClipSegment`, `Nav.Dots` (utilises par la fleche et [[navigation/carte-et-minimap]]).

## `N:Plan(opts)` (Navigation.lua)
1. Points = `N.Points()`, depart = `N.PlayerPlace()` ; erreur claire si aucun point TomTom, position inconnue (instance), point non plaçable.
2. Noeuds de vol **connus** de ce personnage (`cdb.known`, appris a `TAXIMAP_OPENED` : tout noeud liste par `C_TaxiMap.GetAllTaxiNodes` est utilisable).
3. Transports de votre faction (`faction` 1 Alliance, 2 Horde, 3 les deux ; attente + traversee par sens), portails (faction, race, objet requis `N.Has`), puis **pierre de foyer** : auberge liee (`GetBindLocation`), seulement depuis le depart, cout = 15 s de lancement + temps de recharge restant.
4. Marche : vitesse 7 yd/s, ou vitesse de monture si monte ; **detour** par defaut 130 % (ligne droite x 1,3, **pas de pathfinding**).
5. Vols : `flightSecs` = temps appris/estime par le module Flight ([[navigation/minuteur-de-vol]]), sinon yards / 30,4.
6. Si un point est inaccessible : message, avec "Another continent: no boat, zeppelin or portal links it for your faction." quand les continents different.
Retour : `{ steps, places, names, total }`.

Tests (`tests/test_nav.lua`) : triangle 300/400 = 500 yd x 1,3 / 7 ; vol meilleur qu'une longue marche ; sens unique ; bateau reliant deux continents ; point inaccessible signale ; ordre optimal sur 5 points ; 12 points visites une fois ; vols seulement entre noeuds connus ; portail a sens unique ; fusion des marches.
Voir [[navigation/index]], [[navigation/donnees]].
