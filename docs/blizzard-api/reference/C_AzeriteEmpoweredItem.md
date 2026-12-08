---
title: Ref API - C_AzeriteEmpoweredItem
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AzeriteEmpoweredItem` (namespace `C_AzeriteEmpoweredItem`) : 18 fonctions, 2 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AzeriteEmpoweredItem.CanSelectPower(azeriteEmpoweredItemLocation, powerID) -> canSelect`
- Statut : **verifie en jeu : present**
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation; powerID: number
- Retours : canSelect: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.ConfirmAzeriteEmpoweredItemRespec(azeriteEmpoweredItemLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.GetAllTierInfo(azeriteEmpoweredItemLocation) -> tierInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation
- Retours : tierInfo: table<AzeriteEmpoweredItemTierInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.GetAllTierInfoByItemID(itemInfo, classID) -> tierInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : itemInfo: ItemInfo; classID: number?
- Retours : tierInfo: table<AzeriteEmpoweredItemTierInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.GetAzeriteEmpoweredItemRespecCost() -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteRespecUI)
- Retours : cost: number

### `C_AzeriteEmpoweredItem.GetPowerInfo(powerID) -> powerInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : powerID: number
- Retours : powerInfo: AzeriteEmpoweredItemPowerInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.GetPowerText(azeriteEmpoweredItemLocation, powerID, level) -> powerText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteUI)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation; powerID: number; level: AzeritePowerLevel
- Retours : powerText: AzeriteEmpoweredItemPowerText
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.GetSpecsForPower(powerID) -> specInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : powerID: number
- Retours : specInfo: table<AzeriteSpecInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.HasAnyUnselectedPowers(azeriteEmpoweredItemLocation) -> hasAnyUnselectedPowers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation
- Retours : hasAnyUnselectedPowers: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.HasBeenViewed(azeriteEmpoweredItemLocation) -> hasBeenViewed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation
- Retours : hasBeenViewed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.IsAzeriteEmpoweredItem(itemLocation) -> isAzeriteEmpoweredItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game, FrameXMLUtil, StaticPopup_Game)
- Arguments : itemLocation: ItemLocation
- Retours : isAzeriteEmpoweredItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.IsAzeriteEmpoweredItemByID(itemInfo) -> isAzeriteEmpoweredItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (FrameXML, ItemButton, PartyPoseUI)
- Arguments : itemInfo: ItemInfo
- Retours : isAzeriteEmpoweredItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.IsAzeritePreviewSourceDisplayable(itemInfo, classID) -> isAzeritePreviewSourceDisplayable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : itemInfo: ItemInfo; classID: number?
- Retours : isAzeritePreviewSourceDisplayable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.IsHeartOfAzerothEquipped() -> isHeartOfAzerothEquipped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Retours : isHeartOfAzerothEquipped: bool

### `C_AzeriteEmpoweredItem.IsPowerAvailableForSpec(powerID, specID) -> isPowerAvailableForSpec`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Arguments : powerID: number; specID: number
- Retours : isPowerAvailableForSpec: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.IsPowerSelected(azeriteEmpoweredItemLocation, powerID) -> isSelected`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation; powerID: number
- Retours : isSelected: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.SelectPower(azeriteEmpoweredItemLocation, powerID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation; powerID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEmpoweredItem.SetHasBeenViewed(azeriteEmpoweredItemLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `AZERITE_EMPOWERED_ITEM_EQUIPPED_STATUS_CHANGED`
- Arguments : isHeartEquipped: bool

### `AZERITE_EMPOWERED_ITEM_SELECTION_UPDATED`
- Arguments : azeriteEmpoweredItemLocation: AzeriteEmpoweredItemLocation

## Types

### `AzeritePowerLevel` (Enumeration)
- Valeurs : Base=0, Upgraded=1, Downgraded=2

### `AzeriteEmpoweredItemPowerInfo` (Structure)
- Champs : azeritePowerID: number; spellID: number

### `AzeriteEmpoweredItemPowerText` (Structure)
- Champs : name: string; description: string

### `AzeriteEmpoweredItemTierInfo` (Structure)
- Champs : azeritePowerIDs: table<number>; unlockLevel: number

### `AzeriteSpecInfo` (Structure)
- Champs : classID: number; specID: number

