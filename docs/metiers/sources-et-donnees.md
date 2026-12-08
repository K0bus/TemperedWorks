---
title: Metiers - sources de recettes et donnees
type: note
tags:
- metiers
- donnees
permalink: temperedworks/metiers/sources-et-donnees
---

# Sources de recettes et fichiers de donnees

## Code
- **`Craft/Sources.lua`** (840 l.) : d'ou vient une recette, memorise pendant le jeu (le jeu n'a ni PNJ ni lieu) : vendeur d'un objet de recette, instructeur, objet en butin, avec PNJ, zone, position ; stocke dans `TemperedWorksDB.sources` (compte), cle = sort de la recette (instructeur) ou objet (vendeur/drop). Lit aussi **QuestieDB** (`LibQuestieDB`) : vendeurs, drops, PNJ, positions ; `/tw questie [npcID]`.
- **`UI/AdminView.lua`** (380 l., `/tw admin`) : chaque recette sans source connue, adresses Wowhead a ouvrir a la main, formulaire (PNJ, zone, coordonnees, prix), export/import du texte de `Data/RecipeSources.lua`. Rien n'est recupere automatiquement. Import depuis l'extension navigateur ([[projet/outils-hors-jeu]]).

## Donnees (`Data/`) - generees : ne pas editer a la main
| Fichier | Contenu | Generateur |
|---|---|---|
| `Recipes.lua` (3415 l.) | recettes, seuils de skill (build 1.60.1.71037) | `Tools/build_recipes.py` (wago.tools) |
| `RecipeSources.lua` (6727 l.) | sources (ref. build 1.60.1.71139) | data-hub (`hub.export`) |
| `ReagentSources.lua` (311 l.) | provenance des reactifs (prix vendeur, PNJ, objets, drops) | data-hub |
| `Farm.lua` (2226 l.) | zones de farm (QuestieDB, densite de spawn, pas de taux de drop) | data-hub |
| `Trainers.lua` (747 l.) | instructeurs de metiers (valeurs Classic) | `Tools/build_trainers.py` |
| `ClassTrainers.lua` (1587 l.) | instructeurs de classe | `Tools/build_class_trainers.py` |
## Donnees ecrites a la main
`Gathering.lua` (166 l., aucun prerequis de noeud dans l'API -> donnees livrees ; zones recoupees avec GatherMate2), `ProfRoutes.lua` (429 l., routes et tables de collecte des guides Forever, noms anglais), `ProfGuides.lua` (465 l., textes de l'onglet Professions), `ProfessionSpells.lua` (24 l.), `ReagentSources`/`RecipeSources` ne sont **pas** a la main.

Voir [[projet/outils-hors-jeu]], [[projet/integrations]], [[metiers/index]].
