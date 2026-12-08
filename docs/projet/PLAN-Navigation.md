---
title: Module Navigation - plan et sonde en jeu
type: note
tags:
- projet
- navigation
- api-in-game
permalink: temperedworks/projet/plan-navigation
---

> Resultats de sonde en jeu (build 16001) utiles aussi pour [[blizzard-api/index]]. Voir la note du module : [[modules/navigation]] et, pour ce qui a vraiment ete construit, [[navigation/ecarts-et-verification]].

# Module Navigation — plan

But : à partir de plusieurs points TomTom, produire un itinéraire (ordre des points + trajets) qui combine marche/monture,
chemins de vol, bateaux/zeppelins, portails/téléports, et le guide jusqu'au bout. Module optionnel `Navigation`
(`CW.Modules.Register`), zéro dépendance, TomTom facultatif (sans lui : waypoint natif).

## 0. Résultats de la sonde (en jeu, build 16001)

- Toutes les API prévues existent, sauf `GetItemCooldown`/`GetSpellCooldown` (utiliser `C_Item.` / `C_Spell.GetXCooldown`).
- `C_Map.GetWorldPosFromMapPos(uiMap, CreateVector2D(x, y))` marche : renvoie `continentID` (1 Kalimdor, 0 Royaumes de l'Est) + position en yards. Distance entre deux points du même continent = euclidienne ; continents différents = non joignables à pied. Pas besoin de table de transformation CASC.
- `C_TaxiMap.GetTaxiNodesForMap(1414|1415)` répond **sans fenêtre de vol** : 38 + 36 nœuds avec `nodeID`, `name`, `faction`, `position` (x, y sur la carte de continent). Données statiques gratuites ; seul l'état « découvert » reste à apprendre (`isUndiscovered` lu hors fenêtre valait `false` partout, probablement non fiable : à confirmer fenêtre ouverte).
- Waypoint TomTom : `uid = {map, x, y, title=…}`, x et y dans [0, 1] ; `TomTom.waypoints[map][clé]`.
- Vitesse à pied : 7 yd/s (`GetUnitSpeed`), nage 4,72. Cartes : 1413 Tarides, 1414 Kalimdor, 1415 Royaumes de l'Est, 1443 Désolace.

## 1. Faisabilité (ce que l'API permet ou non)

| Brique | Possible ? | Comment / limite |
|---|---|---|
| Lire les points TomTom | Oui | `TomTom.waypoints[map][clé]` (uid : map, x, y, title) + `hooksecurefunc(TomTom, "AddWaypoint"/"RemoveWaypoint")`. Sans TomTom : `C_Map.GetUserWaypoint` (un seul point). Structure exacte de `uid` à confirmer en jeu. |
| Montrer le trajet | Oui | `TomTom:AddWaypoint` pour **l'étape en cours seulement**, remplacée à l'arrivée (le skin de flèche existant `TomTomSkin` marche tel quel). Repli : `C_Map.SetUserWaypoint` + `C_SuperTrack` (déjà utilisé dans `Craft/Sources.lua:783`). |
| Chemins de vol | Oui, en apprenant | `C_TaxiMap.GetAllTaxiNodes(GetTaxiMapID())` ne marche que **fenêtre de vol ouverte** et ne liste que les nœuds découverts. Donc : snapshot à `TAXIMAP_OPENED` (nœuds `REACHABLE`/`CURRENT`, position x,y sur la carte de continent, `nodeID`) dans `TemperedWorksCharDB`. Coûts : `CW.FlightRoutes` (yards par hop, clé `from*10000+to`) + `Flight.Estimate` déjà là (temps appris sur vos vols). **Prendre le vol ne s'automatise pas** (`TakeTaxiNode` protégé) : on surligne le bon bouton sur la carte (déjà hooké : `TaxiNodeOnButtonEnter`). |
| Bateaux / zeppelins | Oui, en données écrites à la main | Aucune API ne donne position ni horaire d'un transport. Ce sont des boucles à période fixe : table `Data/NavTransport.lua` (quai A/B en uiMap+x+y, durée de traversée, période). Attente = période / 2 par défaut (phase inconnue). Amélioration possible : apprendre les durées de traversée comme `Flight.Record`. Liste exacte dépend du contenu Forever (TBC : Exodar/Lune d'argent, Porte des Ténèbres). |
| Portails / téléports / pierre | Oui | Pierre de foyer : `GetBindLocation` + cooldown (`GetItemCooldown`). Sorts connus (`IsSpellKnown`) : Rappel astral, Téléport mage, etc. Portails de villes : arêtes de la même table que les transports (temps ~ 0 + chargement). Cooldown pris en compte (coût = temps restant, ou arête ignorée si trop long). |
| Marche | **Pas de pathfinding** | Le client n'expose ni maillage de navigation ni collision. On ne peut donc pas savoir « où le joueur peut marcher » au sens terrain. Modèle retenu, en 2 niveaux : (a) **zones de marche connexes** : continents, avec liens terrestres entre zones en données (un point sur Kalimdor ne se rejoint pas à pied depuis les Royaumes de l'Est) ; (b) dans une zone connexe : distance à vol d'oiseau × facteur de détour (défaut 1,3, réglable), vitesse = vitesse de monture réglée ou `GetUnitSpeed("player")` quand monté. Plus tard (phase 6) : graphe de routes à la main entre carrefours majeurs, ou **apprentissage des chemins parcourus** (échantillons de position) pour affiner les liens. |
| Vol libre (Outreterre…) | Oui | `IsFlyableArea` + monture volante connue → ligne droite sans facteur de détour. À vérifier dans `ApiList`. |
| Distances en yards | À vérifier | `C_Map.GetMapWorldSize` est dans `ApiList`. Pour passer (uiMap zone, x, y) → coordonnées de continent il faut `C_Map.GetWorldPosFromMapPos` ; **absent de `ApiList.lua`, à tester en jeu**. Repli : table de transformation zone→continent générée via l'export CASC (`UiMapAssignment`, hors des tables actuelles de `data-hub/casc/export.mjs`). |

