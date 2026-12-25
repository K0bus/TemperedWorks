---
title: Module - Gear (ameliorations d'equipement)
type: note
tags:
- module
- qol
- advisor
- equipement
permalink: temperedworks/modules/gear
---

# Module Gear

`Modules/Gear.lua` (1371 l., le plus gros fichier, **a decouper quand on le touche** - ROADMAP), `GearScore.lua` (86 l., moteur de comparaison sans UI), `UI/GearView.lua`, `UI/EquipmentView.lua`, donnees `Data/Equipment*.lua`.

- Ne montre que les **ameliorations directes** (sacs, recompenses de quete, vendeurs, journal de quetes) ; les pieces portees en retard (N niveaux, defaut 8 ; emplacements vides des le niveau 10) sont seulement listees dans la fenetre Gear et `/tw gear list`.
- Score de stats selon le focus de jeu (poids approximatifs a regler, `/tw gear stats`) ; integration **Pawn** (echelles) quand present.
- Multi-spe (1.171.0) : le jugement passe par `G:Judge(groupe)` du module Specs (focus + echelles par groupe de talents, principale JcE/JcJ), voir [[projet/multi-spe]].
- Fenetre Gear (`/tw gear`) : onglets Emplacements, Quetes (recompenses meilleures, pretes a rendre d'abord), Donjons (liste triee, gain par echelle Pawn). Fenetre de quete : chaque recompense recoit son gain ; "Best choice" ou "Best sale" (prix marchand) sinon. Gain >999 % = infini dore, Ctrl pour la vraie valeur (borne 9999 %).
- Alimente le Conseiller (decision *sell*) : [[axes/advisor]]. Axe : [[axes/qol]].

## Donjons a plusieurs entrees (parties)
- `G.LootInstances()` donne **une entree par (instance, partie)** pour Stratholme, Pic Rochenoire, Hache-Tripes, Monastere ecarlate et Maraudon (`CW.Dungeons`, voir [[modules/donjons-multi-entrees]]) ; les autres instances restent une entree. Entree : `{ name, minLevel, maxLevel, bosses, instId, partKey, partLabel, key }` ; `name` = `Dungeons.Label` pour une partie ; `key` = `instId..":"..(partKey or "-")`.
- Boss -> partie par `Dungeons.PartOfBoss(instId, id d'encounter)` puis nom anglais. Un boss non mappe est range dans une entree sans partie (nom de l'instance).
- Niveaux : `J.LevelRange(inst, partKey)` (le Journal peut ignorer le 2e argument : alors niveau de l'instance).
- `LootSummary` / `ScanLoot` ne voient que les boss de leur partie (totaux et meilleur gain par emplacement par partie). Les lignes de `ScanLoot` portent `partKey` / `partLabel` (libelle court, affiche apres le boss).
- `G.lootCache` est indexe par `entry.key` (chaine) : il survit a la reconstruction de la liste (toutes les 60 s). Le Conseiller (`Advisor.dungeonCache`) utilise la meme cle ; la suggestion "meilleur donjon" recommande donc la bonne partie avec son libelle.
- Tests : `tests/test_gear_parts.lua`. Rendu en jeu non verifie.
