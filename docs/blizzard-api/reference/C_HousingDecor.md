---
title: Ref API - C_HousingDecor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingDecorUI` (namespace `C_HousingDecor`) : 35 fonctions, 11 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingDecor.AnyDecorPlacedInRoom(roomGUID) -> isPlaced`
- Statut : **verifie en jeu : present**
- Role : Returns true if any decor objects are placed in a given room
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID
- Retours : isPlaced: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.CancelActiveEditing()`
- Statut : **verifie en jeu : present**
- Role : Cancels all in-progress editing of the selected target, which will reset any unsaved changes and deselect the active target

### `C_HousingDecor.CommitDecorMovement()`
- Statut : **verifie en jeu : present**
- Role : Attempt to save the changes made to the currently selected decor instance

### `C_HousingDecor.EnterPreviewState()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingDecor.ExitPreviewState()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingDecor.GetAllMaxPlacementBudgets() -> interiorMaxBudgets, exteriorMaxBudgets`
- Statut : **verifie en jeu : present**
- Role : Returns the interior and exterior max decor placement budgets for the current owned house interior or plot; Can be increased via house level
- Retours : interiorMaxBudgets: table<number>?; exteriorMaxBudgets: table<number>?

### `C_HousingDecor.GetAllPlacedDecor() -> placedDecor`
- Statut : **verifie en jeu : present**
- Role : Placed Decor List APIs currently restricted due to being potentially very expensive operations, may be reworked & opened up in the future
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : placedDecor: table<HousingDecorInstanceListEntry>
- Restrictions : HasRestrictions

### `C_HousingDecor.GetAllSpentPlacementBudgets() -> interiorSpentBudgets, exteriorSpentBudgets`
- Statut : **verifie en jeu : present**
- Role : Returns how much of the interior and exterior placement budgets for the current owned house interior or plot's decor budget have been spent
- Retours : interiorSpentBudgets: table<number>?; exteriorSpentBudgets: table<number>?

### `C_HousingDecor.GetDecorAssignedPetName(decorGUID) -> name`
- Statut : **verifie en jeu : present**
- Role : Returns pet name for the placed decor instance associated with the passed Decor GUID, if there is one
- Usage dans l'UI Blizzard : 4 appels (HouseEditor)
- Arguments : decorGUID: WOWGUID
- Retours : name: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetDecorCanAttachPet(decorID) -> canAttachPet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : decorID: number
- Retours : canAttachPet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetDecorHyperlink(decorID) -> hyperLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates, HousingBlueprint)
- Arguments : decorID: number
- Retours : hyperLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetDecorIcon(decorID) -> icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : decorID: number
- Retours : icon: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetDecorInstanceInfoForGUID(decorGUID) -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance associated with the passed Decor GUID, if there is one
- Usage dans l'UI Blizzard : 4 appels (HouseEditor, HousingTutorials, HousingInspectModeUI)
- Arguments : decorGUID: WOWGUID
- Retours : info: HousingDecorInstanceInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetDecorName(decorID) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : decorID: number
- Retours : name: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.GetHoveredDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance currently being hovered, if there is one
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingDecor.GetMaxPetPlacementBudget() -> maxBudget`
- Statut : **verifie en jeu : present**
- Role : Returns the max pet decor placement budget for the current owned house interior or plot
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingTemplates)
- Retours : maxBudget: number?

### `C_HousingDecor.GetMaxPlacementBudget() -> maxBudget`
- Statut : **verifie en jeu : present**
- Role : Returns the max decor placement budget for the current owned house interior or plot; Can be increased via house level
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates, HouseEditor)
- Retours : maxBudget: number?

### `C_HousingDecor.GetNumDecorPlaced() -> numPlaced`
- Statut : **verifie en jeu : present**
- Role : Returns the number of individual decor objects placed in the current house or plot; This is NOT the value used in placement budget calculations, see GetSpentPlacementBudget for that
- Retours : numPlaced: number

### `C_HousingDecor.GetNumPreviewDecor() -> numDecor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingTemplates, HousingEventHandler, HouseEditor)
- Retours : numDecor: number

