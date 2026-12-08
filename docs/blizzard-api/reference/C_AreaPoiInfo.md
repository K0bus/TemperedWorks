---
title: Ref API - C_AreaPoiInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AreaPoiInfo` (namespace `C_AreaPoiInfo`) : 8 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AreaPoiInfo.GetAreaPOIForMap(uiMapID) -> areaPoiIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : areaPoiIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetAreaPOIInfo(uiMapID, areaPoiID) -> poiInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (SharedMapDataProviders, UIPanels_Game)
- Arguments : uiMapID: number?; areaPoiID: number
- Retours : poiInfo: AreaPOIInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetAreaPOISecondsLeft(areaPoiID) -> secondsLeft`
- Statut : **verifie en jeu : present**
- Role : Returns the number of seconds until the POI expires.
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders, FrameXMLUtil)
- Arguments : areaPoiID: number
- Retours : secondsLeft: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetDelvesForMap(uiMapID) -> areaPoiIDs`
- Statut : **verifie en jeu : present**
- Role : Returns all area POIInfos flagged as delves for the given map.
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : areaPoiIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetDragonridingRacesForMap(uiMapID) -> areaPoiIDs`
- Statut : **verifie en jeu : present**
- Role : Returns all area POIInfos flagged as dragonriding races for the given map.
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : areaPoiIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetEventsForMap(uiMapID) -> areaPoiIDs`
- Statut : **verifie en jeu : present**
- Role : Returns all area POIInfos flagged as events for the given map.
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : areaPoiIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.GetQuestHubsForMap(uiMapID) -> areaPoiIDs`
- Statut : **verifie en jeu : present**
- Role : Returns all area POIInfos flagged as quest hubs for the given map.
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : areaPoiIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AreaPoiInfo.IsAreaPOITimed(areaPoiID) -> isTimed, hideTimerInTooltip`
- Statut : **verifie en jeu : present**
- Role : This statically determines if the POI is timed, GetAreaPOITimeLeft retrieves the value from the server and may return nothing for long intervals
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : areaPoiID: number
- Retours : isTimed: bool; hideTimerInTooltip: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `AREA_POIS_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `AreaPOIInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; description: cstring?; linkedUiMapID: number?; textureIndex: number?; tooltipWidgetSet: number?; iconWidgetSet: number?; atlasName: string?; uiTextureKit: textureKit?; shouldGlow: bool; factionID: number?; isPrimaryMapForPOI: bool; isAlwaysOnFlightmap: bool; addPaddingAboveTooltipWidgets: bool?; highlightWorldQuestsOnHover: bool; highlightVignettesOnHover: bool; isCurrentEvent: bool; isSuppressible: bool; isLocked: bool = False

