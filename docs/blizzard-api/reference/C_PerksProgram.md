---
title: Ref API - C_PerksProgram
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PerksProgram` (namespace `C_PerksProgram`) : 24 fonctions, 15 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PerksProgram.ClearFrozenPerksVendorItem()`
- Statut : **verifie en jeu : present**

### `C_PerksProgram.CloseInteraction()`
- Statut : **verifie en jeu : present**

### `C_PerksProgram.GetAvailableCategoryIDs() -> categoryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Retours : categoryIDs: table<number>

### `C_PerksProgram.GetAvailableVendorItemIDs() -> vendorItemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Retours : vendorItemIDs: table<number>

### `C_PerksProgram.GetCategoryInfo(categoryID) -> categoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : categoryID: number
- Retours : categoryInfo: PerksVendorCategoryInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.GetCurrencyAmount() -> currencyAmount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (PerksProgram)
- Retours : currencyAmount: number

### `C_PerksProgram.GetDraggedPerksVendorItem() -> perksVendorItemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Retours : perksVendorItemID: number

### `C_PerksProgram.GetFrozenPerksVendorItemInfo() -> vendorItemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Retours : vendorItemInfo: PerksVendorItemInfo
- Restrictions : MayReturnNothing

### `C_PerksProgram.GetPendingChestRewards() -> pendingRewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram, EncounterJournal)
- Retours : pendingRewards: table<PerksProgramPendingChestRewards>

### `C_PerksProgram.GetPerksProgramItemDisplayInfo(id) -> item`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : id: number
- Retours : item: PerksProgramItemDisplayInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.GetTimeRemaining(vendorItemID) -> timeRemaining`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Arguments : vendorItemID: number
- Retours : timeRemaining: time_t
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.GetVendorItemInfo(vendorItemID) -> vendorItemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : vendorItemID: number
- Retours : vendorItemInfo: PerksVendorItemInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.GetVendorItemInfoRefundTimeLeft(vendorItemID) -> refundTimeRemaining`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Arguments : vendorItemID: number
- Retours : refundTimeRemaining: time_t
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.IsAttackAnimToggleEnabled() -> isAttackAnimToggleEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Retours : isAttackAnimToggleEnabled: bool

### `C_PerksProgram.IsFrozenPerksVendorItem(perksVendorItemID) -> isFrozen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemID: number
- Retours : isFrozen: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.IsMountSpecialAnimToggleEnabled() -> isMountSpecialAnimToggleEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Retours : isMountSpecialAnimToggleEnabled: bool

### `C_PerksProgram.ItemSelectedTelemetry(perksVendorItemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.PickupPerksVendorItem(perksVendorItemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.RequestCartCheckout(perksVendorItemIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.RequestPendingChestRewards()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (EncounterJournal, PerksProgram)

### `C_PerksProgram.RequestPurchase(perksVendorItemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.RequestRefund(perksVendorItemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : perksVendorItemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksProgram.ResetHeldItemDragAndDrop()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PerksProgram)

### `C_PerksProgram.SetFrozenPerksVendorItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)

## Evenements

### `CHEST_REWARDS_UPDATED_FROM_SERVER`
- Arguments : aucun documente

### `PERKS_PROGRAM_ADD_PENDING_SHOP_ITEM`
- Arguments : vendorItemID: number

### `PERKS_PROGRAM_CLOSE`
- Arguments : aucun documente

### `PERKS_PROGRAM_CURRENCY_AWARDED`
- Arguments : value: number

### `PERKS_PROGRAM_CURRENCY_REFRESH`
- Arguments : oldValue: number; newValue: number

### `PERKS_PROGRAM_DATA_REFRESH`
- Arguments : aucun documente

### `PERKS_PROGRAM_DATA_SPECIFIC_ITEM_REFRESH`
- Arguments : vendorItemID: number

### `PERKS_PROGRAM_DISABLED`
- Arguments : aucun documente

### `PERKS_PROGRAM_OPEN`
- Arguments : aucun documente

### `PERKS_PROGRAM_PURCHASE_CART_SUCCESS`
- Arguments : vendorItemIDs: table<number>

### `PERKS_PROGRAM_PURCHASE_SUCCESS`
- Arguments : vendorItemID: number

### `PERKS_PROGRAM_REFUND_SUCCESS`
- Arguments : vendorItemID: number

### `PERKS_PROGRAM_REMOVE_PENDING_SHOP_ITEM`
- Arguments : vendorItemID: number

### `PERKS_PROGRAM_RESULT_ERROR`
- Arguments : aucun documente

### `PERKS_PROGRAM_SET_FROZEN_ITEM`
- Arguments : vendorItemID: number

## Types

### `PerksProgramItemDisplayInfo` (Structure)
- Champs : overrideModelSceneID: number?; creatureDisplayInfoID: number?; mainHandItemModifiedAppearanceID: number?; offHandItemModifiedAppearanceID: number?

### `PerksProgramPendingChestRewards` (Structure)
- Champs : rewardTypeID: number; perksVendorItemID: number?; rewardAmount: number; monthRewarded: string?; activityMonthID: number; thresholdOrderIndex: number

### `PerksVendorCategoryInfo` (Structure)
- Champs : ID: number; displayName: cstring; defaultUIModelSceneID: number

### `PerksVendorItemInfo` (Structure)
- Champs : name: string; perksVendorCategoryID: number; description: string; timeRemaining: time_t; purchased: bool; refundable: bool; subItemsLoaded: bool; isPurchasePending: bool; doesNotExpire: bool; price: number; originalPrice: number?; showSaleBanner: bool; perksVendorItemID: number; itemID: number; iconTexture: string; mountID: number; mountTypeName: string; speciesID: number; transmogSetID: number; itemModifiedAppearanceID: number; subItems: table<PerksVendorSubItemInfo>; uiGroupInfo: PerksVendorItemUIGroupInfo?; invType: string; quality: ItemQuality

### `PerksVendorItemUIGroupInfo` (Structure)
- Champs : ID: number; name: cstring; priority: number

### `PerksVendorSubItemInfo` (Structure)
- Champs : name: string; itemID: number; itemModifiedAppearanceID: number; invType: string; quality: ItemQuality

