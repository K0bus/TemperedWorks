---
title: Bags - bouton Extra (objets de quete)
type: note
tags:
- bags
- quete
- extra
permalink: temperedworks/bags/bouton-extra
---

# Bouton Extra (`Modules/BagsExtra.lua`)

Les objets des quetes du journal qui ont un effet "Utiliser" (les objets speciaux du journal) et les objets qui **lancent une quete** recoivent un grand bouton, deplacable (`/tw hud`), visible **seulement quand ils sont utilisables** : la cible est a portee de l'objet (`hasRange`/`itemUsable`/`spellUsable`), ou vous etes dans la **zone de la quete** (la zone bleue de la minimap, avec la marge du suivi de quetes ; option `extraArea`), ou a defaut dans sa zone (`inZone`). Quetes terminees et objets que le journal ne liste pas : jamais montres.
- Logique : `Bags.ExtraCheck(e, map)`, `Bags.ExtraItems()` (scan des conteneurs, objets listes **une fois**, tries zone proche d'abord puis zone puis "starters" en dernier), `Bags.RefreshExtra()`, `build()` pour le bouton.
- Options : `extraButton`, `extraArea`, `extraStarter` (afficher les starters tant qu'utilisables et la quete pas faite), `extraWatched` (suivies seulement), `extraSkipTracked` (cacher ce que le suivi de quetes montre deja).
- Historique : 1.98.2 filtre aux seuls objets d'une quete du journal (tout objet de quete avec effet n'apparait plus partout) ; correction d'un oubli apres le premier emplacement vide ; **perf** : l'ancien rescan toutes les 0,7 s generait du garbage (mesure `/tw prof`, 1.32.2) - verifier le cout si on touche la boucle.
- Non verifie en jeu (CHANGELOG 1.98.2).
Voir [[bags/index]], [[modules/journal]] (quetes), [[axes/qol]].
