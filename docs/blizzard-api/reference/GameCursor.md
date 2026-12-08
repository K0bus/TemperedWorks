---
title: Ref API - GameCursor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GameCursor` (fonctions globales) : 19 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearCursor()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 86 appels (StaticPopup_Game, GamepadActionBars, UIPanels_Game)

### `ClearCursorHoveredItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)

### `CursorHasItem() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 49 appels (UIPanels_Game, StaticPopup_Game, MainMenuBarBagButtons)
- Retours : result: bool

### `CursorHasMacro() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `CursorHasMoney() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `CursorHasSpell() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `DeleteCursorItem()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 11 appels (StaticPopup_Game, ActionBar)
- Restrictions : HasRestrictions

### `DropCursorMoney()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (MoneyFrame, MailFrame, GuildBankUI)
- Restrictions : HasRestrictions

### `EquipCursorItem(slot)`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetCursorInfo()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 53 appels (StableUI, GamepadActionBars, ActionBar)

### `GetCursorMoney() -> amount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (MoneyFrame, UIPanels_Game, MailFrame)
- Retours : amount: number

### `PickupPlayerMoney(amount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (MoneyFrame, RestrictedAddOnEnvironment)
- Arguments : amount: WOWMONEY
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `ResetCursor()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 61 appels (UIPanels_Game, Collections, EncounterJournal)

### `SellCursorItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `SetCursor(name) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 23 appels (UIPanels_Game, SharedXML, PingUI)
- Arguments : name: cstring?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCursorByMode(mode) -> result`
- Statut : **verifie en jeu : present**
- Arguments : mode: Cursormode
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCursorHoveredItem(item)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : item: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCursorHoveredItemTradeItem(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCursorVirtualItem(itemInfo, cursorType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : itemInfo: ItemInfo; cursorType: UICursorType
- Restrictions : SecretArguments=AllowedWhenUntainted

