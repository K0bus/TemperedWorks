---
title: Module - Gear (ameliorations d'equipement)
type: note
tags:
- module
- qol
- advisor
- equipement
permalink: temperedworks/modules/gear
---

# Module Gear

`Modules/Gear.lua` (1371 l., le plus gros fichier, **a decouper quand on le touche** - ROADMAP), `GearScore.lua` (86 l., moteur de comparaison sans UI), `UI/GearView.lua`, `UI/EquipmentView.lua`, donnees `Data/Equipment*.lua`.

- Ne montre que les **ameliorations directes** (sacs, recompenses de quete, vendeurs, journal de quetes) ; les pieces portees en retard (N niveaux, defaut 8 ; emplacements vides des le niveau 10) sont seulement listees dans la fenetre Gear et `/tw gear list`.
- Score de stats selon le focus de jeu (poids approximatifs a regler, `/tw gear stats`) ; integration **Pawn** (echelles) quand present.
- Multi-spe (1.171.0) : le jugement passe par `G:Judge(groupe)` du module Specs (focus + echelles par groupe de talents, principale JcE/JcJ), voir [[projet/multi-spe]].
- Fenetre Gear (`/tw gear`) : onglets Emplacements, Quetes (recompenses meilleures, pretes a rendre d'abord), Donjons (liste triee, gain par echelle Pawn). Fenetre de quete : chaque recompense recoit son gain ; "Best choice" ou "Best sale" (prix marchand) sinon. Gain >999 % = infini dore, Ctrl pour la vraie valeur (borne 9999 %).
- Alimente le Conseiller (decision *sell*) : [[axes/advisor]]. Axe : [[axes/qol]].
