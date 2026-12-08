---
title: Ref API - C_ItemUpgrade
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ItemUpgrade` (namespace `C_ItemUpgrade`) : 16 fonctions, 3 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ItemUpgrade.CanUpgradeItem(baseItem) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ItemUpgradeUI, FrameXMLUtil, UIPanels_Game)
- Arguments : baseItem: ItemLocation
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.ClearItemUpgrade()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)

### `C_ItemUpgrade.CloseItemUpgrade()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemUpgradeUI)

### `C_ItemUpgrade.GetHighWatermarkForItem(itemInfo) -> characterHighWatermark, accountHighWatermark`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : characterHighWatermark: number; accountHighWatermark: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.GetHighWatermarkForSlot(itemRedundancySlot) -> characterHighWatermark, accountHighWatermark`
- Statut : **verifie en jeu : present**
- Arguments : itemRedundancySlot: number
- Retours : characterHighWatermark: number; accountHighWatermark: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.GetHighWatermarkSlotForItem(itemInfo) -> itemRedundancySlot`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : itemRedundancySlot: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.GetItemHyperlink() -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Retours : link: cstring
- Restrictions : MayReturnNothing

### `C_ItemUpgrade.GetItemUpgradeCurrentLevel() -> itemLevel, isPvpItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemUpgradeUI)
- Retours : itemLevel: number; isPvpItemLevel: bool
- Restrictions : MayReturnNothing

### `C_ItemUpgrade.GetItemUpgradeEffect(effectIndex, numUpgradeLevels) -> outBaseEffect, outUpgradedEffect`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Arguments : effectIndex: number; numUpgradeLevels: number?
- Retours : outBaseEffect: string; outUpgradedEffect: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.GetItemUpgradeItemInfo() -> itemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemUpgradeUI)
- Retours : itemInfo: ItemUpgradeItemInfo
- Restrictions : MayReturnNothing

### `C_ItemUpgrade.GetItemUpgradePvpItemLevelDeltaValues(numUpgradeLevels) -> currentPvPItemLevel, upgradedPvPItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Arguments : numUpgradeLevels: number
- Retours : currentPvPItemLevel: number; upgradedPvPItemLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.GetNumItemUpgradeEffects() -> numItemUpgradeEffects`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Retours : numItemUpgradeEffects: number

### `C_ItemUpgrade.IsItemBound() -> isBound`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Retours : isBound: bool

### `C_ItemUpgrade.SetItemUpgradeFromCursorItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemUpgradeUI)

### `C_ItemUpgrade.SetItemUpgradeFromLocation(itemToSet)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Arguments : itemToSet: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemUpgrade.UpgradeItem(numUpgrades)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemUpgradeUI)
- Arguments : numUpgrades: number = 1
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ITEM_UPGRADE_FAILED`
- Arguments : aucun documente

### `ITEM_UPGRADE_MASTER_SET_ITEM`
- Arguments : aucun documente

### `ITEM_UPGRADE_MASTER_UPDATE`
- Arguments : aucun documente

## Types

### `ItemUpgradeCostDiscountInfo` (Structure)
- Champs : isDiscounted: bool; discountHighWatermark: number; isPartialTwoHandDiscount: bool; isAccountWideDiscount: bool; doesCurrentCharacterMeetHighWatermark: bool

### `ItemUpgradeCurrencyCost` (Structure)
- Champs : cost: number; currencyID: number; discountInfo: ItemUpgradeCostDiscountInfo

### `ItemUpgradeItemCost` (Structure)
- Champs : cost: number; itemID: number; discountInfo: ItemUpgradeCostDiscountInfo

### `ItemUpgradeItemInfo` (Structure)
- Champs : iconID: number; name: string; itemUpgradeable: bool; displayQuality: number; highWatermarkSlot: number; currUpgrade: number; maxUpgrade: number; minItemLevel: number; maxItemLevel: number; upgradeLevelInfos: table<ItemUpgradeLevelInfo>; customUpgradeString: string?; upgradeCostTypesForSeason: table<ItemUpgradeSeasonalCostType>

### `ItemUpgradeLevelInfo` (Structure)
- Champs : upgradeLevel: number; displayQuality: number; itemLevelIncrement: number; levelStats: table<ItemUpgradeStat>; currencyCostsToUpgrade: table<ItemUpgradeCurrencyCost>; itemCostsToUpgrade: table<ItemUpgradeItemCost>; moneyCost: WOWMONEY?; failureMessage: string?

### `ItemUpgradeSeasonalCostType` (Structure)
- Role : Costs are made up of either an Item OR a Currency, so either itemID or currencyID will be nil
- Champs : itemID: number?; currencyID: number?; orderIndex: number; sourceString: string?

### `ItemUpgradeStat` (Structure)
- Champs : displayString: string; statValue: number; active: bool

