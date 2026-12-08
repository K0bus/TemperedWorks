---
title: Axe - Metiers (secondaire)
type: note
tags:
- axe
- metiers
permalink: temperedworks/axes/metiers
---

# Metiers (axe d'origine, maintenant secondaire)

Ancien nom du projet : **Craftwright** (migration : etape 4 de `Migrations.lua`, `Tools/migrate_wtf.sh`).

- **Hub** (`UI/HubView.lua`) : cartes des metiers (principaux, secondaires), progression, prochaine etape de la route ; clic = ouverture en un clic.
- **Remplacement de la fenetre Blizzard** (`Craft/Takeover.lua`, `UI/Craft/*`) : onglets Recettes (arbre, recherche, filtres, favoris, barre de difficulte, prix), Route, Liste d'achats, Rentabilite, Sorts, Guide de collecte. Fenetre Blizzard en **alpha 0, jamais `Hide()`** ; conflit avec `NaowhForever_Professions`.
- **Route** (`RouteManager.lua`, `Calculator.lua`, `Craft/AutoRoute.lua`) : plusieurs routes par metier, bouton **Auto** (route la moins chere de 1 a 300 avec les prix Auctionator), "Craft xN" depuis la route, envoi vers la liste d'achats (`ShoppingList.lua`).
- **Sources de recettes** (`Craft/Sources.lua`, `Data/RecipeSources.lua`, `/tw admin`) : vendeurs/entraineurs/drops vus en jeu + Questie + import depuis l'extension navigateur ([[projet/outils-hors-jeu]]).
- **Autres** : recharges de crafts (`CraftCooldowns.lua`), guide de metier (`ProfGuide`), instructeurs (`Data/Trainers.lua`, `Tools/build_trainers.py`), guide de farm (`Farm.lua`).
- Donnees : `Data/Recipes.lua` genere par `Tools/build_recipes.py` (wago.tools, cache vide obligatoire) - ne pas editer a la main.

Voir [[axes/hotel-des-ventes]] pour les prix, [[projet/vision]].

Documentation detaillee par sous-ensemble : [[metiers/index]].
