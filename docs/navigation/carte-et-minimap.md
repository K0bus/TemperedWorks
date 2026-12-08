---
title: Navigation - trajet sur la carte et la minimap (NavMap)
type: note
tags:
- navigation
- carte
permalink: temperedworks/navigation/carte-et-minimap
---

# Trajet sur la carte du monde et la minimap

`UI/NavMap.lua` (244 l., ajoute en 1.97.0). Dessine la route : **points en marche** le long des etapes de marche (la courante part du joueur), **traits pleins** pour vols, bateaux, zeppelins, portails et foyer, une icone par etape, un marqueur sur les points a atteindre. Vit sur le **canevas** de la carte : suit zoom et deplacement. Redessine a chaque image (`M.Redraw`, appele par `N:Every(0.1)` via `M.Ensure`).
- Conversion : position monde (continent, x, y) -> position de carte via `C_Map.GetMapPosFromWorldPos` pour la carte affichee ; la partie d'un trait hors carte est coupee (`Nav.ClipSegment`) ; un trait dont une extremite n'est pas sur la carte est ignore. Points regulierement espaces et animes : `Nav.Dots`.
- **Piege (taint)** : la frame est creee **sans parent** puis placee sous le canevas, car l'interface manette de Forever accroche `CreateFrame` et reconstruit la liste de boutons de la carte dans le code de l'appelant quand le parent est la carte ouverte (ce qui souille la carte ; les frames de Polestar font de meme). Donc **aucun Button ni script souris** sur cette frame.
- Minimap : points de vous vers l'etape courante (`redrawMini`, option `miniRoute`) ; couleurs et epaisseur via les reglages Map ([[navigation/fleche-et-commandes]]).
- Diagnostic : `/tw nav map` (`M.Diagnose`).
- **Non verifie en jeu** (CHANGELOG 1.97.0) : la route sur la minimap, le cout du redessin a chaque image. Les etapes de marche sont des lignes droites (pas de pathfinding).
Voir [[navigation/index]], [[blizzard-api/pieges]].
