---
title: Ref API - C_SuperTrack
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SuperTrackManager` (namespace `C_SuperTrack`) : 20 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SuperTrack.ClearAllSuperTracked()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SharedMapDataProviders, WorldMap, QuestNavigation)

### `C_SuperTrack.ClearSuperTrackedContent()`
- Statut : **verifie en jeu : present**

### `C_SuperTrack.ClearSuperTrackedMapPin()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, FrameXMLUtil)

### `C_SuperTrack.GetHighestPrioritySuperTrackingType() -> type`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (QuestNavigation)
- Retours : type: SuperTrackingType?

### `C_SuperTrack.GetSuperTrackedContent() -> trackableType, trackableID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedMapDataProviders, POIButton, ObjectiveTracker)
- Retours : trackableType: ContentTrackingType; trackableID: number
- Restrictions : MayReturnNothing

### `C_SuperTrack.GetSuperTrackedItemName() -> name, description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : name: string; description: string
- Restrictions : MayReturnNothing

### `C_SuperTrack.GetSuperTrackedMapPin() -> type, typeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FrameXMLUtil, UIPanels_Game, QuestNavigation)
- Retours : type: SuperTrackingMapPinType; typeID: number
- Restrictions : MayReturnNothing

### `C_SuperTrack.GetSuperTrackedQuestID() -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 22 appels (SharedMapDataProviders, UIPanels_Game, ObjectiveTracker)
- Retours : questID: number?

### `C_SuperTrack.GetSuperTrackedVignette() -> vignetteGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : vignetteGUID: WOWGUID?

### `C_SuperTrack.IsSuperTrackingAnything() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials, FrameXMLUtil)
- Retours : isSuperTracking: bool

### `C_SuperTrack.IsSuperTrackingContent() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Retours : isSuperTracking: bool

### `C_SuperTrack.IsSuperTrackingCorpse() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Retours : isSuperTracking: bool

### `C_SuperTrack.IsSuperTrackingMapPin() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Retours : isSuperTracking: bool

### `C_SuperTrack.IsSuperTrackingQuest() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Retours : isSuperTracking: bool

### `C_SuperTrack.IsSuperTrackingUserWaypoint() -> isSuperTracking`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedMapDataProviders, PlunderstormPrematchUI, UIPanels_Game)
- Retours : isSuperTracking: bool

### `C_SuperTrack.SetSuperTrackedContent(trackableType, trackableID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (POIButton)
- Arguments : trackableType: ContentTrackingType; trackableID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SuperTrack.SetSuperTrackedMapPin(type, typeID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, POIButton)
- Arguments : type: SuperTrackingMapPinType; typeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SuperTrack.SetSuperTrackedQuestID(questID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (UIPanels_Game, SharedMapDataProviders, ObjectiveTracker)
- Arguments : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SuperTrack.SetSuperTrackedUserWaypoint(superTracked)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (SharedMapDataProviders, UIPanels_Game, WorldMap)
- Arguments : superTracked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SuperTrack.SetSuperTrackedVignette(vignetteGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (POIButton)
- Arguments : vignetteGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SUPER_TRACKING_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `SUPER_TRACKING_PATH_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

