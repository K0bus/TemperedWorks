---
title: Ref API - C_TransmogOutfitInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TransmogOutfitInfo` (namespace `C_TransmogOutfitInfo`) : 67 fonctions, 8 evenements, 12 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TransmogOutfitInfo.AddNewOutfit(name, icon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : name: cstring; icon: fileID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.CanPlayerTransmogSlot(slot) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ChangeDisplayedOutfit(outfitID, trigger, toggleLock, allowRemoveOutfit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, PlayerSpells)
- Arguments : outfitID: number; trigger: TransmogSituationTrigger; toggleLock: bool; allowRemoveOutfit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ChangeToOutfit(playerFacingOutfitIndex, allowRemoveOutfit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, ChatFrameBase)
- Arguments : playerFacingOutfitIndex: number; allowRemoveOutfit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ChangeViewedOutfit(outfitID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : outfitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ClearAllPendingSituations()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)

### `C_TransmogOutfitInfo.ClearAllPendingTransmogs()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)

### `C_TransmogOutfitInfo.ClearDisplayedOutfit(trigger, toggleLock)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : trigger: TransmogSituationTrigger; toggleLock: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ClearOutfit()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, ChatFrameBase)

### `C_TransmogOutfitInfo.CommitAndApplyAllPending(useAvailableDiscount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Transmog)
- Arguments : useAvailableDiscount: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.CommitOutfitInfo(outfitID, name, icon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : outfitID: number; name: cstring; icon: fileID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.CommitPendingSituations()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)

### `C_TransmogOutfitInfo.GetActiveOutfitID() -> outfitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : outfitID: number

### `C_TransmogOutfitInfo.GetAllSlotLocationInfo() -> appearanceSlotInfo, illusionSlotInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Retours : appearanceSlotInfo: table<TransmogOutfitSlotInfo>; illusionSlotInfo: table<TransmogOutfitSlotInfo>
- Restrictions : MayReturnNothing

### `C_TransmogOutfitInfo.GetAllTransmogOutfitOptionSheatheCategoryInfo(imaID) -> categoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : imaID: number
- Retours : categoryInfo: table<TransmogOutfitOptionSheatheCategoryInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetCollectionInfoForSlotAndOption(slot, option, collectionType) -> collectionInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption; collectionType: TransmogCollectionType
- Retours : collectionInfo: TransmogOutfitCollectionInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID() -> outfitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Transmog)
- Retours : outfitID: number

### `C_TransmogOutfitInfo.GetEquippedSlotOptionFromTransmogSlot(slot) -> option`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : option: TransmogOutfitSlotOption
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetIllusionDefaultIMAIDForCollectionType(collectionType) -> imaID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : collectionType: TransmogCollectionType
- Retours : imaID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetItemModifiedAppearanceEffectiveCategory(imaID) -> categoryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : imaID: number
- Retours : categoryID: TransmogCollectionType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetLinkedSlotInfo(slot) -> linkedSlotInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Transmog, TransmogShared)
- Arguments : slot: TransmogOutfitSlot
- Retours : linkedSlotInfo: TransmogOutfitLinkedSlotInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetMaxNumberOfTotalOutfitsForSource(source) -> maxOutfitCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : source: TransmogOutfitEntrySource
- Retours : maxOutfitCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetMaxNumberOfUsableOutfits() -> maxOutfitCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : maxOutfitCount: number

### `C_TransmogOutfitInfo.GetNextOutfitCost() -> outfitCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : outfitCost: BigUInteger

### `C_TransmogOutfitInfo.GetNumberOfOutfitsUnlockedForSource(source) -> unlockedOutfitCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : source: TransmogOutfitEntrySource
- Retours : unlockedOutfitCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOptionsForSlot(slot) -> options, artifactOptions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : options: table<TransmogOutfitOptionInfo>; artifactOptions: table<TransmogOutfitOptionInfo>?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOutfitInfo(outfitID) -> outfitInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (RestrictedAddOnEnvironment, GamepadActionBars, PlayerSpells)
- Arguments : outfitID: number
- Retours : outfitInfo: TransmogOutfitEntryInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOutfitInfoByName(name) -> outfitInfo`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring
- Retours : outfitInfo: TransmogOutfitEntryInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOutfitInfoByPlayerFacingIndex(playerFacingOutfitIndex) -> outfitInfo`
- Statut : **verifie en jeu : present**
- Arguments : playerFacingOutfitIndex: number
- Retours : outfitInfo: TransmogOutfitEntryInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOutfitSituation(option) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : option: TransmogSituationOption
- Retours : value: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetOutfitSituationsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : enabled: bool

