---
title: Ref API - C_AzeriteItem
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AzeriteItem` (namespace `C_AzeriteItem`) : 10 fonctions, 3 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AzeriteItem.FindActiveAzeriteItem() -> activeAzeriteItemLocation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (StatusTrackingBar, AzeriteEssenceUI, UIPanels_Game)
- Retours : activeAzeriteItemLocation: AzeriteItemLocation
- Restrictions : MayReturnNothing

### `C_AzeriteItem.GetAzeriteItemXPInfo(azeriteItemLocation) -> xp, totalLevelXP`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Arguments : azeriteItemLocation: AzeriteItemLocation
- Retours : xp: number; totalLevelXP: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.GetPowerLevel(azeriteItemLocation) -> powerLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AzeriteUI, AzeriteEssenceUI, StatusTrackingBar)
- Arguments : azeriteItemLocation: AzeriteItemLocation
- Retours : powerLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.GetUnlimitedPowerLevel(azeriteItemLocation) -> powerLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Arguments : azeriteItemLocation: AzeriteItemLocation
- Retours : powerLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.HasActiveAzeriteItem() -> hasActiveAzeriteItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : hasActiveAzeriteItem: bool

### `C_AzeriteItem.IsAzeriteItem(itemLocation) -> isAzeriteItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemLocation: ItemLocation
- Retours : isAzeriteItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.IsAzeriteItemAtMaxLevel() -> isAtMax`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StatusTrackingBar)
- Retours : isAtMax: bool

### `C_AzeriteItem.IsAzeriteItemByID(itemInfo) -> isAzeriteItem`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : isAzeriteItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.IsAzeriteItemEnabled(azeriteItemLocation) -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteEssenceUI, StatusTrackingBar)
- Arguments : azeriteItemLocation: AzeriteItemLocation
- Retours : isEnabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteItem.IsUnlimitedLevelingUnlocked() -> isUnlimitedLevelingUnlocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Retours : isUnlimitedLevelingUnlocked: bool

## Evenements

### `AZERITE_ITEM_ENABLED_STATE_CHANGED`
- Arguments : enabled: bool

### `AZERITE_ITEM_EXPERIENCE_CHANGED`
- Arguments : azeriteItemLocation: AzeriteItemLocation; oldExperienceAmount: number; newExperienceAmount: number

### `AZERITE_ITEM_POWER_LEVEL_CHANGED`
- Arguments : azeriteItemLocation: AzeriteItemLocation; oldPowerLevel: number; newPowerLevel: number; unlockedEmpoweredItemsInfo: table<UnlockedAzeriteEmpoweredItems>; azeriteItemID: number

## Types

### `UnlockedAzeriteEmpoweredItems` (Structure)
- Champs : unlockedItem: AzeriteEmpoweredItemLocation; tierIndex: luaIndex

