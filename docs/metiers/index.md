---
title: Metiers - vue d'ensemble
type: note
tags:
- metiers
- index
permalink: temperedworks/metiers/index
---

# Metiers : vue d'ensemble (axe secondaire)

Fichiers (au 2026-12-08) : `Calculator.lua` (66 l.), `RouteManager.lua` (359), `ShoppingList.lua` (292), `Craft/*` (12 fichiers), `UI/Craft/*` (5), vues `UI/HubView`, `ProfessionView`, `ProfsView`, `RouteView`, `RouteDialogs`, `GatherView`, `MaterialsPanel`, `RecipePicker`, `AdminView`, `SpellsTab`, modules `CraftCooldowns`, `Farm`, `ProfGuide`, `ClassTrainer`. Axe : [[axes/metiers]].

## Sous-ensembles
- [[metiers/fenetre-et-takeover]] - Hub, remplacement de la fenetre Blizzard, onglets, favoris, liens de chat, sorts
- [[metiers/recettes-et-prix]] - donnees de recettes de la profession ouverte, prix/ROI, onglets Recettes et Rentabilite, detail
- [[metiers/routes-et-calcul]] - Calculator, RouteManager, AutoRoute, SelfCraft, editeur de route
- [[metiers/liste-d-achats]] - Plan, ShoppingList, onglet de liste, lien avec l'hotel des ventes
- [[metiers/sources-et-donnees]] - Sources, vue Admin, fichiers `Data/`, chaine de generation
- [[metiers/comparatif-crafters-journal]] - analyse de Crafter's Journal, ecarts avec TW et plan P1-P5
- [[metiers/guides-de-metier]] - guide pas a pas (ProfGuide), onglet Professions, guide de collecte, farm, recharges

## Flux de donnees (resume)
Donnees statiques (`Data/Recipes.lua` + sources/reactifs) -> `Calculator` (chance de skill-up) -> `RouteManager` (une route par metier et par personnage dans `charDB.routes`) -> `ShoppingList`/`Craft/Prices` (cout avec Auctionator) -> vues. La fenetre du jeu reste ouverte a alpha 0 pour que les donnees de recettes restent lisibles.

## Regles et pieges
- Fenetre Blizzard : alpha 0, **jamais `Hide()`** (OnHide -> `CloseTradeSkill`, donnees perdues). Conflit avec `NaowhForever_Professions`.
- Appels de recettes non documentes ou pouvant lever une erreur sur Forever : tous sous `pcall` (`Craft/Recipes.lua`). Schemas de recettes lisibles seulement fenetre ouverte -> reactifs "snapshottes" a l'ajout a la liste.
- Prix : Auctionator ; sans lui, tout marche sauf les couts ([[projet/integrations]]).
- API in-game associee : [[blizzard-api/index]] (ex. `C_TradeSkillUI.*` presents, `SelectRecipe` absent).
- Tests : `tests/test_calc.lua`, `test_autoroute.lua`, `test_price2.lua`, `test_profguide.lua`, `test_data.lua`.
