---
title: Metiers - routes et calcul
type: note
tags:
- metiers
- routes
permalink: temperedworks/metiers/routes-et-calcul
---

# Routes et calcul de skill-up

- **`Calculator.lua`** (66 l.) : maths pures (aucune API WoW, testable hors jeu) : `GetSkillUpChance(s, thresholds)`, `Estimate(current, target, thresholds, skillGainPerCraft)`. Test : `tests/test_calc.lua`.
- **`RouteManager.lua`** (359 l.) : une route par metier et par personnage (`charDB.routes`). Route = `{ startSkill, steps }`, step = `{ recipeID, name, icon, targetSkill, thresholds?, skillGain? }` ; la plage d'une etape va de la cible precedente (ou `startSkill`) a `targetSkill`. Plusieurs routes nommees (`AddRoute`, `SwitchRoute`, `DeleteRoute`), route fixe (`UseFixed`), operations d'etape (`AddStep`, `SetStepRecipe`, `SetStepTarget`, `SwapRecipes`, `SplitStep`, `RemoveStep`), cache des recettes (`CacheRecipes`), `Evaluate`.
- **`Craft/AutoRoute.lua`** (193 l.) : la chaine de recettes la moins chere de 1 a 300 depuis les donnees statiques et les prix Auctionator. `Solve()` pur (teste, `tests/test_autoroute.lua`), `Candidates()` lit le jeu, `Analyze()` compare "recettes d'instructeur seulement" et "instructeur + recettes en butin" (cout, crafts, etapes, ou infaisable). Estimations approximatives (conditions/couts d'instructeur approches).
- **`Craft/SelfCraft.lua`** (110 l.) : materiaux fabricables par le metier lui-meme (tailleur : rouleaux de tissu ; forgeron : poids) quand c'est moins cher que l'achat ; sert aussi a monter le metier ; aides pures sur `Data/Recipes.lua`.
- **`UI/RouteView.lua`** (559 l.) : editeur : progression globale + une carte par plage (recette, curseur "jusqu'au skill", estimation de crafts, reordonner/scinder/retirer) ; a droite le panneau de materiaux.
- **`UI/RouteDialogs.lua`** (217 l.) : modales : saisie de nom, analyse de l'auto-route. **`UI/RecipePicker.lua`** (208 l.) : selecteur de recette d'etape. **`UI/MaterialsPanel.lua`** (213 l.) : panneau reutilisable materiaux/couts (`CW.MaterialsPanel.Create`).
- Bouton "Craft xN" sur l'etape active (nombre limite par les sacs) ; revente : les produits qu'une route reutilise comme materiaux ne sont pas comptes comme vendus (v1.70.1) ; la liste suit la route dans l'ordre (1.70.1, 1.70.0).

Voir [[metiers/liste-d-achats]], [[metiers/guides-de-metier]], [[metiers/index]].
