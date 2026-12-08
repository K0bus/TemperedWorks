---
title: Ref API - C_MapExplorationInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MapExplorationInfo` (namespace `C_MapExplorationInfo`) : 2 fonctions, 1 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MapExplorationInfo.GetExploredAreaIDsAtPosition(uiMapID, normalizedPosition) -> areaID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : uiMapID: number; normalizedPosition: vector2
- Retours : areaID: table<number>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MapExplorationInfo.GetExploredMapTextures(uiMapID) -> overlayInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : overlayInfo: table<UiMapExplorationInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `MAP_EXPLORATION_UPDATED`
- Arguments : aucun documente

## Types

### `UiMapExplorationHitRect` (Structure)
- Champs : top: number; bottom: number; left: number; right: number

### `UiMapExplorationInfo` (Structure)
- Champs : textureWidth: number; textureHeight: number; offsetX: number; offsetY: number; isShownByMouseOver: bool; isDrawOnTopLayer: bool; fileDataIDs: table<number>; hitRect: UiMapExplorationHitRect

