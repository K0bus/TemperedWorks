---
title: Ref API - C_Cursor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Cursor` (namespace `C_Cursor`) : 1 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Cursor.GetCursorItem() -> item`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 25 appels (RuneforgeUI, ItemInteractionUI, AuctionHouseUI)
- Retours : item: ItemLocation
- Restrictions : MayReturnNothing

## Evenements

### `BATTLE_PET_CURSOR_CLEAR`
- Arguments : aucun documente

### `CURSOR_CHANGED`
- Arguments : isDefault: bool; newCursorType: UICursorType; oldCursorType: UICursorType; oldCursorVirtualID: number

### `MOUNT_CURSOR_CLEAR`
- Arguments : aucun documente

### `WORLD_CURSOR_TOOLTIP_UPDATE`
- Role : Sends an update when the mouse enters or leaves something in-world (object, unit, etc) that should display a tooltip
- Arguments : anchorType: WorldCursorAnchorType

