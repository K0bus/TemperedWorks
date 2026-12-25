---
title: Module - Donjons a plusieurs entrees (parties)
type: note
tags:
- module
- journal
- donjons
- data
permalink: temperedworks/modules/donjons-multi-entrees
---

# Donjons a plusieurs entrees

`TemperedWorks/Data/Dungeons.lua` (donnees pures + fonctions pures, expose `CW.Dungeons`), locales `Locales/frFR_Dungeons.lua`, tests `tests/test_dungeons.lua`.

## Probleme
Les donnees du journal (`TemperedWorks_Journal/Data.lua`, genere par `Tools/build_journal.py` depuis wago `DungeonEncounter`/`Map`) ont UNE instance par id de carte. Stratholme, Pic Rochenoire, Hache-Tripes, Monastere ecarlate et Maraudon sont en jeu plusieurs runs distincts (entree, boss, quetes differents). Sans decoupage, butin / quetes / routes de farm / guide de classe melangent les parties.

## Decision
- Data.lua reste inchange (pas de reseau pour regenerer). Le mapping boss -> partie vit dans `Dungeons.lua`, verifie contre Data.lua par `tests/test_dungeons.lua` (chaque boss de Data.lua d'une instance multi-parties est dans exactement UNE partie, chaque partie a >= 1 boss, ids d'encounter et de creature coherents).
- Modele : `parts = { { key, label, short, words, bosses = { {id, npc, alt, en, extra, uncertain} }, entrance, lfg } }`. `extra` = boss/rare cite par les guides mais PAS un encounter du journal ; `uncertain` = placement non confirme au-dela d'une source.
- Les entrees du `Legacy.lua` (`wing = "Lower"`...) et `ClassGuide.lua` (`WING`) sont des precurseurs ; `CW.Dungeons.ResolveName` les remplace.

