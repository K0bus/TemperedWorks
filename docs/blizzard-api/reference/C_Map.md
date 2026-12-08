---
title: Ref API - C_Map
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MapUI` (namespace `C_Map`) : 40 fonctions, 7 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Map.CanSetUserWaypointOnMap(uiMapID) -> canSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (WorldMap, SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : canSet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.ClearUserWaypoint()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (WorldMap, SharedMapDataProviders, PlunderstormPrematchUI)

### `C_Map.CloseWorldMapInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)

### `C_Map.GetAreaInfo(areaID) -> name`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : areaID: number
- Retours : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetBestMapForUnit(unitToken) -> uiMapID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Only works for the player and party members.
- Usage dans l'UI Blizzard : 14 appels (PTRFeedback, WorldMap, Minimap)
- Arguments : unitToken: UnitToken
- Retours : uiMapID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetBountySetMaps(bountySetID) -> mapIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : bountySetID: number
- Retours : mapIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetFallbackWorldMapID() -> uiMapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, GroupFinder_VanillaStyle)
- Retours : uiMapID: number

### `C_Map.GetMapArtBackgroundAtlas(uiMapID) -> atlasName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MapCanvas)
- Arguments : uiMapID: number
- Retours : atlasName: textureAtlas
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapArtHelpTextPosition(uiMapID) -> position`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : position: MapCanvasPosition
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapArtID(uiMapID) -> uiMapArtID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MapCanvas)
- Arguments : uiMapID: number
- Retours : uiMapArtID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapArtLayerTextures(uiMapID, layerIndex) -> textures`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MapCanvas)
- Arguments : uiMapID: number; layerIndex: luaIndex
- Retours : textures: table<fileID>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapArtLayers(uiMapID) -> layerInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (MapCanvas, SharedMapDataProviders, HybridMinimap)
- Arguments : uiMapID: number
- Retours : layerInfo: table<UiMapLayerInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapArtZoneTextPosition(uiMapID) -> position`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : position: MapCanvasPosition
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapBannersForMap(uiMapID) -> mapBanners`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : mapBanners: table<MapBannerInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapChildrenInfo(uiMapID, mapType, allDescendants) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GroupFinder_VanillaStyle, WorldMap, SharedMapDataProviders)
- Arguments : uiMapID: number; mapType: UIMapType?; allDescendants: bool?
- Retours : info: table<UiMapDetails>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapDisplayInfo(uiMapID) -> hideIcons`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : hideIcons: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapGroupID(uiMapID) -> uiMapGroupID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap)
- Arguments : uiMapID: number
- Retours : uiMapGroupID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapGroupMembersInfo(uiMapGroupID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap)
- Arguments : uiMapGroupID: number
- Retours : info: table<UiMapGroupMemberInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapHighlightInfoAtPosition(uiMapID, x, y) -> fileDataID, atlasID, texturePercentageX, texturePercentageY, textureX, textureY, scrollChildX, scrollChildY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number; x: number; y: number
- Retours : fileDataID: fileID; atlasID: textureAtlas; texturePercentageX: number; texturePercentageY: number; textureX: number; textureY: number; scrollChildX: number; scrollChildY: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapHighlightPulseInfo(uiMapID) -> fileDataID, atlasID, texturePercentageX, texturePercentageY, textureX, textureY, scrollChildX, scrollChildY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : fileDataID: fileID; atlasID: textureAtlas; texturePercentageX: number; texturePercentageY: number; textureX: number; textureY: number; scrollChildX: number; scrollChildY: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapInfo(uiMapID) -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 28 appels (SharedMapDataProviders, FrameXMLUtil, WorldMap)
- Arguments : uiMapID: number
- Retours : info: UiMapDetails
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapInfoAtPosition(uiMapID, x, y, ignoreZoneMapPositionData) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (MapCanvas, AdventureMap, FlightMap)
- Arguments : uiMapID: number; x: number; y: number; ignoreZoneMapPositionData: bool?
- Retours : info: UiMapDetails
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapLevels(uiMapID) -> playerMinLevel, playerMaxLevel, petMinLevel, petMaxLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : playerMinLevel: number; playerMaxLevel: number; petMinLevel: number; petMaxLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapLinksForMap(uiMapID) -> mapLinks`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : mapLinks: table<MapLinkInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapPosFromWorldPos(continentID, worldPosition, overrideUiMapID) -> uiMapID, mapPosition`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : continentID: number; worldPosition: vector2; overrideUiMapID: number?
- Retours : uiMapID: number; mapPosition: vector2
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapRectOnMap(uiMapID, topUiMapID) -> minX, maxX, minY, maxY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders, AdventureMap, FrameXMLUtil)
- Arguments : uiMapID: number; topUiMapID: number
- Retours : minX: number; maxX: number; minY: number; maxY: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetMapWorldSize(uiMapID) -> width, height`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns the size in yards of the area represented by the map.
- Usage dans l'UI Blizzard : 1 appels (HybridMinimap)
- Arguments : uiMapID: number
- Retours : width: number; height: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetPlayerMapPosition(uiMapID, unitToken) -> position`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Only works for the player and party members.
- Usage dans l'UI Blizzard : 6 appels (WorldMap, PTRFeedback, HybridMinimap)
- Arguments : uiMapID: number; unitToken: UnitToken
- Retours : position: vector2?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.GetUserWaypoint() -> point`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (WorldMap, SharedMapDataProviders)
- Retours : point: UiMapPoint
- Restrictions : MayReturnNothing

