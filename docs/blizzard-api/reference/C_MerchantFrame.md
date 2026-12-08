---
title: Ref API - C_MerchantFrame
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MerchantFrame` (namespace `C_MerchantFrame`) : 7 fonctions, 4 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MerchantFrame.GetBuybackItemID(buybackSlotIndex) -> buybackItemID`
- Statut : **verifie en jeu : present**
- Arguments : buybackSlotIndex: luaIndex
- Retours : buybackItemID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MerchantFrame.GetItemInfo(index) -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Retours : info: MerchantItemInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MerchantFrame.GetMerchantCurrencies() -> currencies`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Deprecated, UIPanels_Game)
- Retours : currencies: table<number>
- Restrictions : MayReturnNothing

### `C_MerchantFrame.GetNumJunkItems() -> numJunkItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : numJunkItems: number

### `C_MerchantFrame.IsMerchantItemRefundable(index) -> refundable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Retours : refundable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MerchantFrame.IsSellAllJunkEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : enabled: bool

### `C_MerchantFrame.SellAllJunkItems()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)

## Evenements

### `MERCHANT_CLOSED`
- Arguments : aucun documente

### `MERCHANT_FILTER_ITEM_UPDATE`
- Arguments : itemID: number

### `MERCHANT_SHOW`
- Arguments : aucun documente

### `MERCHANT_UPDATE`
- Arguments : aucun documente

## Types

### `MerchantItemInfo` (Structure)
- Champs : name: string?; texture: fileID; price: number = 0; stackCount: number = 0; numAvailable: number = 0; isPurchasable: bool = False; isUsable: bool = False; hasExtendedCost: bool = False; currencyID: number?; spellID: number?; isQuestStartItem: bool = False

