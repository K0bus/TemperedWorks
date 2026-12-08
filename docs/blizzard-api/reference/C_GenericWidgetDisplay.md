---
title: Ref API - C_GenericWidgetDisplay
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GenericWidgetDisplay` (namespace `C_GenericWidgetDisplay`) : 2 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GenericWidgetDisplay.Acknowledge()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedWidgetFrames)

### `C_GenericWidgetDisplay.Close()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedWidgetFrames)

## Evenements

### `GENERIC_WIDGET_DISPLAY_SHOW`
- Arguments : info: GenericWidgetDisplayFrameInfo

## Types

### `GenericWidgetDisplayFrameInfo` (Structure)
- Champs : uiWidgetSetID: number?; uiTextureKit: textureKit?; title: string?; frameWidth: number; frameHeight: number; extraButtonText: string?; closeButtonText: string?

