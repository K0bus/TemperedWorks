---
title: Ref API - C_SecureTransfer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SecureTransfer` (namespace `C_SecureTransfer`) : 14 fonctions, 6 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SecureTransfer.AcceptTrade()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Restrictions : HasRestrictions

### `C_SecureTransfer.Cancel()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Restrictions : HasRestrictions

### `C_SecureTransfer.CompleteHousingPurchase()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Restrictions : HasRestrictions

### `C_SecureTransfer.CompleteHousingVCPurchase()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetHousingPurchaseCost() -> totalCost`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Retours : totalCost: number
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetHousingPurchaseQuantity() -> quantity`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Retours : quantity: number
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetHousingVCPurchaseProductID() -> productID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (SecureTransferUI)
- Retours : productID: number
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetMailReceiveInfo() -> mailInfo`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (SecureTransferUI)
- Retours : mailInfo: MailReceiveInfo
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetMailSendInfo() -> mailInfo`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (SecureTransferUI)
- Retours : mailInfo: MailSendInfo
- Restrictions : HasRestrictions

### `C_SecureTransfer.GetTradePartner() -> name`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Retours : name: string?
- Restrictions : HasRestrictions

### `C_SecureTransfer.SendMail()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (SecureTransferUI)
- Restrictions : HasRestrictions

### `C_SecureTransfer.ShouldShowTradeOfferWarning() -> shouldShow`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Retours : shouldShow: bool
- Restrictions : HasRestrictions

### `C_SecureTransfer.ShouldShowTradeRMTWarning() -> shouldShow`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Retours : shouldShow: bool
- Restrictions : HasRestrictions

### `C_SecureTransfer.TakeMailMoney()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Restrictions : HasRestrictions

## Evenements

### `SECURE_TRANSFER_CANCEL`
- Arguments : aucun documente

### `SECURE_TRANSFER_CONFIRM_HOUSING_PURCHASE`
- Arguments : aucun documente

### `SECURE_TRANSFER_CONFIRM_SEND_MAIL`
- Arguments : aucun documente

### `SECURE_TRANSFER_CONFIRM_TAKE_MAIL_MONEY`
- Arguments : aucun documente

### `SECURE_TRANSFER_CONFIRM_TRADE_ACCEPT`
- Arguments : aucun documente

### `SECURE_TRANSFER_HOUSING_CURRENCY_PURCHASE_CONFIRMATION`
- Arguments : aucun documente

## Types

### `MailReceiveInfo` (Structure)
- Champs : sender: string; money: number

### `MailSendInfo` (Structure)
- Champs : target: string; sendMoney: number