### `C_TransmogOutfitInfo.GetOutfitsInfo() -> outfitsInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PlayerSpells, Transmog)
- Retours : outfitsInfo: table<TransmogOutfitEntryInfo>
- Restrictions : MayReturnNothing

### `C_TransmogOutfitInfo.GetPendingTransmogCost() -> cost, modifierFlags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Transmog)
- Retours : cost: BigUInteger; modifierFlags: number
- Restrictions : MayReturnNothing

### `C_TransmogOutfitInfo.GetSecondarySlotState(slot, option) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption
- Retours : state: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetSetSourcesForSlot(transmogSetID, slot) -> sources`
- Statut : **verifie en jeu : present**
- Arguments : transmogSetID: number; slot: TransmogOutfitSlot
- Retours : sources: table<AppearanceSourceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetSlotGroupInfo() -> slotGroups`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : slotGroups: table<TransmogOutfitSlotGroup>
- Restrictions : MayReturnNothing

### `C_TransmogOutfitInfo.GetSourceIDsForSlot(transmogSetID, slot) -> sources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : transmogSetID: number; slot: TransmogOutfitSlot
- Retours : sources: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType(inventoryType) -> slot`
- Statut : **verifie en jeu : present**
- Arguments : inventoryType: luaIndex
- Retours : slot: TransmogOutfitSlot
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot(inventorySlot) -> slot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TransmogShared, Transmog)
- Arguments : inventorySlot: InventorySlots
- Retours : slot: TransmogOutfitSlot
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions() -> categoryData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : categoryData: table<TransmogSituationCategory>
- Restrictions : MayReturnNothing

### `C_TransmogOutfitInfo.GetUnassignedAtlasForSlot(slot) -> atlas`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : atlas: textureAtlas
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetUnassignedDisplayAtlasForSlot(slot) -> atlas`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : atlas: textureAtlas
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.GetViewedOutfitSlotInfo(slot, type, option) -> slotInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; type: TransmogType; option: TransmogOutfitSlotOption
- Retours : slotInfo: ViewedTransmogOutfitSlotInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.HasPendingOutfitSituations() -> hasPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : hasPending: bool

### `C_TransmogOutfitInfo.HasPendingOutfitTransmogs() -> hasPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : hasPending: bool

### `C_TransmogOutfitInfo.InTransmogEvent() -> inTransmogEvent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Transmog)
- Retours : inTransmogEvent: bool

### `C_TransmogOutfitInfo.IsEquippedGearOutfitDisplayed() -> isDisplayed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Retours : isDisplayed: bool

### `C_TransmogOutfitInfo.IsEquippedGearOutfitLocked() -> isLocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, ActionBar)
- Retours : isLocked: bool

### `C_TransmogOutfitInfo.IsLockedOutfit(outfitID) -> isLocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, ActionBar)
- Arguments : outfitID: number
- Retours : isLocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.IsSlotWeaponSlot(slot) -> isWeaponSlot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : isWeaponSlot: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.IsTransmogEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : enabled: bool

### `C_TransmogOutfitInfo.IsUsableDiscountAvailable() -> isAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Transmog)
- Retours : isAvailable: bool

### `C_TransmogOutfitInfo.IsValidTransmogOutfitName(name) -> isApproved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : name: cstring
- Retours : isApproved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.PickupOutfit(outfitID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Transmog, PlayerSpells)
- Arguments : outfitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.ResetOutfitSituations()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)

