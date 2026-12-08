---
title: Advisor - module de decisions
type: note
tags:
- advisor
- module
permalink: temperedworks/advisor/module-advisor
---

# Module Advisor (decisions, widget, toasts)

`Modules/Advisor.lua` (520 l., categorie `advisor`, `order = 1`, **desactive par defaut** ; les presets Leveling et Complete l'activent). Les decisions sont des **fonctions pures sur des donnees simples** (testees hors jeu) ; les "gatherers" lisent le jeu.

## Suggestions (une option chacune, groupe "Suggestions")
| Cle | Suggestion | Fonction pure / lecteur |
|---|---|---|
| `craft` | quoi fabriquer maintenant (recette faisable avec les sacs qui donne encore du skill) | `A.PickCraft`, `craftCandidates()` |
| `profit` | toast quand une recette faisable devient rentable (ROI et profit minimaux, Auctionator) | `A.IsProfitable`, `suggestProfit` |
| `sell` | chez un marchand : equipement qui n'est pas une amelioration, vendu en un clic (module Gear requis) | `A.PickSell`, `suggestSell` |
| `chores` | corvees : reparation (< `repairBelow` %), sacs presque pleins (`bagsLow`), courrier, quetes a rendre (`A.TurnInWhere`, donneurs memorises dans `cdb.givers`) | `A.Chores`, `suggestChores` |
| `leveling` | zone adaptee au niveau et donjon avec le plus d'ameliorations | `A.PickZone`, `suggestLeveling` |
Autres : `A.CrateEval(data, crate, price, bonus, cratePrice)` evalue une caisse ([[advisor/caisses]]).

## Widget
Liste courte a l'ecran (meilleure d'abord, un bouton par ligne, `A:Act`) : options `showWidget`, `rows` (1-5), `showBackground`, `opacity`. Les memes suggestions alimentent l'accueil ([[advisor/accueil]]). `/tw advice list` les affiche dans le chat.

## Reglages par defaut
`minChance` 25, `minRoi` 30, `minProfit` 5, `sellQuality` 2, `bagsLow` 4, `repairBelow` 35, `opacity` 85, `crateBonus` 0, `crateCount` vrai. Donnees par personnage : `charDefaults = { givers = {} }`.

Liens : [[advisor/index]], [[metiers/routes-et-calcul]] (candidats de craft), [[modules/gear]].
