---
title: Module - ZoneGuide (guide de quetes d'une zone)
type: note
tags:
- module
- guide
- questie
permalink: temperedworks/modules/zone-guide
---

# ZoneGuide (`Modules/ZoneGuide.lua`, 1.162.0)

Enfant de Guides (comme DungeonGuide / ProfGuide) : toutes les quetes d'une zone en un parcours pas a pas. Lancement : Conseiller > Leveling > **Zones** (une ligne de niveau se deplie en une carte par zone avec ses compteurs Questie ; cartes "New zones" aussi ; `V.ZoneByName` relie le nom localise de `Data/Leveling.lua` a `Guide.ZONES`) ou > Quetes, zone depliee, carte **Start the zone guide** (`UI/LevelingView.lua`), ou `/tw zguide [stop]` (zone courante via `Guide.CurrentMap`).

## Collecte (`ZG.Collect(zone, level, ahead, group)`)
- Quetes = `QuestieJourney.zoneMap[zone.area]` non faites ; gardees : dans le journal, `IsDoable` (niveau ignore, jusqu'a `Guide.db.ahead` niveaux au-dessus), ou "next" (prerequis restants tous dans la liste ; elagage iteratif). Exclues : repetables (`IsRepeatable` / `specialFlags` bit 1, **non verifie**), `IsDungeonQuest`, `IsGroupQuest` sauf option `groupQuests` (Guides), metier/reputation.
- Lieux : `J.QuestPlace(q, finish, zone.map)` (debut / rendu ; un PNJ present dans plusieurs zones est pris dans celle du guide, sinon `spawnOf` prend la 1re zone par id). Verifie en jeu (Berceau) : Esprits troubles de Kel'Theril reste ecartee, receveur en Maleterres de l'est (1423), **confirme par l'utilisateur en jeu** (donnee Questie juste) ; Tinkee (Steppes ardentes) et Zverenhoff idem, hors continent. `J.Objectives(id, zone.map)` (prefere les spawns de la carte de la zone), `triggerEnd` Questie -> objectif `kind = "area"` (pas de cible). Objectif dans un donjon, ou dont le seul lieu connu est sur un autre continent / une carte non placable (`ZG.Away`, via `N.Place`) -> sans lieu .
- Champs Questie lus en plus : `exclusiveTo`, `triggerEnd`, `IsGroupQuest`, `IsDungeonQuest` : **non verifies en jeu**.

## Plan pur (`ZG.Plan(quests, env)`) : double priorite
1. Cible = action (TAKE/DO/TURN) de **plus bas niveau de quete**, dans la zone d'abord (`env.home`: meme uiMapID ; une ville = autre carte = a la fin), egalite -> la plus proche.
2. **Sur le chemin** : une action dans la zone a moins de `near` (60 m) ou dont le detour `d(pos,a)+d(a,cible) <= d(pos,cible)*1.35 + near` passe avant, la plus proche d'abord (`route = true` si de niveau superieur).
3. Au lieu atteint, tout ce qui est a moins de `near` est fait (rendre, puis prendre, puis objectifs).
- Niveau attendu : XP de quete (`Guide.QuestXP`) cumulee avec `ZG.XP_TO_NEXT` (courbe Classic, `UnitXPMax` pour le niveau actuel) -> une quete `req` plus haute entre quand le plan l'atteint ; `waiting` = celles jamais atteintes -> `cdb.waiting` (niveaux requis), reconstruction au `PLAYER_LEVEL_UP` qui en atteint une.
- Exclusives : la premiere prise gagne (les autres `dropped`, ni faites ni "skipped").
- Raccourcis : distances en ligne droite (`DG.Distance`), XP des monstres non comptee (le niveau attendu est en retard).

## Rentabilite XP / distance (`ZG.Worth`, option `zoneWorth`, defaut 25)
- Cout d'une quete = son propre trajet (debut -> objectifs dans l'ordre liste -> rendu ; troncons < `near` gratuits ; plancher 100 m) + `ZG.WORK` = 300 m par objectif (temps de kill/collecte). Hypothese a l'origine (non confirmee) : les livraisons au meme PNJ ecrasaient la mediane. Essais en jeu au Berceau : 7 ecartees au depart ; les vraies causes etaient 2 quetes repetables a 110 XP (exclues depuis) et des rendus sur l'autre continent (legitimes).
- Distances de la rentabilite : `ZG.KnownDistance` (meme continent -> metres, autre continent -> 1e5, carte non placable par `N.Place` -> nil = troncon ignore et signale). `DG.Distance` (ordre du trajet) renvoie 1e5 dans les deux derniers cas : ne pas s'en servir pour juger un cout.
- Diagnostic : `/tw zguide why` (`ZG.WhyLines`, garde en session dans `M.why`) : mediane, seuil, chaque quete (XP, m, XP/100 m, suite, plus long troncon > 5000 m avec sa carte, troncons inconnus). Taux = XP a votre niveau / cout.
- Seuil = `zoneWorth` % de la **mediane** des taux de la zone (relatif : s'adapte au niveau). Une chaine compte comme un tout : meilleur taux de la quete seule ou avec la meilleure suite qu'elle ouvre -> une quete pauvre qui debloque une riche reste (`unlock`, indice "opens a better quest") ; une chaine pauvre part entiere (cascade sur les prerequis ecartes).
- Toujours gardees : dans le journal, XP inconnue. Les ecartees sont listees au lancement (`cdb.worthless`), elles ne sont ni "skipped" ni "waiting".
- Raccourci : un trajet partage par plusieurs quetes est compte pour chacune.

## Partage avec le guide de donjon
- Etapes de meme forme, `DG.StepDone` / `DG.Resume` / `DGM.LogObjective` ; bouton cible = methodes de DungeonGuide copiees sur le module (`TargetNames`, `NpcSet`, `ApplyTarget`) ; le bouton `target` est enregistre par DungeonGuide.
- Zone d'objectif sur la carte (`NavMap.zone`) : seul le guide affiche (`Guides.Active()`) la dessine ; l'autre met `zoneKey = false` pour redessiner a son retour.
- Prise/rendu auto : un seul gestionnaire (DungeonGuide `mine`) sur l'union des deux ensembles ; option `auto` dans le groupe Guides.

Tests : `tests/test_modules.lua` section "Zone guide" (plan, XP, exclusives, faux Questie). Voir [[modules/guide-widget]], [[advisor/leveling]], [[axes/guides-questie]].
