---
title: Ref API - FrameAPIModelSceneFrameActor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIModelSceneFrameActor` (fonctions globales) : 31 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AttachToMount(rider, animation, spellKitVisualID) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : rider: ModelSceneFrameActor; animation: AnimationDataEnum; spellKitVisualID: number?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CalculateMountScale(rider) -> scale`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : rider: ModelSceneFrameActor
- Retours : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `DetachFromMount(rider) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : rider: ModelSceneFrameActor
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Dress()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `DressPlayerSlot(invSlot)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : invSlot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAutoDress() -> autoDress`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : autoDress: bool

### `GetItemTransmogInfo(inventorySlots) -> itemTransmogInfo`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlots: number
- Retours : itemTransmogInfo: ItemTransmogInfo?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetItemTransmogInfoList() -> infoList`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : infoList: table<ItemTransmogInfo>

### `GetObeyHideInTransmogFlag() -> obey`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : obey: bool

### `GetPaused() -> paused, globalPaused`
- Statut : **verifie en jeu : present**
- Retours : paused: bool; globalPaused: bool

### `GetSheathed() -> sheathed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : sheathed: bool

### `GetUseTransmogChoices() -> use`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : use: bool

### `GetUseTransmogSkin() -> use`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : use: bool

### `IsGeoReady() -> isReady`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isReady: bool

### `IsSlotAllowed(inventorySlots) -> allowed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlots: number
- Retours : allowed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsSlotVisible(inventorySlots) -> visible`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlots: number
- Retours : visible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ReleaseFrontEndCharacterDisplays() -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : success: bool

### `ResetNextHandSlot()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `SetAutoDress(autoDress)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : autoDress: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFrontEndLobbyModelFromDefaultCharacterDisplay(characterIndex) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : characterIndex: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetItemTransmogInfo(transmogInfo, inventorySlots, ignoreChildItems) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : transmogInfo: ItemTransmogInfo; inventorySlots: number?; ignoreChildItems: bool = False
- Retours : result: ItemTryOnReason
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelByHyperlink(link) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : link: cstring
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetObeyHideInTransmogFlag(obey)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : obey: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPaused(paused, affectsGlobalPause)`
- Statut : **verifie en jeu : present**
- Arguments : paused: bool; affectsGlobalPause: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSheathed(sheathed, hidden)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : sheathed: bool; hidden: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSheathedCategory(inventorySlots, category)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlots: number; category: TransmogOutfitSlotOptionSheatheCategory
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseTransmogChoices(use)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : use: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseTransmogSkin(use)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : use: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Undress(includeWeapons)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : includeWeapons: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UndressSlot(inventorySlots)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlots: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UseUnitSheatheCategory(useCategory)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : useCategory: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