## API (stable)
Voir l'en-tete de `Data/Dungeons.lua`. Resume :
- `CW.Dungeons.INSTANCES` = `{189, 229, 329, 349, 429}`
- `IsMultiPart(instId)`, `Parts(instId)`, `PartByKey(instId, key)`
- `PartOfBoss(instId, nomAnglaisOuIdEncounter)` -> `partKey, part` (accepte "A or B" si d'accord)
- `PartOfNpc(npcId)` -> `instId, partKey, part`
- `ResolveName(nomAnglais [, boss])` -> `{instId, partKey|nil [, bossPartKey, conflict]}` ou `nil`
- `Label(instId, partKey)`, `ShortLabel(...)` (localises via `L[]`), `Entrance(instId, partKey)`
- `RegisterInstanceNames(journalInstances)` : a appeler une fois avec `J.Data().instances` pour que `ResolveName` connaisse tous les noms simples (ex. "Ruins of Lordaeron").
- `SameName[nomNormalise]` : instances du journal qui partagent un nom anglais (Naxxramas 533 / 2921).

`ResolveName` tolere : alias ("UBRS", "LBRS", "DM East", "Strat Live"), suffixes de quete/butin ("... questline", "... (BoE)", "(quest reward)", "(zone drop)"), "Lieu - detail", "Lieu, detail", "Titre de quete (Lieu)", parentheses de partie "Stratholme (Undead)". Une chaine qui cite PLUSIEURS instances ("Stratholme / Scholomance ...") renvoie `nil` volontairement (ambigu : le guide doit etre corrige ou affiche tel quel). Les ids 900001/900002 sont les raids synthetiques de `Legacy.lua` (Hyjal Summit, Barrow Deeps), absents du journal genere.

## Ajouts pour les regles de fin (Dungeons.lua)
- `part.final` (ids d'encounter a tuer tous) : `CW.Dungeons.FinalOf(instId, partKey)` ; `boss.optional` : `IsOptionalBoss(instId, boss)` (Hel'nurath, Tsu'zee, Stonespine, Valthalak) ; `RequiredParts(instId)`. Consommes par `J.CheckCleared` (cle `instId:PARTIE`, voir [[modules/journal]]).
- L'ordre des boss n'est PAS une regle de fin (Whitemane ne finit que la Cathedrale).

## Parties
| Instance (id) | Partie (cle) | Entree (Wowhead, non verifie) | Boss du journal |
|---|---|---|---|
| Stratholme (329) | Cote vivant / Scarlate (`LIVE`) | Porte principale, Maleterres de l'Est 26.9, 11.8 | Forresten, Timmy, Malor, Willey, Galford, Balnazzar, The Unforgiven, Ezra Grimm, Postmaster Malown, Skul, Crimson Hammersmith |
| | Cote mort-vivant (`UNDEAD`) | Porte de service, 43.5, 17.8 | Anastari, Nerub'enkan, Maleki, Barthilas, Ramstein, Rivendare, Black Guard Swordsmith, Stonespine |
| Pic Rochenoire (229) | Inferieur (`LBRS`), lfg 31 (suppose) | Blackrock Mountain 80.3, 40.5 | Omokk, Vosh'gajin, Voone, Smolderweb, Urok Doomhowl, Zigris, Halycon, Gizrul, Wyrmthalak |
| | Superieur (`UBRS`), lfg 43 (suppose) | via LBRS (porte du Sceau d'Ascension), pas de coordonnees | Emberseer, Rend Blackhand, The Beast, Drakkisath, Lord Valthalak |
| Hache-Tripes (429) lfg 33/35/37 | Est (`EAST`) | Warpwood Quarter 64.8, 30.2 | Zevrim, Hydrospawn, Lethtendris, Pusillin, Alzzin |
| | Ouest (`WEST`) | Capital Gardens 60.2, 30.4 | Tendris, Illyanna, Kalendris, Immol'thar, Tortheldrin, Lord Hel'nurath, Tsu'zee |
| | Nord (`NORTH`) | Gordok Commons 62.4, 24.8 | Mol'dar, Stomper Kreeg, Fengus, Slip'kik, Kromcrush, Cho'Rush, King Gordok |
| Monastere ecarlate (189) | Cimetiere (`GRAVEYARD`) | Tirisfal 82.3, 33.4 (porte interieure) | Vishas, Thalnos |
| | Bibliotheque (`LIBRARY`) | idem | Loksey, Doan |
| | Armurerie (`ARMORY`) | idem | Herod |
| | Cathedrale (`CATHEDRAL`) | idem | Fairbanks, Whitemane |
| Maraudon (349) | Orange (`ORANGE`, Foulspore) | Desolace 29.0, 62.5 (grotte) | Noxxion, Razorlash |
| | Violet (`PURPLE`, Wicked Grotto) | idem | Lord Vyletongue |
| | Interieur (`INNER`, Earthsong Falls) | depuis orange/violet | Celebras (incertain), Landslide, Gizlock, Rotgrip, Theradras |

Extras (non-encounters des guides) : Dathrohan, Jarien et Sothos (LIVE) ; Mor Grayhoof, Spirestone Lord Magus, Bannok Grimaxe (LBRS) ; Solakar, Goraluk, Gyth, Jed Runewatcher (UBRS) ; Isalien (EAST) ; Tribute Chest (NORTH) ; Mograine (CATHEDRAL) ; Meshlok (PURPLE).

## Instances volontairement NON decoupees
Blackrock Depths (230, la porte vers Molten Core n'est pas une partie), Uldaman (70, deux portes, meme instance), Gnomeregan (90, entree + tram), Wailing Caverns, Sunken Temple, Zul'Gurub, Scholomance, Onyxia. `CW.Dungeons.SINGLE_NOTES`. Instances propres a Forever (Karazhan Crypts 2875, The Shaper's Terrace 3001 : bosses melanges de rares...) : structure interne inconnue, a examiner.

## Cas ambigus / non verifie en jeu
- Aucune coordonnee d'entree n'est verifiee en jeu (`verified = false`). Source : guides Wowhead "Dungeon Entrances" (rediges pour Cataclysm, coordonnees de la carte de zone) ; Mobalytics donne 30.0, 16.0 pour la porte principale de Stratholme : ecart a trancher en jeu.
- Stratholme : la consigne initiale disait « Vivant = porte de service, Mort-vivant = porte principale ». Les guides Wowhead Forever / forum Blizzard disent l'inverse : porte PRINCIPALE = cote vivant (Scarlate), porte de SERVICE = cote mort-vivant. Le code suit les guides. Placement des mini-boss d'apres le guide Wowhead Forever (Live : Ezra Grimm, Skul, Forresten, The Unforgiven, Postmaster Malown, Crimson Hammersmith) et Mobalytics (Undead : Stonespine) ; Black Guard Swordsmith deduit du nom. Jarien et Sothos : salle de Balnazzar (cote vivant).
- `lfg` : 31 = LBRS et 43 = UBRS est une DEDUCTION (ordre des ids), `lfgVerified = false`. Pour Hache-Tripes, les ids 33/35/37 ne sont pas associes aux ailes (`DEF[429].lfgAll`) : a lire en jeu (`GetLFGDungeonInfo`).
- Celebras the Cursed : place dans INNER d'apres Icy Veins (5 boss interieurs) ; d'autres guides le placent apres le couloir violet (`uncertain = true`).
- Jed Runewatcher (UBRS d'apres les guides de classe), Isalien (EAST d'apres les guides) : `uncertain`.
- Urok Doomhowl : LBRS (bloc d'encounters 267-275 + guides majoritaires) ; un guide (HUNTER.lua) ecrit « Upper Blackrock Spire + Urok Doomhowl » : `test_dungeons.lua` l'affiche comme incoherence de guide (non bloquant).
- Naxxramas : 533 (raid) et 2921 (donjon Forever, « Spirit of Mograine ») portent le meme nom anglais ; `ResolveName("Naxxramas")` donne 533, 2921 uniquement par id.
- Noms FR : `frFR.lua` traduit « Lower/Upper Blackrock Spire » par « Pic Blackrock inferieur/superieur » alors que le journal (client) dit « Pic Rochenoire » ; les fichiers `Guides_*.lua` divergent entre eux sur « Dire Maul West » (« Hache-Maul ouest » dans Guides_SHAMAN.lua). Non corrige ici (fichiers d'une autre session).
- Chaines `where` documentees comme non resolvables : « Stratholme / Scholomance » (Tier0.lua), « Stratholme / Scholomance / Blackrock Spire (zone drop, BoE) ».

## Suite (pour les autres chantiers)
Fait cote journal (voir [[modules/journal]], section Parties) : filtres par partie des boss, quetes, niveaux, sources, fin de donjon, entrees, guide de donjon. Reste : brancher l'interface (onglets / boutons par partie). Ancien plan : filtrer boss/butin/quetes par partie (`PartOfBoss`, `PartOfNpc`). Quetes : lier par `PartOfNpc` du donneur/objectif. Guide de donjon / routes de farm : une entree par partie (`Entrance`). Guide de classe / equipement : `ResolveName(where, boss)` pour afficher le bon label (`Label`) et les bons liens.
