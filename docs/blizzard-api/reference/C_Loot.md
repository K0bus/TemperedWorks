---
title: Ref API - C_Loot
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Loot` (namespace `C_Loot`) : 2 fonctions, 37 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Loot.GetLootRollDuration(rollID) -> duration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : rollID: number
- Retours : duration: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Loot.IsLegacyLootModeEnabled() -> isLegacyLootModeEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : isLegacyLootModeEnabled: bool

## Evenements

### `AZERITE_EMPOWERED_ITEM_LOOTED`
- Arguments : itemLink: cstring

### `BONUS_ROLL_ACTIVATE`
- Arguments : aucun documente

### `BONUS_ROLL_DEACTIVATE`
- Arguments : aucun documente

### `BONUS_ROLL_FAILED`
- Arguments : aucun documente

### `BONUS_ROLL_RESULT`
- Arguments : typeIdentifier: cstring; itemLink: cstring; quantity: number; specID: number; sex: number; personalLootToast: bool; currencyID: number?; isSecondaryResult: bool; corrupted: bool

### `BONUS_ROLL_STARTED`
- Arguments : aucun documente

### `CANCEL_ALL_LOOT_ROLLS`
- Arguments : aucun documente

### `CANCEL_LOOT_ROLL`
- Arguments : rollID: number

### `CONFIRM_DISENCHANT_ROLL`
- Arguments : rollID: number; rollType: number

### `CONFIRM_LOOT_ROLL`
- Arguments : rollID: number; rollType: number; confirmReason: cstring

### `ENCOUNTER_LOOT_RECEIVED`
- Arguments : encounterID: number; itemID: number; itemLink: cstring; quantity: number; itemName: cstring; fileName: cstring

### `GARRISON_MISSION_BONUS_ROLL_LOOT`
- Arguments : itemID: number; quantity: number

### `ITEM_PUSH`
- Arguments : bagSlot: luaIndex; iconFileID: number

### `LEGACY_LOOT_RULES_CHANGED`
- Arguments : isLegacyLootModeEnabled: bool

### `LOOT_BIND_CONFIRM`
- Arguments : lootSlot: luaIndex

### `LOOT_CLOSED`
- Arguments : aucun documente

### `LOOT_ITEM_AVAILABLE`
- Arguments : itemTooltip: cstring; lootHandle: number

### `LOOT_ITEM_ROLL_WON`
- Arguments : itemLink: cstring; rollQuantity: number; rollType: number; roll: number; upgraded: bool

### `LOOT_OPENED`
- Arguments : autoLoot: bool; isFromItem: bool

### `LOOT_READY`
- Arguments : autoloot: bool

### `LOOT_ROLLS_COMPLETE`
- Arguments : lootHandle: number

### `LOOT_SLOT_CHANGED`
- Arguments : lootSlot: luaIndex

### `LOOT_SLOT_CLEARED`
- Arguments : lootSlot: luaIndex

### `MAIN_SPEC_NEED_ROLL`
- Arguments : rollID: number; roll: number; isWinning: bool

### `OPEN_MASTER_LOOT_LIST`
- Arguments : aucun documente

### `PET_BATTLE_LOOT_RECEIVED`
- Arguments : typeIdentifier: cstring; itemLink: cstring; quantity: number

### `PLAYER_LOOT_SPEC_UPDATED`
- Arguments : aucun documente

### `QUEST_CURRENCY_LOOT_RECEIVED`
- Arguments : questID: number; currencyId: number; quantity: number

### `QUEST_LOOT_RECEIVED`
- Arguments : questID: number; itemLink: cstring; quantity: number

### `SHOW_LOOT_TOAST`
- Arguments : typeIdentifier: cstring; itemLink: cstring; quantity: number; specID: number; sex: number; personalLootToast: bool; toastMethod: number; lessAwesome: bool; upgraded: bool; corrupted: bool

### `SHOW_LOOT_TOAST_LEGENDARY_LOOTED`
- Arguments : itemLink: cstring

### `SHOW_LOOT_TOAST_UPGRADE`
- Arguments : itemLink: cstring; quantity: number; specID: number; sex: number; baseQuality: number; personalLootToast: bool; lessAwesome: bool

### `SHOW_PVP_FACTION_LOOT_TOAST`
- Arguments : typeIdentifier: cstring; itemLink: cstring; quantity: number; specID: number; sex: number; personalLootToast: bool; lessAwesome: bool

### `SHOW_RATED_PVP_REWARD_TOAST`
- Arguments : typeIdentifier: cstring; itemLink: cstring; quantity: number; specID: number; sex: number; personalLootToast: bool; lessAwesome: bool

### `START_LOOT_ROLL`
- Arguments : rollID: number; rollTime: number; lootHandle: number?

### `TRIAL_CAP_REACHED_MONEY`
- Arguments : aucun documente

### `UPDATE_MASTER_LOOT_LIST`
- Arguments : aucun documente

