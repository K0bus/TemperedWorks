---
title: Ref API - C_TradeInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TradeInfo` (namespace `C_TradeInfo`) : 4 fonctions, 15 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TradeInfo.AddTradeMoney()`
- Statut : **verifie en jeu : present**
- Role : Adds any cursor-held money to the current trade offer.
- Usage dans l'UI Blizzard : 2 appels (MoneyFrame, UIPanels_Game)
- Restrictions : HasRestrictions

### `C_TradeInfo.PickupTradeMoney(amount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MoneyFrame)
- Arguments : amount: WOWMONEY
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_TradeInfo.SetTradeMoney(amount)`
- Statut : **verifie en jeu : present**
- Role : Sets the amount of money in the current trade offer.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : amount: WOWMONEY
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_TradeInfo.ShouldShowTradeOfferWarning() -> shouldShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : shouldShow: bool

## Evenements

### `PLAYER_TRADE_CURRENCY`
- Arguments : aucun documente

### `PLAYER_TRADE_MONEY`
- Arguments : aucun documente

### `TRADE_ACCEPT_UPDATE`
- Arguments : playerAccepted: number; targetAccepted: number

### `TRADE_CLOSED`
- Arguments : aucun documente

### `TRADE_CURRENCY_CHANGED`
- Arguments : aucun documente

### `TRADE_MONEY_CHANGED`
- Arguments : aucun documente

### `TRADE_PLAYER_ITEM_CHANGED`
- Arguments : tradeSlotIndex: number

### `TRADE_POTENTIAL_BIND_ENCHANT`
- Arguments : canBecomeBoundForTrade: bool

### `TRADE_POTENTIAL_REMOVE_TRANSMOG`
- Arguments : itemLink: cstring; tradeSlotIndex: number

### `TRADE_REQUEST`
- Arguments : name: cstring

### `TRADE_REQUEST_CANCEL`
- Arguments : aucun documente

### `TRADE_SHOW`
- Arguments : aucun documente

### `TRADE_TARGET_ITEM_CHANGED`
- Arguments : tradeSlotIndex: number

### `TRADE_UPDATE`
- Arguments : aucun documente

### `TRADE_UPDATE_WARNINGS`
- Arguments : aucun documente

