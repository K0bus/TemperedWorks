---
title: Ref API - C_MountJournal
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MountJournal` (namespace `C_MountJournal`) : 50 fonctions, 4 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MountJournal.ApplyMountEquipment(itemLocation) -> canContinue`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : itemLocation: ItemLocation
- Retours : canContinue: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.AreMountEquipmentEffectsSuppressed() -> areEffectsSuppressed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : areEffectsSuppressed: bool

### `C_MountJournal.ClearFanfare(mountID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : mountID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.ClearRecentFanfares()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

### `C_MountJournal.Dismiss()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

### `C_MountJournal.GetAllCreatureDisplayIDsForMountID(mountID) -> creatureDisplayIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerksProgram)
- Arguments : mountID: number
- Retours : creatureDisplayIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetAppliedMountEquipmentID() -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Retours : itemID: number?

### `C_MountJournal.GetCollectedDragonridingMounts() -> mountIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Tutorials)
- Retours : mountIDs: table<number>

### `C_MountJournal.GetCollectedFilterSetting(filterIndex) -> isChecked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections)
- Arguments : filterIndex: luaIndex
- Retours : isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetDisplayedMountAllCreatureDisplayInfo(mountIndex) -> allDisplayInfo`
- Statut : **verifie en jeu : present**
- Arguments : mountIndex: luaIndex
- Retours : allDisplayInfo: table<MountCreatureDisplayInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetDisplayedMountID(displayIndex) -> mountID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : displayIndex: luaIndex
- Retours : mountID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetDisplayedMountInfo(displayIndex) -> name, spellID, icon, isActive, isUsable, sourceType, isFavorite, isFactionSpecific, faction, shouldHideOnChar, isCollected, mountID, isSteadyFlight`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Collections)
- Arguments : displayIndex: luaIndex
- Retours : name: cstring; spellID: number; icon: fileID; isActive: bool; isUsable: bool; sourceType: number; isFavorite: bool; isFactionSpecific: bool; faction: PvPFaction?; shouldHideOnChar: bool; isCollected: bool; mountID: number; isSteadyFlight: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetDisplayedMountInfoExtra(mountIndex) -> creatureDisplayInfoID, description, source, isSelfMount, mountTypeID, uiModelSceneID, animID, spellVisualKitID, disablePlayerMountPreview`
- Statut : **verifie en jeu : present**
- Arguments : mountIndex: luaIndex
- Retours : creatureDisplayInfoID: number?; description: cstring; source: cstring; isSelfMount: bool; mountTypeID: number; uiModelSceneID: number; animID: number; spellVisualKitID: number; disablePlayerMountPreview: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetDynamicFlightModeSpellID() -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : spellID: number

### `C_MountJournal.GetIsFavorite(mountIndex) -> isFavorite, canSetFavorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : mountIndex: luaIndex
- Retours : isFavorite: bool; canSetFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountAllCreatureDisplayInfoByID(mountID) -> allDisplayInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : mountID: number
- Retours : allDisplayInfo: table<MountCreatureDisplayInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountEquipmentUnlockLevel() -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : level: number

### `C_MountJournal.GetMountFromItem(itemID) -> mountID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerChoice, UIPanels_Game)
- Arguments : itemID: number
- Retours : mountID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountFromSpell(spellID) -> mountID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : spellID: SpellIdentifier
- Retours : mountID: number?
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_MountJournal.GetMountIDs() -> mountIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : mountIDs: table<number>

### `C_MountJournal.GetMountInfoByID(mountID) -> name, spellID, icon, isActive, isUsable, sourceType, isFavorite, isFactionSpecific, faction, shouldHideOnChar, isCollected, mountID, isSteadyFlight`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (Collections, PerksProgram, RecruitAFriend)
- Arguments : mountID: number
- Retours : name: cstring; spellID: number; icon: fileID; isActive: bool; isUsable: bool; sourceType: number; isFavorite: bool; isFactionSpecific: bool; faction: PvPFaction?; shouldHideOnChar: bool; isCollected: bool; mountID: number; isSteadyFlight: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountInfoExtraByID(mountID) -> creatureDisplayInfoID, description, source, isSelfMount, mountTypeID, uiModelSceneID, animID, spellVisualKitID, disablePlayerMountPreview`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (PerksProgram, Collections, CatalogShopSharedUtil)
- Arguments : mountID: number
- Retours : creatureDisplayInfoID: number?; description: cstring; source: cstring; isSelfMount: bool; mountTypeID: number; uiModelSceneID: number; animID: number; spellVisualKitID: number; disablePlayerMountPreview: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountLink(spellID) -> mountCreatureDisplayInfoLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : spellID: number
- Retours : mountCreatureDisplayInfoLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetMountUsabilityByID(mountID, checkIndoors) -> isUsable, useError`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : mountID: number; checkIndoors: bool
- Retours : isUsable: bool; useError: cstring?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MountJournal.GetNumDisplayedMounts() -> numMounts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : numMounts: number

