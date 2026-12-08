---
title: Module - LootRoll (jets de groupe)
type: note
tags:
- module
- qol
- loot
permalink: temperedworks/modules/lootroll
---

# Module LootRoll

`Modules/LootRoll.lua` (938 l.), partie du groupe Loot (`Loot.lua`, `LootFrame.lua`, `LootFeed.lua`, `LootProfit.lua`). Fenetre sans bordure remplacant les fenetres de jet du jeu : une carte par objet, Besoin / Cupidite / Desenchantement / Passer (Transmo est un choix a part), qui a jete quoi et son score, un de qui roule pour votre jet, gagnant anime.
- **Sources** : `C_LootHistory` (`GetAllEncounterInfos`, `GetSortedDropsForEncounter` : `rollInfos` nom/classe/etat/jet, `winner`, `allPassed`) quand le client l'a - les anciens appels par objet/joueur n'existent plus - et **toujours** les lignes de chat de jet, parsees a partir des GlobalStrings du client (toute langue). Voir [[blizzard-api/pieges]] (v1.28.0).
- Axe : [[axes/qol]].
