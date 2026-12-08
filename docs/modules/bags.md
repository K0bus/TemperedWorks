---
title: Module - Bags
type: note
tags:
- module
- qol
- sacs
permalink: temperedworks/modules/bags
---

# Module Bags

`Modules/Bags.lua` (549 l., donnees : scan, disposition, recherche, cache, evenements - pur, sans frames), `BagsView.lua` (743 l., fenetre), `BagsExtra.lua` (bouton des objets de quetes).

- Fenetre de remplacement (touche B, boutons de sacs, marchands, banque ; les fonctions du jeu sont accrochees, jamais remplacees) : 3 dispositions (fusionnee, par sac, par categorie), recherche (nom, type, sous-type), vrai tri (celui du jeu, sinon le notre : stacks partiels d'abord, stoppe en combat ou mort).
- **Cache de banque de tous les personnages** (`TemperedWorksDB.bankCache`) : `/tw bank <texte>` liste qui possede un objet.
- Cadres de sacs du jeu caches par `SetParent` (aussi en combat). Audit contre Bagnon (v1.98.0). Piege : le premier `Hide()` ne doit pas synchroniser les sacs du jeu (v1.98.1).
- Evenements : les rafales d'info d'objets sont regroupees ; slots crees avant le combat.
- Axe : [[axes/qol]]. Non verifie en jeu : voir CHANGELOG 1.98.x.

Documentation detaillee : [[bags/index]] (donnees et tri, fenetre, banque et cache, bouton Extra, integrations).
