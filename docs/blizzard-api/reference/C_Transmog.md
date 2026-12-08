---
title: Ref API - C_Transmog
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Transmogrify` (namespace `C_Transmog`) : 7 fonctions, 15 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Transmog.CanHaveSecondaryAppearanceForSlotID(slotID) -> canHaveSecondaryAppearance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Collections, UIPanels_Game, TransmogShared)
- Arguments : slotID: luaIndex
- Retours : canHaveSecondaryAppearance: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Transmog.ExtractTransmogIDList(input) -> transmogIDList`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Arguments : input: cstring
- Retours : transmogIDList: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Transmog.GetAllSetAppearancesByID(setID) -> setItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : setID: number
- Retours : setItems: table<TransmogSetItemInfo>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Transmog.GetItemIDForSource(itemModifiedAppearanceID) -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Transmog, SharedXMLGame, FrameXMLUtil)
- Arguments : itemModifiedAppearanceID: number
- Retours : itemID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Transmog.GetSlotForInventoryType(inventoryType) -> slot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Collections, Transmog)
- Arguments : inventoryType: luaIndex
- Retours : slot: luaIndex
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Transmog.GetSlotVisualInfo(transmogLocation) -> slotVisualInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (TransmogShared, Collections)
- Arguments : transmogLocation: TransmogLocation
- Retours : slotVisualInfo: TransmogSlotVisualInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Transmog.IsAtTransmogNPC() -> isAtNPC`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : isAtNPC: bool

## Evenements

### `TRANSMOG_COLLECTION_CAMERA_UPDATE`
- Arguments : aucun documente

### `TRANSMOG_COLLECTION_ITEM_FAVORITE_UPDATE`
- Arguments : itemAppearanceID: number; isFavorite: bool

### `TRANSMOG_COLLECTION_ITEM_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRANSMOG_COLLECTION_SOURCE_ADDED`
- Arguments : itemModifiedAppearanceID: number

### `TRANSMOG_COLLECTION_SOURCE_REMOVED`
- Arguments : itemModifiedAppearanceID: number

### `TRANSMOG_COLLECTION_UPDATED`
- Arguments : collectionIndex: luaIndex?; modID: number?; itemAppearanceID: number?; reason: cstring?
- Restrictions : UniqueEvent

### `TRANSMOG_COSMETIC_COLLECTION_SOURCE_ADDED`
- Arguments : itemModifiedAppearanceID: number

### `TRANSMOG_SEARCH_UPDATED`
- Arguments : searchType: TransmogSearchType; collectionType: TransmogCollectionType?

### `TRANSMOG_SETS_UPDATE_FAVORITE`
- Arguments : aucun documente

### `TRANSMOG_SOURCE_COLLECTABILITY_UPDATE`
- Arguments : itemModifiedAppearanceID: number; collectable: bool

### `TRANSMOGRIFY_CLOSE`
- Arguments : aucun documente

### `TRANSMOGRIFY_ITEM_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRANSMOGRIFY_OPEN`
- Arguments : aucun documente

### `TRANSMOGRIFY_SUCCESS`
- Arguments : transmogLocation: TransmogLocation

### `TRANSMOGRIFY_UPDATE`
- Arguments : transmogLocation: TransmogLocation?; action: cstring?

## Types

### `TransmogPendingType` (Enumeration)
- Valeurs : Apply=0, Revert=1, ToggleOn=2, ToggleOff=3

### `TransmogApplyWarningInfo` (Structure)
- Champs : itemLink: string; text: string

### `TransmogSetItemInfo` (Structure)
- Champs : itemID: number; itemModifiedAppearanceID: number; invSlot: number; invType: string

### `TransmogSlotInfo` (Structure)
- Champs : isTransmogrified: bool; hasPending: bool; isPendingCollected: bool; canTransmogrify: bool; cannotTransmogrifyReason: number; hasUndo: bool; isHideVisual: bool; texture: fileID?

### `TransmogSlotVisualInfo` (Structure)
- Champs : baseSourceID: number; baseVisualID: number; appliedSourceID: number; appliedVisualID: number; pendingSourceID: number; pendingVisualID: number; hasUndo: bool; isHideVisual: bool; itemSubclass: number

