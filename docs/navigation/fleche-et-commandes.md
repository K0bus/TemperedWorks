---
title: Navigation - fleche, etapes, commandes, reglages
type: note
tags:
- navigation
- ui
- commandes
permalink: temperedworks/navigation/fleche-et-commandes
---

# Fleche, etapes, commandes et reglages

## Widget (HUD, deplacable en Edit Mode)
Fleche tournee (`N:SpinArrow`, `Nav.Bearing`/`Nav.Smooth` avec `GetPlayerFacing`), titre de l'etape ("Walk to X", "Fly to X", "Hearthstone to X", "Take the portal to X", "Cross to X"), distance et ETA (`Step i/n · yd · ~m:ss`). `N:Every(0.1)` : `N:Tick` guide, `NavMap.Ensure` ; en Edit Mode un exemple factice est montre. Une etape = distance jusqu'a `arrival` yards (defaut 25).
Pour une etape sur un autre continent ou sans position, la distance est inconnue (`N:StepDistance`).

## Commandes `/tw nav`
`go [fixed|back]` (calcule et lance : `fixed` = garder l'ordre des points, `back` = revenir au depart), `stop`, `next` (etape suivante), `status` (etape, distance, orientation, positions monde/carte), `map` (pourquoi la route est ou n'est pas sur la carte), `here` (imprime `{ map, x, y }`), `nodes` (noeuds de vol du jeu et ceux connus du personnage ; ouvrir la carte d'un maitre de vol pour en apprendre).

## Reglages (groupes Navigation / Widget / Map / Flight timer)
`arrival` 5-100 yd ; `detour` 100-200 % ; `reverse` (si la fleche tourne a l'envers) ; `background`, `panelOpacity`, `arrowSize` 24-96 ; `themeColors` + `arrowColor`, `titleColor`, `textColor` ; `mapRoute`, `miniRoute`, `lineWidth` 1-8, couleurs `walkColor`, `flyColor`, `rideColor` (bateaux/zeppelins), `magicColor` (portails/foyer) ; `flight`, `width`. Donnees par personnage : `charDefaults.known` (noeuds de vol decouverts).

## Module separe : TomTomSkin (`Modules/TomTomSkin.lua`, 230 l., categorie world, desactive, necessite TomTom)
Habille la fleche de TomTom sans toucher a son fonctionnement : sa feuille de sprites 9 x 12 (cellules 56 x 42 sur une texture de 512 px, 108 orientations) est cachee (**alpha 0, jamais Hide()**) et remplacee par une fleche tournee ; panneau TemperedWorks derriere ; textes titre/distance/ETA restyles ; l'orientation est relue depuis les coordonnees de texture que TomTom pose a chaque image (aucune fonction TomTom appelee) ; tout est restaure a la desactivation. Non verifie en jeu : le sens de rotation (sinon "Reverse the rotation"), la disposition des coordonnees de texture de TomTom.

## Autres points d'entree vers TomTom
Journal : Maj+clic sur une quete envoie le lieu a TomTom (waypoint natif sans lui) - v1.96.2, non verifie ([[modules/journal]]). Guide de metier : waypoint vers le PNJ le plus proche ([[metiers/guides-de-metier]]).
Voir [[navigation/index]].
