---
title: Ref API - C_HousingCustomizeMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingCustomizeModeUI` (namespace `C_HousingCustomizeMode`) : 32 fonctions, 6 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingCustomizeMode.ApplyDyeToSelectedDecor(dyeSlotID, dyeColorID)`
- Statut : **verifie en jeu : present**
- Role : If a dyeable decor is selected, applies a specific dye color in a specific slot as a preview; See CommitDyesForSelectedDecor to actually save applied dye changes
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : dyeSlotID: number; dyeColorID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.ApplyPetToSelectedDecor(petID, petBehavior)`
- Statut : **verifie en jeu : present**
- Role : If a decor is selected that supports pets, applies a specific petID to be shown on that decor
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : petID: WOWGUID?; petBehavior: HousingPetBehaviorType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.ApplyThemeToRoom(themeSetID)`
- Statut : **verifie en jeu : present**
- Role : Attempt to apply a specific theme set (aka style) to all applicable room components in the current room
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : themeSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.ApplyThemeToSelectedRoomComponent(themeSetID)`
- Statut : **verifie en jeu : present**
- Role : Attempt to apply a specific theme set (aka style) to the currently selected room component only
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : themeSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.ApplyWallpaperToAllWalls(roomComponentTextureRecID)`
- Statut : **verifie en jeu : present**
- Role : Attempt to apply a specific wallpaper (aka material/texture) to all applicable room components in the current room
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomComponentTextureRecID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.ApplyWallpaperToSelectedRoomComponent(roomComponentTextureRecID)`
- Statut : **verifie en jeu : present**
- Role : Attempt to apply a specific wallpaper (aka material/texture) to the currently selected room component only
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomComponentTextureRecID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.CancelActiveEditing()`
- Statut : **verifie en jeu : present**
- Role : Cancels all in-progress editing of the selected target, which will reset any unapplied customization changes and deselect the active target
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)

### `C_HousingCustomizeMode.ClearDyesForSelectedDecor()`
- Statut : **verifie en jeu : present**
- Role : Clears all previewed dye changes on the selected decor; Does not clear any already saved dyes that were previously applied

### `C_HousingCustomizeMode.ClearTargetRoomComponent()`
- Statut : **verifie en jeu : present**
- Role : Deselect the currently selected room component, if there is one
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingCustomizeMode.CommitDyesForSelectedDecor() -> hasChanges`
- Statut : **verifie en jeu : present**
- Role : Attempt to save all previewed dye changes made to the selected decor
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : hasChanges: bool

### `C_HousingCustomizeMode.GetHoveredDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the placed decor instance currently being hovered, if there is one
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingCustomizeMode.GetHoveredRoomComponentInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the room component currently being hovered, if there is one
- Usage dans l'UI Blizzard : 2 appels (PTRFeedback, HouseEditor)
- Retours : info: HousingRoomComponentInstanceInfo?

### `C_HousingCustomizeMode.GetNumDyesToRemoveOnSelectedDecor() -> numDyesToRemove`
- Statut : **verifie en jeu : present**
- Role : If a dyeable decor instance is selected, returns how many dye slots would be cleared on applying all currently previewed dye changes
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : numDyesToRemove: number

### `C_HousingCustomizeMode.GetNumDyesToSpendOnSelectedDecor() -> numDyesToSpend`
- Statut : **verifie en jeu : present**
- Role : If a dyeable decor instance is selected, returns how many dye items would be spent on applying all currently previewed dye changes
- Retours : numDyesToSpend: number

### `C_HousingCustomizeMode.GetPreviewDyesOnSelectedDecor() -> previewDyes`
- Statut : **verifie en jeu : present**
- Role : If a dyeable decor instance is selected, returns info structs for each new/changed dye currently being previewed
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : previewDyes: table<PreviewDyeSlotInfo>

### `C_HousingCustomizeMode.GetRecentlyUsedDyes() -> recentDyes`
- Statut : **verifie en jeu : present**
- Role : Returns a list of ids for the dyes most recently applied by the player, if any
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : recentDyes: table<number>

### `C_HousingCustomizeMode.GetRecentlyUsedThemeSets() -> recentThemeSets`
- Statut : **verifie en jeu : present**
- Role : Returns a list of ids for the theme sets (aka styles) most recently applied by the player, if any
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : recentThemeSets: table<number>

### `C_HousingCustomizeMode.GetRecentlyUsedWallpapers() -> recentWallpapers`
- Statut : **verifie en jeu : present**
- Role : Returns a list of ids for the wallpapers most recently applied by the player, if any
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : recentWallpapers: table<number>