### `C_MountJournal.GetNumMounts() -> numMounts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : numMounts: number

### `C_MountJournal.GetNumMountsNeedingFanfare() -> numMountsNeedingFanfare`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MicroMenu)
- Retours : numMountsNeedingFanfare: number

### `C_MountJournal.HasDisplayableMount() -> hasMount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Collections)
- Retours : hasMount: bool

### `C_MountJournal.IsDragonridingUnlocked() -> isUnlocked`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player has unlocked the ability to switch between Skyriding and steady flight styles for flying mounts .
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : isUnlocked: bool

### `C_MountJournal.IsItemMountEquipment(itemLocation) -> isMountEquipment`
- Statut : **verifie en jeu : present**
- Role : Determines if the item is mount equipment based on its class and subclass.
- Usage dans l'UI Blizzard : 2 appels (Collections, UIPanels_Game)
- Arguments : itemLocation: ItemLocation
- Retours : isMountEquipment: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.IsMountEquipmentApplied() -> isApplied`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : isApplied: bool

### `C_MountJournal.IsSourceChecked(filterIndex) -> isChecked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : filterIndex: luaIndex
- Retours : isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.IsTypeChecked(filterIndex) -> isChecked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : filterIndex: luaIndex
- Retours : isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.IsUsingDefaultFilters() -> isUsingDefaultFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : isUsingDefaultFilters: bool

### `C_MountJournal.IsValidSourceFilter(filterIndex) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : filterIndex: luaIndex
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.IsValidTypeFilter(filterIndex) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials, Collections)
- Arguments : filterIndex: luaIndex
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.MountEquipmentAvailable() -> isMountEquipmentAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections)
- Retours : isMountEquipmentAvailable: bool

### `C_MountJournal.NeedsFanfare(mountID) -> needsFanfare`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Collections)
- Arguments : mountID: number
- Retours : needsFanfare: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.Pickup(displayIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : displayIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.PickupDynamicFlightMode()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)

### `C_MountJournal.SetAllSourceFilters(isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetAllTypeFilters(isChecked)`
- Statut : **verifie en jeu : present**
- Arguments : isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetCollectedFilterSetting(filterIndex, isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Collections, Tutorials)
- Arguments : filterIndex: luaIndex; isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetDefaultFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections, Tutorials)

### `C_MountJournal.SetIsFavorite(mountIndex, isFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : mountIndex: luaIndex; isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetSearch(searchValue)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : searchValue: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetSourceFilter(filterIndex, isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : filterIndex: luaIndex; isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SetTypeFilter(filterIndex, isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials, Collections)
- Arguments : filterIndex: luaIndex; isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SummonByID(mountID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : mountID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MountJournal.SwapDynamicFlightMode()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)

## Evenements

### `MOUNT_EQUIPMENT_APPLY_RESULT`
- Arguments : success: bool

### `MOUNT_JOURNAL_SEARCH_UPDATED`
- Arguments : aucun documente

### `MOUNT_JOURNAL_USABILITY_CHANGED`
- Arguments : aucun documente

### `NEW_MOUNT_ADDED`
- Arguments : mountID: number

## Types

### `MountCreatureDisplayInfo` (Structure)
- Champs : creatureDisplayID: number; isVisible: bool

### `MountInfo` (Structure)
- Champs : name: cstring; spellID: number; icon: fileID; isActive: bool; isUsable: bool; sourceType: number; isFavorite: bool; isFactionSpecific: bool; faction: PvPFaction?; shouldHideOnChar: bool; isCollected: bool; mountID: number; isSteadyFlight: bool

### `MountInfoExtra` (Structure)
- Champs : creatureDisplayInfoID: number?; description: cstring; source: cstring; isSelfMount: bool; mountTypeID: number; uiModelSceneID: number; animID: number; spellVisualKitID: number; disablePlayerMountPreview: bool

