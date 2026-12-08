---
title: Axe - Qualite de vie (QoL)
type: note
tags:
- axe
- qol
permalink: temperedworks/axes/qol
---

# Qualite de vie

Petites aides qui evitent des clics ou des oublis. Tous optionnels.

| Module | Ce qu'il fait |
|---|---|
| Comfort (`Comfort.lua`) | vente des gris + reparation (banque de guilde d'abord), acceptation auto de quetes/invocations/resurrections, blocage de duels/invitations, messages d'erreur caches, zoom camera, destruction facile, etc. |
| Loot (`Loot.lua`, `LootFrame.lua`, `LootFeed.lua`, `LootProfit.lua`, `LootRoll.lua`) | butin rapide, fenetre compacte avec valeur, flux de gains, or/minute, fenetre de jets de groupe (donnees reelles `C_LootHistory`) |
| Bags (`Bags*.lua`) | sacs de remplacement, cache de banque de tous les personnages - [[modules/bags]] |
| Tonic (`Tonic.lua`) | deux boutons nourriture (gauche) / boisson (droite), meilleur objet en un clic |
| Pacing (`Pacing.lua`) | XP/heure, temps avant niveau, barre d'XP riche (XP des quetes terminees en segments verts) |
| RepBar (`RepBar.lua`) | barre de reputation suivie |
| Dungeon (`Dungeon.lua`) | XP, or et valeur par heure dans un donjon, resume en sortie |
| Quetes (`QuestList.lua`, `QuestProgress.lua`, `QuestArea.lua`, `QuestZone.lua`, `QuestTracker.lua`) | suivi par zone, fenetre de progression, adaptateur de journal de quetes |
| Navigation, Flight (`Navigation.lua`, `Flight.lua`) | itineraire multi-points - [[modules/navigation]] ; minuteur de vol |
| BagsExtra | bouton des objets "Utiliser" des quetes du journal |
| Gear, GearScore (`Gear.lua`, `GearScore.lua`) | ameliorations directes (sacs, recompenses de quete, vendeurs), compare avec Pawn si present |
| BuffReminder | rappel de buffs de classe/groupe |

Commandes utiles : `/tw bags`, `/tw bank [texte]`, `/tw session`, `/tw dungeon`, `/tw tonic`, `/tw gear`. Liste complete dans `TemperedWorks/README.md` (section Commands).
