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

## Parties de donjon dans l'onglet Equipement
- Upgrade > Dungeons : une ligne par partie pour les donjons a plusieurs entrees (ex. "Stratholme (cote mort-vivant)", "Pic Rochenoire inferieur/superieur") ; la ligne de detail d'une piece ajoute la partie apres le boss. Voir [[modules/gear]].
- Guide > Set 0.5 : les libelles de partie viennent de `CW.Dungeons.Label` (champs `inst` + `part`/`partKey` dans `Data/EquipmentText.lua`, le texte `dungeon`/`where` reste en repli). Stratholme : porte principale = cote **vivant/ecarlate** (`LIVE`, Jarien et Sothos, Balnazzar), porte de service = cote **mort-vivant** (`UNDEAD`, Rivendare).
- `Data/Leveling.lua` : lignes `lbrs` (229/LBRS), `sm` (189, tout le Monastere), `mara` (349), `endgame` (agregat 429/289/329/229) portent `inst`/`insts`, sans effet d'affichage pour l'instant.
- Sources de recettes : `Craft/Sources.lua` `S.DungeonPart(e)` et `S.Describe` affichent la partie (par id de creature, sinon zone + nom du boss). `Data/RecipeSources.lua` (genere) ne contient que `zone = "Stratholme"` etc. : le generateur du data-hub devrait emettre `id` du boss pour les sources de donjon multi-entrees (sans id ni boss connu de `CW.Dungeons`, la partie reste inconnue).
