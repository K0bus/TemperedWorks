---
title: Ref API - C_Minimap
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Minimap` (namespace `C_Minimap`) : 23 fonctions, 4 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Minimap.CanTrackBattlePets() -> CanTrackBattlePets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap, SharedMapDataProviders)
- Retours : CanTrackBattlePets: bool

### `C_Minimap.ClearAllTracking()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)

### `C_Minimap.ClearMinimapInsetInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ExpansionLandingPage)

### `C_Minimap.GetDefaultTrackingValue(filterType) -> defaultValue`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : filterType: MinimapTrackingFilter
- Retours : defaultValue: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.GetDrawGroundTextures() -> draw`
- Statut : **verifie en jeu : present**
- Retours : draw: bool

### `C_Minimap.GetNumQuestPOIWorldEffects() -> worldEffectCount`
- Statut : **verifie en jeu : present**
- Retours : worldEffectCount: number

### `C_Minimap.GetNumTrackingTypes() -> numTrackingTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Minimap, FrameXMLUtil)
- Retours : numTrackingTypes: number

### `C_Minimap.GetPOITextureCoords(index) -> textureCoordsX, textureCoordsY, textureCoordsZ, textureCoordsW`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : index: number?
- Retours : textureCoordsX: number; textureCoordsY: number; textureCoordsZ: number; textureCoordsW: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.GetTrackingFilter(spellIndex) -> trackingType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Minimap, FrameXMLUtil)
- Arguments : spellIndex: luaIndex
- Retours : trackingType: MinimapScriptTrackingFilter
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.GetTrackingInfo(spellIndex) -> trackingInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Minimap)
- Arguments : spellIndex: luaIndex
- Retours : trackingInfo: MinimapScriptTrackingInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.GetUiMapID() -> uiMapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HybridMinimap)
- Retours : uiMapID: number?

### `C_Minimap.GetViewRadius() -> yards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HybridMinimap)
- Retours : yards: number

### `C_Minimap.IsFilteredOut(filterType) -> isFiltered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Frame, WorldMap)
- Arguments : filterType: MinimapTrackingFilter
- Retours : isFiltered: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.IsInsideQuestBlob(questID) -> isInside`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : questID: number
- Retours : isInside: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.IsRotateMinimapIgnored() -> isIgnored`
- Statut : **verifie en jeu : present**
- Retours : isIgnored: bool

### `C_Minimap.IsTrackingAccountCompletedQuests() -> IsTrackingAccountCompletedQuests`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : IsTrackingAccountCompletedQuests: bool

### `C_Minimap.IsTrackingBattlePets() -> isTrackingBattlePets`
- Statut : **verifie en jeu : present**
- Retours : isTrackingBattlePets: bool

### `C_Minimap.IsTrackingHiddenQuests() -> isTrackingHiddenQuests`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : isTrackingHiddenQuests: bool

### `C_Minimap.SetDrawGroundTextures(draw)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HybridMinimap)
- Arguments : draw: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.SetIgnoreRotateMinimap(ignore)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HybridMinimap)
- Arguments : ignore: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.SetMinimapInsetInfo(minAngle, maxAngle, scalar)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ExpansionLandingPage)
- Arguments : minAngle: number; maxAngle: number; scalar: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.SetTracking(index, on)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (FrameXMLUtil, SettingsDefinitions_Frame)
- Arguments : index: luaIndex; on: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Minimap.ShouldUseHybridMinimap() -> shouldUse`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)
- Retours : shouldUse: bool

## Evenements

### `MINIMAP_PING`
- Arguments : unitTarget: UnitTokenVariant; y: number; x: number
- Restrictions : CallbackEvent, HasRestrictions, SecretPayloads

### `MINIMAP_UPDATE_TRACKING`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `MINIMAP_UPDATE_ZOOM`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED`
- Arguments : questID: number; isInside: bool

## Types

### `MinimapScriptTrackingFilter` (Structure)
- Champs : spellID: number?; filterID: MinimapTrackingFilter?

### `MinimapScriptTrackingInfo` (Structure)
- Champs : name: cstring; texture: fileID; active: bool; type: cstring; subType: number; spellID: number?

