---
title: Advisor - onglet Crates (caisses de ravitaillement)
type: note
tags:
- advisor
- caisses
- hotel-des-ventes
permalink: temperedworks/advisor/caisses
---

# Onglet Crates (Merchant's Favor)

`UI/CratesView.lua` (810 l.) : sous-onglets **Overview** (une banniere par categorie : plantes, minerai, textiles, curiosites, tissus et cuirs, lingots, pieces d'ingenierie ; le cout le plus bas par faveur sur la banniere ; une carte par rang de caisse avec chaque lot et son prix, le moins cher marque), **Table** (chaque lot de chaque caisse sur une ligne, triable), **Rewards** (rangs de reputation, ce que la faveur achete : objets puis recettes par metier, prix et rangs requis), **Guide** (le systeme et comment gagner de la faveur pas cher).
- Prix : `A.CrateEval` du module Advisor ([[advisor/module-advisor]]) : Auctionator, lot le moins cher, remboursement, Performance Bonus (`crateBonus`).
- Donnees : `Data/SupplyCrates.lua` (51 l., ecrites a la main d'apres Wowhead Forever : 30 ids de caisse ; un lot = `{itemID, qty}`, une caisse se remplit avec UN seul lot ; `fam` "raw" donne la moitie de la faveur de "processed" ; rang 1 apprenti .. 4 artisan), `SupplyCratesRecipes.lua` (338 l., 316 recettes des marchands de faveur, lues en decembre 2026), `SupplyCratesRewards.lua` (30 l., seuils de reputation : Neutre 0, Amical 3000, Honore 9000, Revere 21000, Exalte 42000), `SupplyCratesGuide.lua` (textes).
- **Non verifie en jeu** : la mise en page complete, les chiffres faveur/remboursement (tires des guides, pas lus du jeu), les noms d'objets dans la ligne de lot.
Voir [[advisor/index]].
