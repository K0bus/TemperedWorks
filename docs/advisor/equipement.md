---
title: Advisor - onglet Equipment (Recap, Upgrade, Guide Set 0.5)
type: note
tags:
- advisor
- equipement
- gear
permalink: temperedworks/advisor/equipement
---

# Onglet Equipment

`UI/EquipmentView.lua` (435 l.) : arbre de menu a gauche, page a droite.
- **Recap** (`UI/RecapView.lua`, 232 l., module Gear) : votre personnage en 3D avec chaque piece portee autour (pastille : vert = amelioration en sac, orange = en retard, rouge = vide) ; a droite le focus, ameliorations en sacs, pieces en retard/vides, recompenses de quete, progression Tier 0.5 ; clic sur une piece = ce qui va dans cet emplacement.
- **Upgrade** (`UI/GearView.lua`, 392 l.) : **Quests** (quetes du journal dont les recompenses battent votre equipement) et **Dungeons** (quelles pieces tombent ou).
- **Guide > Set 0.5** : la quete de Tier 0.5 (Dungeon Set 2), sous-onglets Quest chain (29 etapes en trois parties, allumees par votre journal : fait / suivant), Materials (ce que demande la chaine vs vos sacs), Rewards (pieces de votre classe, bonus de set), Tips (astuces, inconnues, FAQ).
- Faits : `Data/Equipment.lua` (98 l. : `steps[i] = {n, part, q = ids de quete (un seul suffit : Forever a renumerote)...}`, `materials`, `classes[TOKEN]`) ; textes : `Data/EquipmentText.lua`.
- Moteur : `Modules/Gear.lua` + `GearScore.lua` (poids de stats par focus, classes/emplacements, score) - [[modules/gear]] ; compare avec **Pawn** si present.

Voir [[advisor/index]].