Conclusion : tout est réalisable **sauf** le pathfinding terrain. Ce qu'on livre est un planificateur de graphe de
transports avec marche approximative, ce qui est exactement ce que fait un humain avec la carte.

## 2. Algorithme (pur Lua, testable hors jeu)

1. Nœuds : départ (position du joueur), N points TomTom, nœuds de vol connus, quais, portails/téléports utilisables, pierre de foyer.
2. Arêtes pondérées en **secondes** : marche (distance × détour / vitesse, seulement dans une même zone connexe), vol (hop appris ou yards/vitesse), transport (attente + traversée), portail/foyer (cooldown + chargement).
3. Dijkstra de chaque nœud d'intérêt (N+1 sources, graphe de quelques centaines de nœuds) → matrice de coûts N+1 × N+1.
4. Ordre des points : brute force si N ≤ 8, sinon plus proche voisin + 2-opt. Options : ordre imposé ou libre, retour à un point (foyer/ville).
5. Calcul découpé en coroutine (une tranche par frame) pour ne pas figer le jeu.
6. Résultat : liste d'étapes `{type=walk|fly|boat|portal|hearth, from, to, secondes, texte}`.

## 3. Fichiers

- `TemperedWorks/Nav/Graph.lua` : Dijkstra, TSP, coûts (pur, sans API WoW).
- `TemperedWorks/Data/NavTransport.lua` : transports, portails, liens terrestres (écrit à la main, comme `Gathering.lua`).
- `TemperedWorks/Modules/Navigation.lua` : module (événements `TAXIMAP_OPENED`, `PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA`, lecture TomTom, avancement des étapes, commande `/tw nav`, réglages `defaults`/`options`).
- `TemperedWorks/UI/NavView.lua` : vue dans la fenêtre principale (liste des points, étapes avec icônes de glyphe et temps, boutons Calculer / Réordonner / Effacer) + widget HUD de l'étape suivante (`UI/HUD.lua`).
- `TemperedWorks.toc` : ajout dans l'ordre de chargement ; `Locales/frFR.lua` pour toute chaîne (`tw-localize`) ; `Migrations.lua` si nouvelles clés de DB.
- `tests/test_nav.lua` : graphe synthétique (vol vs marche, transport avec attente, ordre optimal sur 5 points, zone non connexe → étape manquante signalée), branché dans `tests/run.sh`.
- Version `1.96.0`, README (Features/Commands), CHANGELOG.

## 4. Phases

0. **Sonde en jeu** (`/tw nav probe`) : imprime la présence de `C_Map.GetWorldPosFromMapPos`, `IsFlyableArea`, `TomTom.waypoints`, `C_TaxiMap`, `GetUnitSpeed`. L'utilisateur la lance et envoie la sortie : décide du repli distances avant d'écrire le reste.
1. Coeur pur `Graph.lua` + tests (aucune API WoW).
2. Données : `NavTransport.lua` + snapshot des nœuds de vol à `TAXIMAP_OPENED`.
3. Module : lecture TomTom, construction du graphe, calcul, étape courante envoyée à TomTom, avancement à l'arrivée.
4. UI : vue + HUD + surbrillance du bouton de vol recommandé.
5. Finition : frFR, README, CHANGELOG, version (`tw-release`).
6. Plus tard, hors périmètre initial : graphe de routes, apprentissage des chemins, temps de bateau appris, multi-personnage.

## 5. Décisions prises par défaut (à corriger si besoin)

- Marche = ligne droite × 1,3 dans une zone connexe, pas de graphe de routes au départ.
- Une étape à la fois envoyée à TomTom (jamais tous les points d'un coup), validation d'arrivée par distance.
- Attente de transport = période / 2 tant que rien n'est appris.
- Module désactivé par défaut (comme `TomTomSkin`).

## 6. Risques / non vérifiable ici

- Je ne peux pas lancer le jeu : rien de visuel ni aucune API n'est vérifié avant `/reload` et captures ; les tests simulés ne prouvent pas qu'un appel existe dans le vrai client.
- Contenu exact de Forever (quels bateaux/portails existent) à confirmer pour remplir `NavTransport.lua`.
- Précision de la marche limitée par l'absence de navmesh : un trajet peut être sous-estimé (montagnes, lacs).
