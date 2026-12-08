---
title: TemperedWorks - vision et axes
type: note
tags:
- projet
- vision
permalink: temperedworks/projet/vision
---

# Vision et axes du projet

Addon WoW **Forever** (Interface 16001, client francais, enUS aussi supporte), version 1.137.2 au 2026-12-08 (~67 000 lignes Lua, 60 fichiers dans `Modules/`, dont 36 modules enregistres ; le reste = parties et aides).
Ambition (ROADMAP historique) : un addon tout-en-un qui remplace les gros addons (ElvUI, Bagnon, Details, WeakAuras...), autonome, integrations optionnelles en lecture seule. Public : l'auteur, puis des amis, puis CurseForge.

## Les axes (l'ordre n'est pas une priorite)
Les metiers etaient l'axe d'origine ; ils sont maintenant **secondaires**.
1. **Customisation de l'interface** - [[axes/interface]] : themes Forge/Acier, skin, barre d'infos, minimap, tooltips, chat, cadres d'unites, nameplates, barres de sort, auras, cooldowns, visibilite.
2. **Qualite de vie (QoL)** - [[axes/qol]] : butin, sacs, confort, nourriture, XP/pacing, suivi de quetes, navigation, vol.
3. **Conseiller / Advisor** - [[axes/advisor]] : fenetre a onglets (Accueil, Leveling, Equipement, Journal, Caisses, Guides...) qui decide et informe.
4. **Hotel des ventes + Auctionator** - [[axes/hotel-des-ventes]] : liste d'achats, "A vendre", vente rapide, barre de scan, infobulles de prix.
5. **Guides rediges, bases sur Questie** - [[axes/guides-questie]] : guide de leveling par zone, journal des donjons/raids, guides de metiers, pour garder des donnees a jour.
6. **Metiers (secondaire)** - [[axes/metiers]] : remplacement de la fenetre Blizzard, routes, recettes, liste d'achats, sources de recettes.

## Axes transverses (valides par l'utilisateur le 2026-12-08)
- **Fiabilite et diagnostic** (journal d'erreurs, mode sans echec, `/tw selftest`, manifeste d'API) : [[projet/infrastructure]].
- **Presets et premier lancement** (export/import d'une configuration) : [[projet/infrastructure]].
- **Outils hors jeu** (data-hub, extension navigateur, generateurs de donnees) : [[projet/outils-hors-jeu]].
- **Publication CurseForge** : [[projet/ROADMAP]] section "Avant CurseForge", [[projet/PUBLISHING]].

## Decisions
- Etat des **alts** (etat de chaque personnage, materiaux manquants) : valide, a ajouter a l'axe Conseiller ([[axes/advisor]]). Non commence.
- Modules prioritaires a documenter : Gear, InfoBar, Chat, Visibility, Nameplates, LootRoll (fait : `modules/*.md`).

## Questions ouvertes
- Produit CASC du data-hub : **resolu** (2026-12-08) - le client installe (`_forever_`) est le produit **`wowf`**, version **1.60.1.71309** (`.build.info`, confirme par `/tw apiscan` : build 71309, interface 16001, et par la branche `forever` de wow-ui-source). Le defaut `wow_classic_beta` du data-hub (1.60.1.71091) est un **autre produit, plus ancien** : changer le defaut vers `wowf` est a decider ([[projet/outils-hors-jeu]]).

Voir aussi : [[projet/architecture]], [[projet/conventions]], [[projet/integrations]], [[blizzard-api/index]].
