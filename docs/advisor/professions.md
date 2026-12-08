---
title: Advisor - onglet Professions
type: note
tags:
- advisor
- metiers
permalink: temperedworks/advisor/professions
---

# Onglet Professions

`UI/ProfsView.lua` (263 l.) : guide des douze metiers dans la fenetre Advisor. Choisir un metier puis trois sous-onglets : **Overview** (ou vous en etes : skill, rang, les rangs, la route en bref, bon a savoir), **Route** (tranche par tranche : crafts avec materiaux pour les metiers de fabrication, ou zones et quoi collecter pour les metiers de collecte ; la tranche de votre skill est allumee ; la liste d'achats clot la page), **Tips** (astuces + FAQ depliable).
- Faits : `Data/ProfRoutes.lua` (routes de craft, "destine a rejoindre la fenetre du metier plus tard"), textes : `Data/ProfGuides.lua`.
- Rattache a l'axe secondaire : [[metiers/guides-de-metier]] pour le guide pas a pas (`Modules/ProfGuide.lua`) et la collecte. Voir [[advisor/index]].
