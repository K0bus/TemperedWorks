---
title: Module - Visibility
type: note
tags:
- module
- interface
permalink: temperedworks/modules/visibility
---

# Module Visibility

`Modules/Visibility.lua` (1082 l.). Fait fondre des elements (cadres du jeu, widgets TemperedWorks, panneaux du Skin, cadres nommes d'autres addons) selon la situation.
- **Regle** = conditions (chacune : doit etre vraie / fausse / ignoree ; toutes ou une) + elements + opacite active/inactive + duree du fondu + revelation au survol. Le **premier** regle active de la liste qui tient un element gagne. Conditions : combat, cible ennemie/amie/morte, focus, repos, feu de camp (aura 7353), monte, vol, nage, mouvement, groupe/raid/instance, PvP, mort, vie/mana basses, familier, incantation, AFK.
- **Seule l'opacite change** (jamais Hide/Show) : permis sur cadres securises en combat, scripts et raccourcis intacts ; un element estompe reste cliquable ; tout est restaure a la desactivation.
- Nouvelle condition : `CW.Visibility.RegisterCondition(id, { title, test })` avant la construction de la page. Commandes : `/tw vis add|remove|report`.
- Axe : [[axes/interface]].
