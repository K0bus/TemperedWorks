---
title: Module - Nameplates
type: note
tags:
- module
- interface
- combat
permalink: temperedworks/modules/nameplates
---

# Module Nameplates

`Modules/Nameplates.lua` (954 l.). Barre de vie propre (couleur jeu/classe/perso, couleur de menace, remplissage fluide), puissance, nom, niveau, texte de vie, barre d'incantation, surbrillance de cible, **vos DoT et controles** avec minuteurs, pour ennemis / allies / familiers / PNJ. Page Editeur avec une plaque simulee (`N.Preview`, meme code de style que les vraies plaques).
- La plaque du jeu reste (elle porte le clic et la position) ; seule son illustration est rendue invisible.
- **Secret values** : vie, nom, classe, menace peuvent etre secrets -> uniquement vers barres et textes, chaque lecture sous `pcall` ([[blizzard-api/auth-et-limites]]). Puissance max secrete : mode "seulement avec une ressource" masque fond et cadre si illisible (1.54.1).
- Auras d'autres unites illisibles en combat/instance : on deplace le `UnitFrame.AurasFrame` du jeu sur notre plaque (option "Use the game's aura frames"). Sondes : `/tw plates`.
- Plaques de cibles "tapped" : voir CHANGELOG 1.54.0 (`UnitIsTapDenied` non verifie).
- Axe : [[axes/interface]].