### `C_HousingCustomizeMode.GetSelectedDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the decor instance that's currently selected, if there is one
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingCustomizeMode.GetSelectedDecorPetInfo() -> petID, petBehavior`
- Statut : **verifie en jeu : present**
- Role : If a decor is selected that supports pets, gets petID and behavior type from decor
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : petID: WOWGUID?; petBehavior: HousingPetBehaviorType

### `C_HousingCustomizeMode.GetSelectedRoomComponentInfo() -> info`
- Statut : **verifie en jeu : present**
- Role : Returns info for the currently selected room component, if there is one
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : info: HousingRoomComponentInstanceInfo?

### `C_HousingCustomizeMode.GetThemeSetInfo(themeSetID) -> name`
- Statut : **verifie en jeu : present**
- Role : Returns the name of the specified theme set (aka style) if it exists
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : themeSetID: number
- Retours : name: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.GetWallpapersForRoomComponentType(type) -> availableWallpapers`
- Statut : **verifie en jeu : present**
- Role : Get all wallpapers (aka materials/textures) available for the selected room component type, if any
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Arguments : type: HousingRoomComponentType
- Retours : availableWallpapers: table<RoomComponentWallpaper>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.IsDecorSelected() -> hasSelectedDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a decor instance is currently selected for customization
- Usage dans l'UI Blizzard : 4 appels (HouseEditor)
- Retours : hasSelectedDecor: bool

### `C_HousingCustomizeMode.IsHouseExteriorDoorHovered() -> isHouseExteriorDoorHovered`
- Statut : **verifie en jeu : present**
- Role : Returns true if the entry door of the house's exterior is currently being hovered
- Retours : isHouseExteriorDoorHovered: bool

### `C_HousingCustomizeMode.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a placed decor instance is currently being hovered
- Retours : isHoveringDecor: bool

### `C_HousingCustomizeMode.IsHoveringRoomComponent() -> isHovering`
- Statut : **verifie en jeu : present**
- Role : Returns true if a room component is currently being hovered
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : isHovering: bool

### `C_HousingCustomizeMode.IsRoomComponentSelected() -> hasSelectedComponent`
- Statut : **verifie en jeu : present**
- Role : Returns true if a room component is currently selected for customization
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : hasSelectedComponent: bool

### `C_HousingCustomizeMode.RoomComponentSupportsVariant(componentID, variant) -> variantSupported`
- Statut : **verifie en jeu : present**
- Role : Check whether a specific room component supports a particular variant; What kind of id or enum 'variant' equates to is complicated, as it depends on the component type
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : componentID: number; variant: number
- Retours : variantSupported: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.RoomConnectionSupportsDoorType(roomGUID, componentID, newDoortype) -> doorTypeSupported`
- Statut : **verifie en jeu : present**
- Role : Check whether a specific room component, within a specific room, supports a particular doorType
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID; componentID: number; newDoortype: HousingRoomComponentDoorType
- Retours : doorTypeSupported: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.SetRoomComponentCeilingType(roomGUID, componentID, ceilingType)`
- Statut : **verifie en jeu : present**
- Role : Attempt to set a specific ceiling component, within a specific room, to a specific new ceiling type
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID; componentID: number; ceilingType: HousingRoomComponentCeilingType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCustomizeMode.SetRoomComponentDoorType(roomGUID, componentID, newDoortype)`
- Statut : **verifie en jeu : present**
- Role : Attempt to set a specific door component, within a specific room, to a specific new door type
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID; componentID: number; newDoortype: HousingRoomComponentDoorType
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_CUSTOMIZE_MODE_HOVERED_TARGET_CHANGED`
- Arguments : hasHoveredTarget: bool; targetType: HousingCustomizeModeTargetType

### `HOUSING_CUSTOMIZE_MODE_SELECTED_TARGET_CHANGED`
- Arguments : hasSelectedTarget: bool; targetType: HousingCustomizeModeTargetType

### `HOUSING_DECOR_CUSTOMIZATION_CHANGED`
- Arguments : decorGUID: WOWGUID

### `HOUSING_DECOR_DYE_FAILURE`
- Arguments : decorGUID: WOWGUID; housingResult: HousingResult

### `HOUSING_ROOM_COMPONENT_CUSTOMIZATION_CHANGE_FAILED`
- Arguments : roomGUID: WOWGUID; componentID: number; housingResult: HousingResult

### `HOUSING_ROOM_COMPONENT_CUSTOMIZATION_CHANGED`
- Arguments : roomGUID: WOWGUID; componentID: number

## Types

### `HousingCustomizeModeTargetType` (Enumeration)
- Valeurs : None=0, Decor=1, RoomComponent=2, ExteriorHouse=3

### `HousingRoomComponentInstanceInfo` (Structure)
- Champs : roomGUID: WOWGUID; type: HousingRoomComponentType; componentID: number; canBeCustomized: bool; currentThemeSet: number?; availableThemeSets: table<number>; currentWallpaper: number?; currentRoomComponentTextureRecID: number?; ceilingType: HousingRoomComponentCeilingType; doorType: HousingRoomComponentDoorType

### `PreviewDyeSlotInfo` (Structure)
- Champs : dyeColorID: number; dyeSlotID: number

### `RoomComponentWallpaper` (Structure)
- Champs : name: cstring; roomComponentTextureRecID: number

