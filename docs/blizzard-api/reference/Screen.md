---
title: Ref API - Screen
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Screen` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetDefaultScale() -> scale`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, CharacterSelectNavBar)
- Retours : scale: number

### `GetPhysicalScreenSize() -> sizeX, sizeY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (SimpleCheckout, SharedXML, UIParentUtil)
- Retours : sizeX: number; sizeY: number

### `GetScreenDPIScale() -> scale`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SimpleCheckout)
- Retours : scale: number

### `GetScreenHeight() -> height`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 16 appels (SharedXML, UIParentPanelManager, CharacterCreate)
- Retours : height: number

### `GetScreenWidth() -> width`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 23 appels (SharedXML, ChatFrameBase, UIPanels_Game)
- Retours : width: number

