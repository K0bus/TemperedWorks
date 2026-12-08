---
title: Ref API - C_AccountStore
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AccountStore` (namespace `C_AccountStore`) : 11 fonctions, 5 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AccountStore.BeginPurchase(itemID) -> purchaseStarted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AccountStore, StaticPopup_Glue)
- Arguments : itemID: number
- Retours : purchaseStarted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCategories(storeFrontID) -> categories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AccountStore)
- Arguments : storeFrontID: number
- Retours : categories: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCategoryInfo(categoryID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AccountStore)
- Arguments : categoryID: number
- Retours : info: AccountStoreCategoryInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCategoryItems(categoryID) -> itemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AccountStore)
- Arguments : categoryID: number
- Retours : itemIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCurrencyAvailable(currencyID) -> amount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AccountStore)
- Arguments : currencyID: number
- Retours : amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCurrencyIDForStore(storeFrontID) -> currencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (PlunderstormBasics, EndOfMatchUI, AccountStore)
- Arguments : storeFrontID: number
- Retours : currencyID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetCurrencyInfo(currencyID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AccountStore)
- Arguments : currencyID: number
- Retours : info: AccountStoreCurrencyInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetItemInfo(itemID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AccountStore)
- Arguments : itemID: number
- Retours : info: AccountStoreItemInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.GetStoreFrontState(storeFrontID) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (PlunderstormBasics, PlunderstormPrematchUI, EndOfMatchUI)
- Arguments : storeFrontID: number
- Retours : state: AccountStoreState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.RefundItem(itemID) -> refundStarted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AccountStore, StaticPopup_Glue)
- Arguments : itemID: number
- Retours : refundStarted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountStore.RequestStoreFrontInfoUpdate(storeFrontID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EndOfMatchUI, AccountStore)
- Arguments : storeFrontID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACCOUNT_STORE_CURRENCY_AVAILABLE_UPDATED`
- Arguments : currencyID: number

### `ACCOUNT_STORE_FRONT_UPDATED`
- Arguments : storeFrontID: number

### `ACCOUNT_STORE_ITEM_INFO_UPDATED`
- Arguments : itemID: number

### `ACCOUNT_STORE_TRANSACTION_ERROR`
- Arguments : result: AccountStoreTransactionResult

### `STORE_FRONT_STATE_UPDATED`
- Arguments : storeFrontID: number

## Types

### `AccountStoreCategoryInfo` (Structure)
- Champs : id: number; name: cstring; type: AccountStoreCategoryType; icon: fileID

### `AccountStoreCurrencyInfo` (Structure)
- Champs : id: number; amount: number; maxQuantity: number?; name: cstring; icon: fileID

### `AccountStoreItemInfo` (Structure)
- Champs : id: number; status: AccountStoreItemStatus; mode: AccountStoreItemMode; currencyID: number; flags: AccountStoreItemFlag; customUIModelSceneID: number?; name: cstring; description: cstring?; price: number; nonrefundable: bool; creatureDisplayID: number?; transmogSetID: number?; displayIcon: fileID?; refundSecondsRemaining: time_t?

