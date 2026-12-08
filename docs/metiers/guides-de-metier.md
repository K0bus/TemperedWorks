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

## Decision (2026-12-08) : pas de recolte, tout s'achete
Pour le guide de metier on considere que le joueur **ne recolte pas** : tout materiau qui n'est pas vendu par un PNJ s'achete a l'hotel des ventes (plus de pas `GATHER` vers des objets du monde dans le guide ; le guide de collecte reste dans l'onglet Advisor). A faire : `reagentSource` du guide renvoie un achat HV pour ces materiaux et un achat marchand seulement si le marchand est au moins aussi cher/moins cher que la HV. Constat sur le guide 1.146.0 (capture) : 108 etapes pour la couture, "Acheter 438 x Bobine de fil grossier" en une fois, etape "Pas encore confirmee" (donnees de confiance basse).

## Carte cliquable (1.147.0)
La carte du guide (`Modules/ProfGuide.lua`) est un bouton securise (`box.act`) : `PG.Action(step, ctx)` (pur, teste) choisit l'action selon ce qui est ouvert (`M.open` : HV, marchand, instructeur, fenetre du metier), `M:Click` l'execute (craft via `CW.Recipes.Craft`, achat HV via `AuctionList.Buy`, `BuyMerchantItem`, `BuyTrainerService`, `C_Container.UseContainerItem`), `M:Plan`/`M:ApplyAction` posent la macro securisee hors combat (`/cast <metier>` pour ouvrir la fenetre, `/targetexact <PNJ>` quand le PNJ est a moins de `NEAR` % de la carte). Reference de comportement : l'assistant de Crafter's Journal (clic = l'action de la ligne ; PNJ proche = selection). Pas d'ouverture de la HV ou du marchand : l'API n'a pas `InteractUnit`.
Achats HV : `reagentSource` renvoie un pas `BUY` avec `ah = true` ; marchand seulement si la HV n'est pas au moins 10 % moins chere (`PG.VENDOR_EDGE`).
