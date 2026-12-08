---
title: Ref API - C_VignetteInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Vignette` (namespace `C_VignetteInfo`) : 6 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_VignetteInfo.FindBestUniqueVignette(vignetteGUIDs) -> bestUniqueVignetteIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : vignetteGUIDs: table<WOWGUID>
- Retours : bestUniqueVignetteIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VignetteInfo.GetHealthPercent(vignetteGUID) -> healthPct`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : vignetteGUID: WOWGUID
- Retours : healthPct: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VignetteInfo.GetRecommendedGroupSize(vignetteGUID) -> minGroupSize, maxGroupSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : vignetteGUID: WOWGUID
- Retours : minGroupSize: number; maxGroupSize: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_VignetteInfo.GetVignetteInfo(vignetteGUID) -> vignetteInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : vignetteGUID: WOWGUID
- Retours : vignetteInfo: VignetteInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VignetteInfo.GetVignettePosition(vignetteGUID, uiMapID) -> vignettePosition, vignetteFacing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders)
- Arguments : vignetteGUID: WOWGUID; uiMapID: number
- Retours : vignettePosition: vector2; vignetteFacing: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_VignetteInfo.GetVignettes() -> vignetteGUIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : vignetteGUIDs: table<WOWGUID>

## Evenements

### `VIGNETTE_MINIMAP_UPDATED`
- Arguments : vignetteGUID: WOWGUID; onMinimap: bool
- Restrictions : UniqueEvent

### `VIGNETTES_UPDATED`
- Arguments : aucun documente

## Types

### `VignetteInfo` (Structure)
- Champs : vignetteGUID: WOWGUID; objectGUID: WOWGUID; name: cstring; isDead: bool; onWorldMap: bool; zoneInfiniteAOI: bool; onMinimap: bool; isUnique: bool; inFogOfWar: bool; atlasName: textureAtlas; hasTooltip: bool; vignetteID: number; type: VignetteType; rewardQuestID: number; tooltipWidgetSet: number?; iconWidgetSet: number?; addPaddingAboveTooltipWidgets: bool?; mapPin: UIMapPinInfo?; objectiveType: VignetteObjectiveType?

