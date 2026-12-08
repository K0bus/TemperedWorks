---
title: Ref API - C_HousingExpertMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingExpertModeUI` (namespace `C_HousingExpertMode`) : 18 fonctions, 6 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingExpertMode.CancelActiveEditing()`
- Statut : **verifie en jeu : present**
- Role : Cancels all in-progress editing of the selected target, which will reset any unsaved changes and deselect the active target; Will not reset any already-applied changes
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingExpertMode.CommitDecorMovement()`
- Statut : **verifie en jeu : present**
- Role : Attempt to save the changes made to the currently selected decor instance

### `C_HousingExpertMode.CommitHouseExteriorPosition()`
- Statut : **verifie en jeu : present**
- Role : Attempt to save the changes made to the House Exterior's position within the plot

### `C_HousingExpertMode.GetHoveredDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance currently being hovered, if there is one
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingExpertMode.GetPrecisionSubmode() -> activeSubMode`
- Statut : **verifie en jeu : present**
- Role : Returns the currently active Expert submode, if there is one
- Usage dans l'UI Blizzard : 6 appels (HouseEditor, HousingEventHandler)
- Retours : activeSubMode: HousingPrecisionSubmode?

### `C_HousingExpertMode.GetPrecisionSubmodeRestriction(subMode) -> restriction`
- Statut : **verifie en jeu : present**
- Role : Returns the type of restriction currently active on the submode; Will return HousingExpertSubmodeRestriction:None if submode is not currently restricted
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : subMode: HousingPrecisionSubmode
- Retours : restriction: HousingExpertSubmodeRestriction
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingExpertMode.GetSelectedDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance that's currently selected, if there is one
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingExpertMode.IsDecorSelected() -> hasSelectedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently selected
- Usage dans l'UI Blizzard : 4 appels (HouseEditor)
- Retours : hasSelectedDecor: bool

### `C_HousingExpertMode.IsGridVisible() -> gridVisible`
- Statut : **verifie en jeu : present**
- Retours : gridVisible: bool

### `C_HousingExpertMode.IsHouseExteriorHovered() -> isHouseExteriorHovered`
- Statut : **verifie en jeu : present**
- Role : Returns true if the house's exterior is currently being hovered
- Retours : isHouseExteriorHovered: bool

### `C_HousingExpertMode.IsHouseExteriorSelected() -> isHouseExteriorSelected`
- Statut : **verifie en jeu : present**
- Role : Returns true if the house's exterior is currently selected
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : isHouseExteriorSelected: bool

### `C_HousingExpertMode.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently being hovered
- Retours : isHoveringDecor: bool

### `C_HousingExpertMode.RemoveSelectedDecor()`
- Statut : **verifie en jeu : present**
- Role : Attempt to return the currently selected decor instance back to the house chest

### `C_HousingExpertMode.ResetPrecisionChanges(activeSubmodeOnly)`
- Statut : **verifie en jeu : present**
- Role : Reset the selected target's transform back to default values; This is NOT an undo, meaning it will completely reset the transform value to default, NOT just recently-made changes
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : activeSubmodeOnly: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingExpertMode.SelectNextRotationAxis()`
- Statut : **verifie en jeu : present**
- Role : In the rotation submode, swaps the selected axis to the next available one, in order of X -> Y -> Z (wrapping back around to X again, etc); If no axis is selected, selects the first available one, also in that order

### `C_HousingExpertMode.SetGridVisible(gridVisible)`
- Statut : **verifie en jeu : present**
- Arguments : gridVisible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingExpertMode.SetPrecisionIncrementingActive(incrementType, active)`
- Statut : **verifie en jeu : present**
- Role : Sets a specific type of incremental change active or inactive; Whilever that type is active and target stays selected, incremental changes of that type will continue to be made every frame
- Usage dans l'UI Blizzard : 4 appels (TransformManipulator)
- Arguments : incrementType: HousingIncrementType; active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingExpertMode.SetPrecisionSubmode(subMode)`
- Statut : **verifie en jeu : present**
- Role : Activate a specific Expert submode
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HouseEditor)
- Arguments : subMode: HousingPrecisionSubmode
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_DECOR_PRECISION_MANIPULATION_EVENT`
- Arguments : event: TransformManipulatorEvent

### `HOUSING_DECOR_PRECISION_MANIPULATION_STATUS_CHANGED`
- Arguments : isManipulatingSelection: bool

### `HOUSING_DECOR_PRECISION_SUBMODE_CHANGED`
- Arguments : activeSubmode: HousingPrecisionSubmode?

### `HOUSING_EXPERT_MODE_HOVERED_TARGET_CHANGED`
- Arguments : hasHoveredTarget: bool; targetType: HousingExpertModeTargetType

### `HOUSING_EXPERT_MODE_PLACEMENT_FLAGS_UPDATED`
- Arguments : targetType: HousingExpertModeTargetType; activeFlags: HousingDecorPlacementRestriction

### `HOUSING_EXPERT_MODE_SELECTED_TARGET_CHANGED`
- Arguments : hasSelectedTarget: bool; targetType: HousingExpertModeTargetType

## Types

### `HousingExpertModeTargetType` (Enumeration)
- Valeurs : None=0, Decor=1, House=2

### `HousingExpertSubmodeRestriction` (Enumeration)
- Valeurs : None=0, NotInExpertMode=1, NoHouseExteriorScale=2, NoWMOScale=3

### `HousingIncrementType` (Enumeration)
- Valeurs : Left=1, Right=2, Forward=4, Back=8, Up=16, Down=32, RotateLeft=64, RotateRight=128, ScaleUp=256, ScaleDown=512

### `HousingPrecisionSubmode` (Enumeration)
- Valeurs : Translate=0, Rotate=1, Scale=2

