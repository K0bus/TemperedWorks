---
title: Metiers - guides, collecte, farm et recharges
type: note
tags:
- metiers
- guides
permalink: temperedworks/metiers/guides-de-metier
---

# Guides de metier, collecte, farm, recharges

- **`Craft/ProfGuide.lua`** (158 l., logique pure) : transforme une route (la votre ou la moins chere d'AutoRoute) en etapes executables : `LEARN`, `BUY`, `GATHER`, `MAKE`, `CRAFT` (`c` = confiance la plus basse des donnees, 0 inconnue .. 4 vue en jeu). Calcule dans l'addon, jamais par le data-hub. Test : `tests/test_profguide.lua`.
- **`Modules/ProfGuide.lua`** (343 l., module, categorie advisor) : joue le guide comme widget HUD : etape courante, waypoint vers le PNJ le plus proche (Questie), precedent/passer/arreter ; une etape se valide seule (recette connue, objets en sac, skill atteint) ; progression sauvegardee par personnage. Icones par type d'etape.
- **`UI/ProfsView.lua`** (263 l.) : onglet **Professions** de la fenetre Advisor : les douze metiers, trois sous-onglets Apercu / Route (par tranche, tranche du skill allumee, liste d'achats en fin) / Astuces + FAQ. Faits : `Data/ProfRoutes.lua` ; textes : `Data/ProfGuides.lua`. Voir [[advisor/professions]].
- **`UI/GatherView.lua`** (413 l.) : guide de collecte (Herboristerie, Minage, Depecage, Peche), une carte par plage de skill (quoi et ou), plage courante allumee ; les metiers de fabrication ont un onglet **Gathering** equivalent pour leurs materiaux.
- **`Modules/Farm.lua`** (168 l., partie du module Tooltip) : infobulle d'un reactif -> ou le farmer (creatures proches de votre niveau, les plus denses d'abord, noeuds) ; carte du monde avec zones approximatives ; **jamais de taux de drop** (QuestieDB n'en a pas).
- **`Modules/CraftCooldowns.lua`** (295 l.) : widget HUD des crafts a long delai (transmutations, Mooncloth, Arcanite...) + alerte (toast, chat, son). Le delai n'est lisible que fenetre ouverte : lu alors, heure de fin sauvegardee par personnage ; tout craft vu avec delai >= `minHours` est suivi.
- **`Modules/ClassTrainer.lua`** : voir [[advisor/instructeur-de-classe]] (partage les donnees d'instructeurs).

Voir [[metiers/index]], [[metiers/routes-et-calcul]].