### `C_TransmogOutfitInfo.RevertPendingTransmog(slot, type, option)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; type: TransmogType; option: TransmogOutfitSlotOption
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetOutfitSituationsEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetOutfitToCustomSet(transmogCustomSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : transmogCustomSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetOutfitToOutfit(outfitID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : outfitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetOutfitToSet(transmogSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : transmogSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetPendingTransmog(slot, type, option, transmogID, displayType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; type: TransmogType; option: TransmogOutfitSlotOption; transmogID: number; displayType: TransmogOutfitDisplayType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetPendingTransmogSheatheCategory(slot, option, category)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption; category: TransmogOutfitSlotOptionSheatheCategory
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetSecondarySlotState(slot, option, state)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption; state: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SetViewedOptionForSlot(slot, option)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.SlotHasSecondary(slot) -> hasSecondary`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : slot: TransmogOutfitSlot
- Retours : hasSecondary: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogOutfitInfo.TransmogEventActive() -> transmogEventActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : transmogEventActive: bool

### `C_TransmogOutfitInfo.UpdatePendingSituation(option, value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Transmog)
- Arguments : option: TransmogSituationOption; value: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `TRANSMOG_DISPLAYED_OUTFIT_CHANGED`
- Arguments : aucun documente

### `TRANSMOG_OUTFITS_CHANGED`
- Arguments : newOutfitID: number?

### `VIEWED_TRANSMOG_OUTFIT_CHANGED`
- Arguments : aucun documente

### `VIEWED_TRANSMOG_OUTFIT_SECONDARY_SLOTS_CHANGED`
- Arguments : aucun documente

### `VIEWED_TRANSMOG_OUTFIT_SITUATIONS_CHANGED`
- Arguments : aucun documente

### `VIEWED_TRANSMOG_OUTFIT_SLOT_OPTION_CHANGED`
- Arguments : slot: TransmogOutfitSlot; option: TransmogOutfitSlotOption

### `VIEWED_TRANSMOG_OUTFIT_SLOT_REFRESH`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `VIEWED_TRANSMOG_OUTFIT_SLOT_SAVE_SUCCESS`
- Arguments : slot: TransmogOutfitSlot; type: TransmogType; option: TransmogOutfitSlotOption

## Types

### `TransmogOutfitCollectionInfo` (Structure)
- Champs : name: cstring; isWeapon: bool; canHaveIllusions: bool

### `TransmogOutfitEntryInfo` (Structure)
- Champs : outfitID: number; name: string; situationCategories: table<cstring>; icon: fileID; isEventOutfit: bool; isDisabled: bool; playerFacingOutfitIndex: number

### `TransmogOutfitLinkedSlotInfo` (Structure)
- Champs : primarySlotInfo: TransmogOutfitSlotInfo; secondarySlotInfo: TransmogOutfitSlotInfo

### `TransmogOutfitOptionInfo` (Structure)
- Champs : type: TransmogOutfitSlotOption; name: cstring; enabled: bool

### `TransmogOutfitOptionSheatheCategoryInfo` (Structure)
- Champs : sheatheCategory: TransmogOutfitSlotOptionSheatheCategory; categoryName: cstring

### `TransmogOutfitSlotGroup` (Structure)
- Champs : position: TransmogOutfitSlotPosition; appearanceSlotInfo: table<TransmogOutfitSlotInfo>; illusionSlotInfo: table<TransmogOutfitSlotInfo>

### `TransmogOutfitSlotInfo` (Structure)
- Champs : slot: TransmogOutfitSlot; type: TransmogType; collectionType: TransmogCollectionType; slotName: cstring; isSecondary: bool

### `TransmogSituationCategory` (Structure)
- Champs : triggerID: number; name: cstring; description: cstring; isRadioButton: bool; groupData: table<TransmogSituationGroup>

### `TransmogSituationGroup` (Structure)
- Champs : groupID: number; secondaryID: number; optionData: table<TransmogSituationOptionData>

### `TransmogSituationOption` (Structure)
- Champs : situationID: number; specID: number; loadoutID: number; equipmentSetID: number

### `TransmogSituationOptionData` (Structure)
- Champs : name: cstring; value: bool; option: TransmogSituationOption

### `ViewedTransmogOutfitSlotInfo` (Structure)
- Champs : transmogID: number; displayType: TransmogOutfitDisplayType; isTransmogrified: bool; hasPending: bool; isPendingCollected: bool; canTransmogrify: bool; warning: TransmogOutfitSlotWarning; warningText: cstring; error: TransmogOutfitSlotError; errorText: cstring; texture: fileID?; sheatheCategory: TransmogOutfitSlotOptionSheatheCategory

