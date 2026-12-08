---
title: Ref API - C_HouseExterior
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HouseExteriorUI` (namespace `C_HouseExterior`) : 20 fonctions, 12 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HouseExterior.CancelActiveExteriorEditing()`
- Statut : **verifie en jeu : present**
- Role : Cancels all in-progress editing of house exterior fixtures, which will deselect any active targets
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HouseExterior.GetCoreFixtureOptionsInfo(coreFixtureType) -> coreFixtureOptionsInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Arguments : coreFixtureType: HousingFixtureType
- Retours : coreFixtureOptionsInfo: HousingCoreFixtureInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.GetCurrentHouseExteriorSize() -> houseExteriorSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : houseExteriorSize: HousingFixtureSize?

### `C_HouseExterior.GetCurrentHouseExteriorType() -> houseExteriorTypeID, houseExteriorTypeName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : houseExteriorTypeID: number?; houseExteriorTypeName: cstring?

### `C_HouseExterior.GetHouseExteriorSizeOptions() -> options`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : options: HouseExteriorSizeOptionsInfo?

### `C_HouseExterior.GetHouseExteriorTypeOptions() -> options`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : options: HouseExteriorTypeOptionsInfo?

### `C_HouseExterior.GetSelectedFixturePointInfo() -> fixturePointInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : fixturePointInfo: HousingFixturePointInfo?

### `C_HouseExterior.HasHoveredFixture() -> anyHoveredFixture`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : anyHoveredFixture: bool

### `C_HouseExterior.HasSelectedFixturePoint() -> anySelectedFixturePoint`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : anySelectedFixturePoint: bool

### `C_HouseExterior.IsAnyDecorAttachedToCoreFixture(coreFixtureType) -> anyAttachedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if any decor is attached to the specified core fixture type, OR any child fixtures attached to it; Will also return false if the type provided is not a core fixture type, or if not in Exterior Customization mode on an owned plot
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : coreFixtureType: HousingFixtureType
- Retours : anyAttachedDecor: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.IsAnyDecorAttachedToDoor() -> anyAttachedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if any decor is attached to the current House Exterior's door; Will also return false if not in Exterior Customization mode on an owned plot
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : anyAttachedDecor: bool

### `C_HouseExterior.IsAnyDecorAttachedToHouseExterior() -> anyAttachedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if any decor is attached to any component of the current House Exterior; Will also return false if not in House Exterior Customization mode on an owned Plot
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : anyAttachedDecor: bool

### `C_HouseExterior.IsAnyDecorAttachedToSelectedFixturePoint() -> anyAttachedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if any decor is attached to the Fixture occupying the currently selected fixture point; Will also return false if no point is currently selected, or if there is currently no Fixture there
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : anyAttachedDecor: bool

### `C_HouseExterior.IsExteriorDecorHidden() -> decorHidden`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : decorHidden: bool

### `C_HouseExterior.RemoveFixtureFromSelectedPoint(attachedDecorAction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : attachedDecorAction: HousingFixtureDecorAction = Store
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.SelectCoreFixtureOption(fixtureID, attachedDecorAction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : fixtureID: number; attachedDecorAction: HousingFixtureDecorAction = Store
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.SelectFixtureOption(fixtureID, attachedDecorAction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : fixtureID: number; attachedDecorAction: HousingFixtureDecorAction = Store
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.SetExteriorDecorHidden(decorHidden)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : decorHidden: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.SetHouseExteriorSize(size, attachedDecorAction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : size: HousingFixtureSize; attachedDecorAction: HousingFixtureDecorAction = Store
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseExterior.SetHouseExteriorType(houseExteriorTypeID, attachedDecorAction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : houseExteriorTypeID: number; attachedDecorAction: HousingFixtureDecorAction = Store
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSE_EXTERIOR_DECOR_HIDDEN_CHANGED`
- Arguments : isDecorHidden: bool

### `HOUSE_EXTERIOR_TYPE_UNLOCKED`
- Arguments : fixtureID: number
- Restrictions : UniqueEvent

### `HOUSING_CORE_FIXTURE_CHANGED`
- Arguments : coreFixtureType: HousingFixtureType
- Restrictions : UniqueEvent

### `HOUSING_FIXTURE_HOVER_CHANGED`
- Arguments : anyHovered: bool

### `HOUSING_FIXTURE_POINT_FRAME_ADDED`
- Arguments : pointFrame: HousingFixturePointFrame

### `HOUSING_FIXTURE_POINT_FRAME_RELEASED`
- Arguments : pointFrame: HousingFixturePointFrame

### `HOUSING_FIXTURE_POINT_FRAMES_RELEASED`
- Arguments : aucun documente

### `HOUSING_FIXTURE_POINT_SELECTION_CHANGED`
- Arguments : hasSelection: bool

### `HOUSING_FIXTURE_UNLOCKED`
- Arguments : fixtureID: number
- Restrictions : UniqueEvent

### `HOUSING_SET_EXTERIOR_HOUSE_SIZE_RESPONSE`
- Arguments : result: HousingResult

### `HOUSING_SET_EXTERIOR_HOUSE_TYPE_RESPONSE`
- Arguments : result: HousingResult

### `HOUSING_SET_FIXTURE_RESPONSE`
- Arguments : result: HousingResult

