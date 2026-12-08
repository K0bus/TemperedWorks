---
title: Ref API - C_PaperDollInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PaperDollInfo` (namespace `C_PaperDollInfo`) : 21 fonctions, 23 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PaperDollInfo.AmmoNeeded() -> ammoNeeded`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : ammoNeeded: bool

### `C_PaperDollInfo.CanAutoEquipCursorItem() -> canAutoEquip`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : canAutoEquip: bool

### `C_PaperDollInfo.CancelTemporaryEnchantment(slot)`
- Statut : **verifie en jeu : present**
- Role : Cancels active temporary enchantments on inventory slot items. Imbue enchants take priority over temporary enchants.
- Usage dans l'UI Blizzard : 3 appels (FrameXML, AuraContainer, Deprecated)
- Arguments : slot: LuaInventorySlot
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.CursorCanGoInSlot(slotIndex) -> canOccupySlot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, FrameXML)
- Arguments : slotIndex: luaIndex
- Retours : canOccupySlot: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetArmorEffectiveness(armor, attackerLevel) -> effectiveness`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : armor: number; attackerLevel: number
- Retours : effectiveness: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetArmorEffectivenessAgainstTarget(armor) -> effectiveness`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : armor: number
- Retours : effectiveness: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetInspectAzeriteItemEmpoweredChoices(unit, equipmentSlotIndex) -> azeritePowerIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (InspectUI)
- Arguments : unit: UnitToken; equipmentSlotIndex: luaIndex
- Retours : azeritePowerIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetInspectGuildInfo(unitString) -> achievementPoints, numMembers, guildName, realmName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (InspectUI)
- Arguments : unitString: string
- Retours : achievementPoints: number; numMembers: number; guildName: string; realmName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetInspectItemLevel(unit) -> equippedItemLevel`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : equippedItemLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetInspectRatedBGBlitzData() -> ratedBGBlitzData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (InspectUI)
- Retours : ratedBGBlitzData: InspectPVPData

### `C_PaperDollInfo.GetInspectRatedBGData() -> ratedBGData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (InspectUI)
- Retours : ratedBGData: InspectRatedBGData

### `C_PaperDollInfo.GetInspectRatedSoloShuffleData() -> ratedSoloShuffleData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (InspectUI)
- Retours : ratedSoloShuffleData: InspectPVPData

### `C_PaperDollInfo.GetInventorySlotInfo(slotName) -> invSlot, slotTexture, checkRelic`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (Collections, UIPanels_Game, SharedXMLGame)
- Arguments : slotName: cstring
- Retours : invSlot: number; slotTexture: fileID; checkRelic: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetInventorySlotInfoForInvSlot(invSlotValue) -> invSlot, slotTexture, checkRelic, slotName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Arguments : invSlotValue: number
- Retours : invSlot: number; slotTexture: fileID; checkRelic: bool; slotName: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetMinItemLevel() -> minItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : minItemLevel: number?

### `C_PaperDollInfo.GetStaggerPercentage(unit) -> stagger, staggerAgainstTarget`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : stagger: number; staggerAgainstTarget: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot) -> enchantInfo`
- Statut : **verifie en jeu : present**
- Role : Queries information about active temporary enchants on inventory slot items. Imbue enchants take priority over temporary enchants.
- Usage dans l'UI Blizzard : 8 appels (RestrictedAddOnEnvironment, AuraContainer, Deprecated)
- Arguments : slot: LuaInventorySlot
- Retours : enchantInfo: TemporaryItemEnchantInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.IsInventorySlotEnabled(slotName) -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : slotName: stringView
- Retours : isEnabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PaperDollInfo.IsRangedSlotShown() -> isShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Transmog, UIPanels_Game, TransmogShared)
- Retours : isShown: bool

### `C_PaperDollInfo.OffhandHasShield() -> offhandHasShield`
- Statut : **verifie en jeu : present**
- Retours : offhandHasShield: bool

### `C_PaperDollInfo.OffhandHasWeapon() -> offhandHasWeapon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DurabilityFrame)
- Retours : offhandHasWeapon: bool

## Evenements

### `AVOIDANCE_UPDATE`
- Arguments : aucun documente

### `CHARACTER_POINTS_CHANGED`
- Arguments : change: number

### `CHARACTER_UPGRADE_SPELL_TIER_SET`
- Arguments : tierIndex: number

### `COMBAT_RATING_UPDATE`
- Arguments : aucun documente

### `DISABLE_XP_GAIN`
- Arguments : aucun documente

### `ENABLE_XP_GAIN`
- Arguments : aucun documente

### `EQUIP_BIND_CONFIRM`
- Arguments : slot: number; itemLocation: ItemLocation

### `INSPECT_HONOR_UPDATE`
- Arguments : aucun documente

### `INSPECT_READY`
- Arguments : inspecteeGUID: WOWGUID

### `LIFESTEAL_UPDATE`
- Arguments : aucun documente

### `MASTERY_UPDATE`
- Arguments : aucun documente

### `PET_STATS_UPDATE`
- Arguments : aucun documente

### `PLAYER_AVG_ITEM_LEVEL_UPDATE`
- Arguments : aucun documente

### `PLAYER_EQUIPMENT_CHANGED`
- Arguments : equipmentSlot: number; hasCurrent: bool

### `PROFESSION_EQUIPMENT_CHANGED`
- Arguments : skillLineID: number; isTool: bool

### `PVP_POWER_UPDATE`
- Arguments : aucun documente

### `SPEED_UPDATE`
- Arguments : aucun documente

### `SPELL_POWER_CHANGED`
- Arguments : aucun documente

### `STURDINESS_UPDATE`
- Arguments : aucun documente

### `UPDATE_FACTION`
- Arguments : aucun documente

### `UPDATE_INVENTORY_ALERTS`
- Arguments : aucun documente

### `UPDATE_INVENTORY_DURABILITY`
- Arguments : aucun documente

### `WEAPON_SLOT_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `InspectGuildInfo` (Structure)
- Champs : achievementPoints: number; numMembers: number; guildName: string; realmName: string

### `InspectPVPData` (Structure)
- Champs : rating: number; gamesWon: number; gamesPlayed: number; roundsWon: number; roundsPlayed: number

### `InspectRatedBGData` (Structure)
- Champs : rating: number; played: number; won: number

### `TemporaryItemEnchantInfo` (Structure)
- Champs : enchantID: number; remainingTimeMs: number; chargesRemaining: number; hasExpirationTime: bool

