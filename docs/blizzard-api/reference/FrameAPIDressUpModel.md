---
title: Ref API - FrameAPIDressUpModel
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIDressUpModel` (fonctions globales) : 20 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `Dress()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `GetAutoDress() -> enabled`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : enabled: bool

### `GetItemTransmogInfo(inventorySlot) -> itemTransmogInfo`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlot: luaIndex
- Retours : itemTransmogInfo: ItemTransmogInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetItemTransmogInfoList() -> infoList`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : infoList: table<ItemTransmogInfo>

### `GetObeyHideInTransmogFlag() -> enabled`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : enabled: bool

### `GetSheathed() -> sheathed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : sheathed: bool

### `GetUseTransmogChoices() -> enabled`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : enabled: bool

### `GetUseTransmogSkin() -> enabled`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : enabled: bool

### `IsGeoReady() -> ready`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : ready: bool

### `IsSlotAllowed(slot) -> allowed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : slot: luaIndex
- Retours : allowed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsSlotVisible(slot) -> visible`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : slot: luaIndex
- Retours : visible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAutoDress(enabled)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetItemTransmogInfo(itemTransmogInfo, inventorySlot, ignoreChildItems) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : itemTransmogInfo: ItemTransmogInfo; inventorySlot: luaIndex?; ignoreChildItems: bool = False
- Retours : result: ItemTryOnReason
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetObeyHideInTransmogFlag(enabled)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSheathed(sheathed, hideWeapons)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : sheathed: bool = False; hideWeapons: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseTransmogChoices(enabled)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseTransmogSkin(enabled)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TryOn(linkOrItemModifiedAppearanceID, handSlotName, spellEnchantID) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : linkOrItemModifiedAppearanceID: IDOrLink; handSlotName: cstring?; spellEnchantID: number?
- Retours : result: ItemTryOnReason?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Undress()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `UndressSlot(inventorySlot)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : inventorySlot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

