---
title: Bags - vue d'ensemble
type: note
tags:
- bags
- index
permalink: temperedworks/bags/index
---

# Module Bags : vue d'ensemble

Module `Bags` (categorie `items`, **desactive par defaut**, icone `bag`) : fenetre de sacs de remplacement + cache de banque de tous les personnages + bouton "Extra" des objets de quete. Ajoute en 1.1.0 ; audite contre Bagnon en 1.98.0. Resume : [[modules/bags]] ; axe : [[axes/qol]].

| Fichier | Role | Note |
|---|---|---|
| `Modules/Bags.lua` (549 l.) | module + donnees pures (scan, categories, recherche, disposition, tri, cache) + evenements | [[bags/donnees-et-tri]], [[bags/banque-et-cache]] |
| `Modules/BagsView.lua` (743 l.) | fenetre : barre d'outils, grille, pied, rangee de sacs, accroches sur les sacs du jeu | [[bags/fenetre]] |
| `Modules/BagsExtra.lua` (232 l.) | bouton "Extra" : objets de quete a utiliser | [[bags/bouton-extra]] |
| Consommateurs | `Modules/AuctionSellList.lua`, `UI/MaterialsPanel.lua`, bloc "bags" d'`InfoBar` | [[bags/integrations]] |

Architecture : `Bags.lua` ne cree **aucune frame** (donnees pures + evenements) ; la vue s'abonne par `Bags.Hook(kind, fn)` (`enable`, `disable`, `option`, `refresh`), chaque callback sous `pcall`. Commandes : `/tw bags` (ouvre/ferme la fenetre), `/tw bank` (banques en cache) et `/tw bank <texte>` (qui possede l'objet, 20 resultats max).

## Reglages (defauts)
Fenetre : `replace` vrai, `mode` `merged` (`bags` ou `category`), `columns` 10 (6-20), `size` 36 (28-48), `qualityBorder` vrai. Extra : `extraButton` vrai, `extraArea` vrai, `extraStarter` vrai, `extraWatched` faux, `extraSkipTracked` faux. Banque : `cache` vrai. `pos` n'est pas exportee dans un preset (`presetSkip`).

Tests : `tests/test_modules.lua` (couvre aussi le micro-menu/barre de sacs de l'InfoBar). Pas de test dedie des sacs : un point a combler.

## Ecart doc / code
Le CHANGELOG (1.98.0, 1.98.3) cite `/tw bags extra` et `/tw bags debug`, mais le code actuel n'enregistre que `/tw bags` (basculer la fenetre) et `/tw bank` : ces sous-commandes n'existent plus (ou n'ont jamais ete branchees). `debug` existe pour Tonic, Chat et LootRoll, pas pour Bags.