### `C_HousingDecor.GetSelectedDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance that's currently selected, if there is one
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingDecor.GetSpentPetPlacementBudget() -> totalCost`
- Statut : **verifie en jeu : present**
- Role : Returns how much of the current owned house interior or plot's pet decor placement budget has been spent
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingTemplates)
- Retours : totalCost: number?

### `C_HousingDecor.GetSpentPlacementBudget() -> totalCost`
- Statut : **verifie en jeu : present**
- Role : Returns how much of the current owned house interior or plot's decor placement budget has been spent; Different kinds of decor take up different budget amounts, so this value isn't an individual decor count, see GetNumDecorPlaced for that
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates, HouseEditor)
- Retours : totalCost: number?

### `C_HousingDecor.HasMaxPlacementBudget() -> hasMaxBudget`
- Statut : **verifie en jeu : present**
- Role : Returns whether there's a max decor placement budget available and active for the current player, in the current house interior or plot
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Retours : hasMaxBudget: bool

### `C_HousingDecor.IsDecorSelected() -> hasSelectedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently selected
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler)
- Retours : hasSelectedDecor: bool

### `C_HousingDecor.IsGridVisible() -> gridVisible`
- Statut : **verifie en jeu : present**
- Retours : gridVisible: bool

### `C_HousingDecor.IsHouseExteriorDoorHovered() -> isHouseExteriorDoorHovered`
- Statut : **verifie en jeu : present**
- Role : Returns true if the entry door of the house's exterior is currently being hovered
- Retours : isHouseExteriorDoorHovered: bool

### `C_HousingDecor.IsHouseExteriorHovered() -> isHouseExteriorHovered`
- Statut : **verifie en jeu : present**
- Role : Returns true if the house's exterior is currently being hovered
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : isHouseExteriorHovered: bool

### `C_HousingDecor.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently being hovered
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : isHoveringDecor: bool

### `C_HousingDecor.IsModeDisabledForPreviewState(mode) -> isModeDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HouseEditor)
- Arguments : mode: HouseEditorMode
- Retours : isModeDisabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.IsPreviewState() -> isPreviewState`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (HousingTemplates, HouseEditor)
- Retours : isPreviewState: bool

### `C_HousingDecor.RemovePlacedDecorEntry(decorGUID)`
- Statut : **verifie en jeu : present**
- Role : Placed Decor List APIs currently restricted due to being potentially very expensive operations, may be reworked & opened up in the future
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : decorGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.RemoveSelectedDecor()`
- Statut : **verifie en jeu : present**
- Role : Attempt to return the currently selected decor instance back to the house chest
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HouseEditor)

### `C_HousingDecor.SetGridVisible(gridVisible)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Arguments : gridVisible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.SetPlacedDecorEntryHovered(decorGUID, hovered)`
- Statut : **verifie en jeu : present**
- Role : Placed Decor List APIs currently restricted due to being potentially very expensive operations, may be reworked & opened up in the future
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Arguments : decorGUID: WOWGUID; hovered: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingDecor.SetPlacedDecorEntrySelected(decorGUID, selected)`
- Statut : **verifie en jeu : present**
- Role : Placed Decor List APIs currently restricted due to being potentially very expensive operations, may be reworked & opened up in the future
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : decorGUID: WOWGUID; selected: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSE_DECOR_ADDED_TO_CHEST`
- Arguments : decorGUID: WOWGUID; decorID: number

### `HOUSE_EXTERIOR_POSITION_FAILURE`
- Arguments : housingResult: HousingResult

### `HOUSE_EXTERIOR_POSITION_SUCCESS`
- Arguments : aucun documente

### `HOUSING_DECOR_GRID_VISIBILITY_STATUS_CHANGED`
- Arguments : isGridVisible: bool

### `HOUSING_DECOR_PLACE_FAILURE`
- Arguments : housingResult: HousingResult

### `HOUSING_DECOR_PLACE_SUCCESS`
- Arguments : decorGUID: WOWGUID; size: HousingCatalogEntrySize; isNew: bool; isPreview: bool

### `HOUSING_DECOR_PREVIEW_STATE_CHANGED`
- Arguments : isPreviewState: bool

### `HOUSING_DECOR_REMOVED`
- Arguments : decorGUID: WOWGUID

### `HOUSING_DECOR_SELECT_RESPONSE`
- Arguments : result: HousingResult

### `HOUSING_NEW_DECOR_PLACE_COMPLETE`
- Arguments : decorGUID: WOWGUID

### `HOUSING_NUM_DECOR_PLACED_CHANGED`
- Arguments : aucun documente

## Types

### `LightRadiusIndicatorType` (Enumeration)
- Valeurs : Always=0, Overlap=1, Never=2

### `HousingDecorInstanceListEntry` (Structure)
- Role : Smaller structs with the minimum fields from HousingDecorInstanceInfo needed to identify/display a slim list of placed decor
- Champs : decorGUID: WOWGUID; name: cstring