### `C_Map.GetUserWaypointFromHyperlink(hyperlink) -> point`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : hyperlink: string
- Retours : point: UiMapPoint
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetUserWaypointHyperlink() -> hyperlink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, WorldMap, SharedMapDataProviders)
- Retours : hyperlink: string
- Restrictions : MayReturnNothing

### `C_Map.GetUserWaypointPositionForMap(uiMapID) -> mapPosition`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap, SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : mapPosition: vector2
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.GetWorldPosFromMapPos(uiMapID, mapPosition) -> continentID, worldPosition`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : uiMapID: number; mapPosition: vector2
- Retours : continentID: number; worldPosition: vector2
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Map.HasUserWaypoint() -> hasUserWaypoint`
- Statut : **verifie en jeu : present**
- Retours : hasUserWaypoint: bool

### `C_Map.IsCityMap(uiMapID) -> isCityMap`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : isCityMap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.IsMapValidForNavBarDropdown(uiMapID) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (WorldMap, GroupFinder_VanillaStyle)
- Arguments : uiMapID: number
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.MapHasArt(uiMapID) -> hasArt`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : uiMapID: number
- Retours : hasArt: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.OpenWorldMap(uiMapID)`
- Statut : **verifie en jeu : present**
- Arguments : uiMapID: number?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Map.RequestPreloadMap(uiMapID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : uiMapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Map.SetUserWaypoint(point) -> wasSet`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (SharedMapDataProviders, WorldMap, PlunderstormPrematchUI)
- Arguments : point: UiMapPoint
- Retours : wasSet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `NEW_WMO_CHUNK`
- Arguments : aucun documente

### `PLAYER_MAP_CHANGED`
- Arguments : oldMapID: number; newMapID: number

### `USER_WAYPOINT_UPDATED`
- Arguments : aucun documente

### `WORLD_MAP_OPEN`
- Arguments : uiMapID: number?

### `ZONE_CHANGED`
- Arguments : aucun documente

### `ZONE_CHANGED_INDOORS`
- Arguments : aucun documente

### `ZONE_CHANGED_NEW_AREA`
- Arguments : aucun documente

## Types

### `MapBannerInfo` (Structure)
- Champs : areaPoiID: number; name: cstring; atlasName: string; uiTextureKit: textureKit?

### `MapLinkInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; atlasName: string; linkedUiMapID: number

### `UiMapDetails` (Structure)
- Champs : mapID: number; name: cstring; mapType: UIMapType; parentMapID: number; flags: UIMapFlag

### `UiMapGroupMemberInfo` (Structure)
- Champs : mapID: number; relativeHeightIndex: number; name: cstring

### `UiMapHighlightInfo` (Structure)
- Champs : fileDataID: fileID; atlasID: textureAtlas; texturePercentageX: number; texturePercentageY: number; textureX: number; textureY: number; scrollChildX: number; scrollChildY: number

### `UiMapLayerInfo` (Structure)
- Champs : layerWidth: number; layerHeight: number; tileWidth: number; tileHeight: number; minScale: number; maxScale: number; additionalZoomSteps: number

