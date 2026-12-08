---
title: Module - InfoBar (barre d'infos)
type: note
tags:
- module
- interface
permalink: temperedworks/modules/infobar
---

# Module InfoBar

`Modules/InfoBar.lua` (1361 l.). Barre pleine largeur en haut ou en bas, faite de **blocs** places a gauche / centre / droite (ou masques) et ordonnes dans les reglages.
- Blocs : micro-menu en icones (personnage, metiers, grimoire, talents avec lueur si points non depenses, Heritage, journal de quetes, guilde, recherche de groupe, collections, boutique, menu du jeu), metiers, argent, horloge, durabilite d'armure, courrier, systeme (FPS, latence, memoire d'addons). Les clics sont des macros `/click` securisees (fenetres du jeu non souillees).
- Peut retirer le micro-menu et la barre de sacs de Blizzard. `/tw infobar` liste les cadres Blizzard presents sur ce client.
- **Ajouter un bloc** : `CW.InfoBar.RegisterBlock(id, { title, zone, order, events, tick, build(parent) -> frame, update(frame) })` *avant* l'enregistrement du module (les options de placement sont generees a partir des blocs).
- Desactive par defaut. Axe : [[axes/interface]]. Fichier > 900 l. : dette connue ([[projet/ROADMAP]]).
