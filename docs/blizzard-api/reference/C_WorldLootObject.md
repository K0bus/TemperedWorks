---
title: Ref API - C_WorldLootObject
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WorldLootObject` (namespace `C_WorldLootObject`) : 8 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_WorldLootObject.DoesSlotMatchInventoryType(slot, inventoryType) -> matches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : slot: number; inventoryType: InventoryType
- Retours : matches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.GetWorldLootObjectDistanceSquared(unitToken) -> distanceSquared`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitToken
- Retours : distanceSquared: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.GetWorldLootObjectInfo(unitToken) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : unitToken: UnitToken
- Retours : info: WorldLootObjectInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.GetWorldLootObjectInfoByGUID(objectGUID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SpellPickUpIndicator, ActionBar)
- Arguments : objectGUID: WOWGUID
- Retours : info: WorldLootObjectInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.IsWorldLootObject(unitToken) -> isWorldLootObject`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIWidgets)
- Arguments : unitToken: UnitToken
- Retours : isWorldLootObject: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.IsWorldLootObjectByGUID(guid) -> isWorldLootObject`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : guid: WOWGUID
- Retours : isWorldLootObject: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.IsWorldLootObjectInRange(unitToken) -> isWorldLootObjectInRange`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (WorldLootObjectList, UIWidgets)
- Arguments : unitToken: UnitToken
- Retours : isWorldLootObjectInRange: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WorldLootObject.OnWorldLootObjectClick(unitToken, isLeftClick)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIWidgets)
- Arguments : unitToken: UnitToken; isLeftClick: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `WORLD_LOOT_OBJECT_INFO_UPDATED`
- Arguments : guid: WOWGUID

## Types

### `WorldLootObjectInfo` (Structure)
- Champs : inventoryType: InventoryType; atMaxQuality: bool; isUpgrade: bool

