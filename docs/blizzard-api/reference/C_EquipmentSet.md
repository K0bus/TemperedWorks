---
title: Ref API - C_EquipmentSet
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EquipmentSet` (namespace `C_EquipmentSet`) : 23 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EquipmentSet.AssignSpecToEquipmentSet(equipmentSetID, specIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : equipmentSetID: number; specIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.CanUseEquipmentSets() -> canUseEquipmentSets`
- Statut : **verifie en jeu : present**
- Retours : canUseEquipmentSets: bool

### `C_EquipmentSet.ClearIgnoredSlotsForSave()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)

### `C_EquipmentSet.CreateEquipmentSet(equipmentSetName, icon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : equipmentSetName: cstring; icon: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.DeleteEquipmentSet(equipmentSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : equipmentSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.EquipmentSetContainsLockedItems(equipmentSetID) -> hasLockedItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : equipmentSetID: number
- Retours : hasLockedItems: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetEquipmentSetAssignedSpec(equipmentSetID) -> specIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game)
- Arguments : equipmentSetID: number
- Retours : specIndex: luaIndex
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetEquipmentSetForSpec(specIndex) -> equipmentSetID`
- Statut : **verifie en jeu : present**
- Arguments : specIndex: luaIndex
- Retours : equipmentSetID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetEquipmentSetID(equipmentSetName) -> equipmentSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game, GamepadActionBars, FrameXML)
- Arguments : equipmentSetName: cstring
- Retours : equipmentSetID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetEquipmentSetIDs() -> equipmentSetIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : equipmentSetIDs: table<number>

### `C_EquipmentSet.GetEquipmentSetInfo(equipmentSetID) -> name, iconFileID, setID, isEquipped, numItems, numEquipped, numInInventory, numLost, numIgnored`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game, GamepadActionBars)
- Arguments : equipmentSetID: number
- Retours : name: string; iconFileID: number; setID: number; isEquipped: bool; numItems: number; numEquipped: number; numInInventory: number; numLost: number; numIgnored: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetIgnoredSlots(equipmentSetID) -> slotIgnored`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : equipmentSetID: number
- Retours : slotIgnored: table<bool>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetItemIDs(equipmentSetID) -> itemIDs`
- Statut : **verifie en jeu : present**
- Arguments : equipmentSetID: number
- Retours : itemIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetItemLocations(equipmentSetID) -> locations`
- Statut : **verifie en jeu : present**
- Arguments : equipmentSetID: number
- Retours : locations: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.GetNumEquipmentSets() -> numEquipmentSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : numEquipmentSets: number

### `C_EquipmentSet.IgnoreSlotForSave(slot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game)
- Arguments : slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.IsSlotIgnoredForSave(slot) -> isSlotIgnored`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : isSlotIgnored: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.ModifyEquipmentSet(equipmentSetID, newName, newIcon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : equipmentSetID: number; newName: cstring; newIcon: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.PickupEquipmentSet(equipmentSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RestrictedAddOnEnvironment, UIPanels_Game)
- Arguments : equipmentSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.SaveEquipmentSet(equipmentSetID, icon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : equipmentSetID: number; icon: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.UnassignEquipmentSetSpec(equipmentSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : equipmentSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.UnignoreSlotForSave(slot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EquipmentSet.UseEquipmentSet(equipmentSetID) -> setWasEquipped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, ChatFrameBase)
- Arguments : equipmentSetID: number
- Retours : setWasEquipped: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `EQUIPMENT_SETS_CHANGED`
- Arguments : aucun documente

### `EQUIPMENT_SWAP_FINISHED`
- Arguments : result: bool; setID: number?

### `EQUIPMENT_SWAP_PENDING`
- Arguments : aucun documente

### `TRANSMOG_CUSTOM_SETS_CHANGED`
- Arguments : aucun documente

