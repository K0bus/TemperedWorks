---
title: Ref API - C_HousingBasicMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingBasicModeUI` (namespace `C_HousingBasicMode`) : 22 fonctions, 6 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingBasicMode.CancelActiveEditing()`
- Statut : **verifie en jeu : present**
- Role : Cancels all in-progress editing of the selected target, which will reset any unsaved changes and deselect the active target; Un-placed decor will be returned to the house chest
- Usage dans l'UI Blizzard : 2 appels (HousingMarketCart, HouseEditor)

### `C_HousingBasicMode.CommitDecorMovement()`
- Statut : **verifie en jeu : present**
- Role : Attempt to save the changes made to the currently selected decor instance
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingBasicMode.CommitHouseExteriorPosition()`
- Statut : **verifie en jeu : present**
- Role : Attempt to save the changes made to the House Exterior's position within the plot
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingBasicMode.FinishPlacingNewDecor()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingBasicMode.GetHoveredDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance currently being hovered, if there is one
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingBasicMode.GetSelectedDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the decor instance that's currently selected, if there is one
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingBasicMode.IsDecorSelected() -> hasSelectedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a decor instance is currently selected and being dragged
- Usage dans l'UI Blizzard : 9 appels (HouseEditor, HousingEventHandler)
- Retours : hasSelectedDecor: bool

### `C_HousingBasicMode.IsFreePlaceEnabled() -> freePlaceEnabled`
- Statut : **verifie en jeu : present**
- Role : When free place is enabled, collision checks while dragging decor/the house exterior are ignored
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : freePlaceEnabled: bool

### `C_HousingBasicMode.IsGridSnapEnabled() -> isGridSnapEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : isGridSnapEnabled: bool

### `C_HousingBasicMode.IsGridVisible() -> gridVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : gridVisible: bool

### `C_HousingBasicMode.IsHouseExteriorHovered() -> isHouseExteriorHovered`
- Statut : **verifie en jeu : present**
- Role : Returns true if the house's exterior is currently being hovered
- Retours : isHouseExteriorHovered: bool

### `C_HousingBasicMode.IsHouseExteriorSelected() -> isHouseExteriorSelected`
- Statut : **verifie en jeu : present**
- Role : Returns true if the house's exterior is currently selected and being moved
- Usage dans l'UI Blizzard : 6 appels (HousingEventHandler, HouseEditor)
- Retours : isHouseExteriorSelected: bool

### `C_HousingBasicMode.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently being hovered
- Retours : isHoveringDecor: bool

### `C_HousingBasicMode.IsPlacingNewDecor() -> hasPendingDecor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : hasPendingDecor: bool

### `C_HousingBasicMode.RemoveSelectedDecor()`
- Statut : **verifie en jeu : present**
- Role : Attempt to return the currently selected decor instance back to the house chest

### `C_HousingBasicMode.RotateDecor(rotDegrees)`
- Statut : **verifie en jeu : present**
- Role : Rotates the currently selected decor along a single axis; For wall decor, rotates such that the object stays flat against its current wall; For all other decor, rotates around the Z (vertical) axis
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Arguments : rotDegrees: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.RotateHouseExterior(rotDegrees)`
- Statut : **verifie en jeu : present**
- Role : Rotates the House Exterior around the Z (vertical) axis
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Arguments : rotDegrees: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.SetFreePlaceEnabled(freePlaceEnabled)`
- Statut : **verifie en jeu : present**
- Role : Set whether free place is enabled; When free place is enabled, collision checks while dragging decor/the house exterior are ignored
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingEventHandler)
- Arguments : freePlaceEnabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.SetGridSnapEnabled(isGridSnapEnabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingEventHandler)
- Arguments : isGridSnapEnabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.SetGridVisible(gridVisible)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Arguments : gridVisible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.StartPlacingNewDecor(catalogEntryVariantID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Deprecated, HousingTemplates)
- Arguments : catalogEntryVariantID: HousingCatalogEntryVariantID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBasicMode.StartPlacingPreviewDecor(decorRecordID, bundleCatalogShopProductID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingTemplates, HousingMarketCart)
- Arguments : decorRecordID: number; bundleCatalogShopProductID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_BASIC_MODE_HOVERED_TARGET_CHANGED`
- Arguments : hasHoveredTarget: bool; targetType: HousingBasicModeTargetType

### `HOUSING_BASIC_MODE_PLACEMENT_FLAGS_UPDATED`
- Arguments : targetType: HousingBasicModeTargetType; activeFlags: HousingDecorPlacementRestriction

### `HOUSING_BASIC_MODE_SELECTED_TARGET_CHANGED`
- Arguments : hasSelectedTarget: bool; targetType: HousingBasicModeTargetType; isPreview: bool

### `HOUSING_DECOR_FREE_PLACE_STATUS_CHANGED`
- Arguments : isFreePlaceEnabled: bool

### `HOUSING_DECOR_GRID_SNAP_OCCURRED`
- Arguments : aucun documente

### `HOUSING_DECOR_GRID_SNAP_STATUS_CHANGED`
- Arguments : isGridSnapEnabled: bool

## Types

### `HousingBasicModeTargetType` (Enumeration)
- Valeurs : None=0, Decor=1, House=2

