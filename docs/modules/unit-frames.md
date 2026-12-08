---
title: Module - UnitFrames
type: note
tags:
- module
- interface
- unit-frames
permalink: temperedworks/modules/unit-frames
---

# Module UnitFrames (+ RaidFrames)

`Modules/UnitFrames.lua` (1293 l.), `RaidFrames.lua` (380 l.). Cadres joueur et cible : boutons **securises** (clic = cible, clic droit = menu), portrait rond dans un anneau metal (dore pour elite, argent pour rare, dragon optionnel), badge de niveau, barres de vie/puissance, absorbs, marqueur de raid. Cadres de groupe (party1-4) et de raid compacts.

- Construit d'apres une sonde du client : sante, puissance, absorbs, nom et classe de la cible sont des **secret values** -> seulement passes a `SetValue`/`SetText`/`SetFormattedText`/`AbbreviateNumbers`/`UnitHealthPercent`, jamais compares ([[blizzard-api/auth-et-limites]]).
- Cadres securises : impossible de creer, deplacer ou redimensionner en combat -> travail differe a la fin du combat.
- Auras d'autres unites illisibles en combat/instance : reutiliser `AuraContainer` du jeu (`CW.AuraGroup`).
- Sondes : `/tw uf`, `/tw uf auras`, `/tw uf container`, `/tw selftest` section Unit frames.
- Axe : [[axes/interface]].
