---
title: Module - Journal (donjons et raids)
type: note
tags:
- module
- journal
- advisor
permalink: temperedworks/modules/journal
---

# Module Journal

`Modules/Journal.lua` (919 l.), `JournalBosses.lua`, `JournalLegacy.lua`, `UI/JournalView.lua`, `UI/JournalPages.lua`. Commandes : `/tw journal`, `/tj`.

- Onglet **Journal** de la fenetre Advisor : instances (Donjons/Raids, recherche), boss, butin, quetes. Noms francais sur client francais.
- Donnees dans l'addon **load-on-demand `TemperedWorks_Journal`** (genere par `Tools/build_journal.py` a partir de wago.tools `DungeonEncounter` et `Map`, + `--loot` JSON de l'extension ; aucune memoire tant que la fenetre n'est pas ouverte). Le client n'a pas de tables de journal : le butin vient de l'extension navigateur.
- Boss de raid marques tues d'apres les verrous sauvegardes (les donjons n'en ont pas). Bannieres des donjons (`Tools/build_banners.py`, 23 donjons, les plus recents sans image, raids sans).
- `JournalLegacy` : pages Accueil et Guides (defi Heritage "Spelunker", donjons/raids termines, attunement Onyxia). Le lecteur Heritage est "une supposition de l'API des hauts faits" - non verifie en jeu (CHANGELOG 1.134.0).
- Voir [[axes/advisor]], [[axes/guides-questie]].
