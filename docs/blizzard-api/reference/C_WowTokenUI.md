---
title: Ref API - C_WowTokenUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WowTokenUI` (namespace `C_WowTokenUI`) : 2 fonctions, 15 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_WowTokenUI.ShouldDisplayInAuctionHouse() -> displayInAH`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Retours : displayInAH: bool

### `C_WowTokenUI.StartTokenSell(tokenGUID)`
- Statut : **verifie en jeu : present**
- Arguments : tokenGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `TOKEN_AUCTION_SOLD`
- Arguments : aucun documente

### `TOKEN_BUY_CONFIRM_REQUIRED`
- Arguments : aucun documente

### `TOKEN_BUY_RESULT`
- Arguments : result: number

### `TOKEN_CAN_VETERAN_BUY_UPDATE`
- Arguments : result: number

### `TOKEN_DISTRIBUTIONS_UPDATED`
- Arguments : result: number

### `TOKEN_MARKET_PRICE_UPDATED`
- Arguments : result: number

### `TOKEN_REDEEM_BALANCE_UPDATED`
- Arguments : aucun documente

### `TOKEN_REDEEM_CONFIRM_REQUIRED`
- Arguments : choiceType: luaIndex

### `TOKEN_REDEEM_FRAME_SHOW`
- Arguments : aucun documente

### `TOKEN_REDEEM_GAME_TIME_UPDATED`
- Arguments : aucun documente

### `TOKEN_REDEEM_RESULT`
- Arguments : result: luaIndex; choiceType: luaIndex

### `TOKEN_SELL_CONFIRM_REQUIRED`
- Arguments : aucun documente

### `TOKEN_SELL_CONFIRMED`
- Arguments : aucun documente

### `TOKEN_SELL_RESULT`
- Arguments : result: number

### `TOKEN_STATUS_CHANGED`
- Arguments : aucun documente

