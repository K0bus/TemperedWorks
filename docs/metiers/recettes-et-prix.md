---
title: Metiers - recettes, prix et detail
type: note
tags:
- metiers
- recettes
- prix
permalink: temperedworks/metiers/recettes-et-prix
---

# Recettes, prix et detail

- **`Craft/Recipes.lua`** (425 l.) : couche de donnees de la profession ouverte : collecte, categories, reactifs, comptes, quantites fabricables. Tout appel API sous `pcall` (plusieurs appels non documentes ou pouvant lever sur Forever).
- **`Craft/Prices.lua`** (65 l.) : economie d'un craft : cout des reactifs, valeur de vente **apres commission HV**, profit, ROI. Source : Auctionator, lu par `ShoppingList.lua` (`Auctionator.API.v1.GetAuctionPriceByItemID`, via `SL.HasPrices()`) ; `Craft/Prices.lua` appelle `CW.ShoppingList`.
- **`UI/Craft/RecipesTab.lua`** (278 l.) : barre de skill, recherche + filtre, arbre de categories (liste virtuelle, `UI/VirtualList.lua`) a gauche, detail a droite.
- **`UI/Craft/Detail.lua`** (666 l.) : icone/nom/etoile, case "suivre", description, pre-requis, reactifs (en sac/banque, "compter dans le cout"), ajout a la liste / a la route, bloc prix (achat/vente/profit/ROI), Creer / Tout creer.
- **`UI/Craft/ProfitTab.lua`** (203 l.) : toutes les recettes (apprises ou non) avec cout, vente, profit, ROI ; triable, deux filtres.
- Difficulte : barre orange/jaune/vert/gris ; seuils reels des tables du jeu (`low` = debut du jaune, `high` = debut du gris, vert au milieu : `Data/Recipes.lua`).
- Infobulles partagees (`UI/Tooltips.lua`) : infobulle d'objet/sort du jeu + combien en requiert chaque route de metier.

Voir [[metiers/routes-et-calcul]], [[axes/hotel-des-ventes]].
