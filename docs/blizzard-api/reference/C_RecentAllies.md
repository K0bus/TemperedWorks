---
title: Ref API - C_RecentAllies
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RecentAllies` (namespace `C_RecentAllies`) : 15 fonctions, 5 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_RecentAllies.CanSetRecentAllyNote(characterGUID) -> canSetNote`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : characterGUID: WOWGUID
- Retours : canSetNote: bool
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.GetRecentAllies() -> recentAlliesData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecentAllies)
- Retours : recentAlliesData: table<RecentAllyData>
- Restrictions : RequiresRecentAllies

### `C_RecentAllies.GetRecentAllyByFullName(fullCharacterName) -> recentAllyData`
- Statut : **verifie en jeu : present**
- Arguments : fullCharacterName: cstring
- Retours : recentAllyData: RecentAllyData?
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.GetRecentAllyByGUID(characterGUID) -> recentAllyData`
- Statut : **verifie en jeu : present**
- Arguments : characterGUID: WOWGUID
- Retours : recentAllyData: RecentAllyData?
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.IsInteractionCategoryFilterSupportedForCurrentGameType(interactionCategoryFilter) -> isInteractionCategoryFilterSupportedForCurrentGameType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecentAllies)
- Arguments : interactionCategoryFilter: RecentAlliesInteractionCategoryFilter
- Retours : isInteractionCategoryFilterSupportedForCurrentGameType: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.IsRecentAllyByFullName(fullCharacterName) -> isRecentAlly`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Arguments : fullCharacterName: cstring
- Retours : isRecentAlly: bool
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.IsRecentAllyByGUID(characterGUID) -> isRecentAlly`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : characterGUID: WOWGUID
- Retours : isRecentAlly: bool
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.IsRecentAllyDataReady() -> isReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RecentAllies)
- Retours : isReady: bool
- Restrictions : RequiresRecentAllies

### `C_RecentAllies.IsRecentAllyPinned(characterGUID) -> isPinned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Arguments : characterGUID: WOWGUID
- Retours : isPinned: bool
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.IsSystemEnabled() -> isRecentAllySystemEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Retours : isRecentAllySystemEnabled: bool

### `C_RecentAllies.IsSystemSupported() -> isRecentAllySystemSupported`
- Statut : **verifie en jeu : present**
- Retours : isRecentAllySystemSupported: bool

### `C_RecentAllies.SearchRecentAllies(searchInfo) -> recentAlliesData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecentAllies)
- Arguments : searchInfo: RecentAlliesSearchInfo
- Retours : recentAlliesData: table<RecentAllyData>
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.SetRecentAllyNote(characterGUID, note)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : characterGUID: WOWGUID; note: cstring
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.SetRecentAllyPinned(characterGUID, isPinned)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : characterGUID: WOWGUID; isPinned: bool
- Restrictions : RequiresRecentAllies, SecretArguments=AllowedWhenUntainted

### `C_RecentAllies.TryRequestRecentAlliesData()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RecentAllies)
- Restrictions : HasRestrictions, RequiresRecentAllies

## Evenements

### `LET_RECENT_ALLIES_SEE_LOCATION_SETTING_UPDATED`
- Arguments : aucun documente

### `RECENT_ALLIES_CACHE_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `RECENT_ALLIES_DATA_READY`
- Arguments : aucun documente

### `RECENT_ALLIES_SYSTEM_STATUS_UPDATED`
- Arguments : aucun documente

### `RECENT_ALLY_DATA_UPDATED`
- Arguments : characterGUID: WOWGUID

## Types

### `RecentAlliesSearchInfo` (Structure)
- Champs : searchText: string; isOnline: bool; isDND: bool; isAFK: bool; isOffline: bool; interactionCategoryFilters: table<RecentAlliesInteractionCategoryFilter>

### `RecentAllyCharacterData` (Structure)
- Champs : guid: WOWGUID; name: string; fullName: string; realmName: string; level: number; classID: number; raceID: number; sex: UnitSex

### `RecentAllyData` (Structure)
- Champs : stateData: RecentAllyStateData; characterData: RecentAllyCharacterData; interactionData: RecentAllyInteractionData

### `RecentAllyInteraction` (Structure)
- Champs : type: RolodexType; description: cstring; timestamp: time_t; contextData: RecentAllyInteractionContextData

### `RecentAllyInteractionContextData` (Structure)
- Champs : itemID: number?; locationName: cstring?; activityDifficultyID: number?; activityDifficultyLevel: number?

### `RecentAllyInteractionData` (Structure)
- Champs : interactions: table<RecentAllyInteraction>; note: string?

### `RecentAllyStateData` (Structure)
- Champs : isOnline: bool; isDND: bool; isAFK: bool; isConvertedLegacyFriend: bool; pinExpirationDate: time_t?; friendRequestSentThisSession: bool; currentLocation: string?

