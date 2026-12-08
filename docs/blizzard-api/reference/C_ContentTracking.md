---
title: Ref API - C_ContentTracking
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ContentTracking` (namespace `C_ContentTracking`) : 18 fonctions, 5 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ContentTracking.GetBestMapForTrackable(trackableType, trackableID, ignoreWaypoint) -> result, mapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, ContentTracking)
- Arguments : trackableType: ContentTrackingType; trackableID: number; ignoreWaypoint: bool = False
- Retours : result: ContentTrackingResult; mapID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetCollectableSourceTrackingEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ContentTracking)
- Retours : isEnabled: bool

### `C_ContentTracking.GetCollectableSourceTypes() -> collectableSourceTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ContentTracking, SharedMapDataProviders, ObjectiveTracker)
- Retours : collectableSourceTypes: table<ContentTrackingType>

### `C_ContentTracking.GetCurrentTrackingTarget(type, id) -> targetType, targetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ContentTracking, ObjectiveTracker)
- Arguments : type: ContentTrackingType; id: number
- Retours : targetType: ContentTrackingTargetType; targetID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetEncounterTrackingInfo(journalEncounterID) -> trackingInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ContentTracking)
- Arguments : journalEncounterID: number
- Retours : trackingInfo: EncounterTrackingInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetNextWaypointForTrackable(trackableType, trackableID, uiMapID) -> result, mapInfo`
- Statut : **verifie en jeu : present**
- Arguments : trackableType: ContentTrackingType; trackableID: number; uiMapID: number
- Retours : result: ContentTrackingResult; mapInfo: ContentTrackingMapInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetObjectiveText(targetType, targetID, includeHyperlinks) -> objectiveText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders, ObjectiveTracker)
- Arguments : targetType: ContentTrackingTargetType; targetID: number; includeHyperlinks: bool = True
- Retours : objectiveText: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetTitle(trackableType, trackableID) -> title`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders, ObjectiveTracker)
- Arguments : trackableType: ContentTrackingType; trackableID: number
- Retours : title: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetTrackablesOnMap(trackableType, uiMapID) -> result, trackableMapInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : trackableType: ContentTrackingType; uiMapID: number
- Retours : result: ContentTrackingResult; trackableMapInfos: table<ContentTrackingMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetTrackedIDs(trackableType) -> entryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ObjectiveTracker, ContentTracking, AchievementUI)
- Arguments : trackableType: ContentTrackingType
- Retours : entryIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetVendorTrackingInfo(collectableEntryID) -> vendorTrackingInfo`
- Statut : **verifie en jeu : present**
- Arguments : collectableEntryID: number
- Retours : vendorTrackingInfo: VendorTrackingInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.GetWaypointText(trackableType, trackableID) -> waypointText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : trackableType: ContentTrackingType; trackableID: number
- Retours : waypointText: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.IsNavigable(trackableType, trackableID) -> result, isNavigable`
- Statut : **verifie en jeu : present**
- Role : If successful, returns if the trackable is either on your current map, or if we're able to determine a route to that map from your location via waypoints.
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : trackableType: ContentTrackingType; trackableID: number
- Retours : result: ContentTrackingResult; isNavigable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.IsTrackable(type, id) -> isTrackable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingTemplates, FrameXMLUtil, ContentTracking)
- Arguments : type: ContentTrackingType; id: number
- Retours : isTrackable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.IsTracking(type, id) -> isTracking`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (ObjectiveTracker, HousingTemplates, FrameXMLUtil)
- Arguments : type: ContentTrackingType; id: number
- Retours : isTracking: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.StartTracking(type, id) -> error`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (POIButton, HousingTemplates, AchievementUI)
- Arguments : type: ContentTrackingType; id: number
- Retours : error: ContentTrackingError?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.StopTracking(type, id, stopType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ObjectiveTracker, POIButton, HousingTemplates)
- Arguments : type: ContentTrackingType; id: number; stopType: ContentTrackingStopType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContentTracking.ToggleTracking(type, id, stopType) -> error`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ContentTracking)
- Arguments : type: ContentTrackingType; id: number; stopType: ContentTrackingStopType
- Retours : error: ContentTrackingError?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CONTENT_TRACKING_IS_ENABLED_UPDATE`
- Arguments : isEnabled: bool

### `CONTENT_TRACKING_LIST_UPDATE`
- Arguments : aucun documente

### `CONTENT_TRACKING_UPDATE`
- Arguments : type: ContentTrackingType; id: number; isTracked: bool

### `TRACKABLE_INFO_UPDATE`
- Arguments : type: ContentTrackingType; id: number

### `TRACKING_TARGET_INFO_UPDATE`
- Arguments : targetType: ContentTrackingTargetType; targetID: number

