---
title: Ref API - C_Mail
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MailInfo` (namespace `C_Mail`) : 6 fonctions, 14 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Mail.CanCheckInbox() -> canCheckInbox, secondsUntilAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MailFrame)
- Retours : canCheckInbox: bool; secondsUntilAllowed: number

### `C_Mail.GetCraftingOrderMailInfo(inboxIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MailFrame)
- Arguments : inboxIndex: luaIndex
- Retours : info: CraftingOrderMailInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Mail.HasInboxMoney(inboxIndex) -> inboxItemHasMoneyAttached`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MailFrame)
- Arguments : inboxIndex: luaIndex
- Retours : inboxItemHasMoneyAttached: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Mail.IsCODEnabled() -> isCODEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MailFrame)
- Retours : isCODEnabled: bool

### `C_Mail.IsCommandPending() -> isCommandPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MailFrame)
- Retours : isCommandPending: bool

### `C_Mail.SetOpeningAll(openingAll)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MailFrame)
- Arguments : openingAll: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CLOSE_INBOX_ITEM`
- Arguments : mailIndex: luaIndex

### `MAIL_CLOSED`
- Arguments : aucun documente

### `MAIL_FAILED`
- Arguments : itemID: number?

### `MAIL_INBOX_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `MAIL_LOCK_SEND_ITEMS`
- Arguments : attachSlot: luaIndex; itemLink: cstring

### `MAIL_OPEN_ALL_CANCELED`
- Arguments : aucun documente

### `MAIL_SEND_INFO_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `MAIL_SEND_SUCCESS`
- Arguments : aucun documente

### `MAIL_SHOW`
- Arguments : aucun documente

### `MAIL_SUCCESS`
- Arguments : itemID: number?

### `MAIL_UNLOCK_SEND_ITEMS`
- Arguments : aucun documente

### `SEND_MAIL_COD_CHANGED`
- Arguments : aucun documente

### `SEND_MAIL_MONEY_CHANGED`
- Arguments : aucun documente

### `UPDATE_PENDING_MAIL`
- Arguments : aucun documente

