---
title: Ref API - C_HousingBlueprint
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingBlueprintUI` (namespace `C_HousingBlueprint`) : 19 fonctions, 14 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingBlueprint.CanExportRoom(roomGUID) -> canExport`
- Statut : **verifie en jeu : present**
- Role : Returns true if the specific room is allowed to be exported
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID
- Retours : canExport: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.CanExportTypeFromCurrentLocation(type) -> locationValid`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player's current location is a valid place to attempt to export a specific kind of blueprint
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : type: HousingBlueprintType
- Retours : locationValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.CanImportTypeFromCurrentLocation(type) -> locationValid`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player's current location is a valid place to attempt to import a specific kind of blueprint
- Usage dans l'UI Blizzard : 3 appels (HousingBlueprint, HousingDashboard)
- Arguments : type: HousingBlueprintType
- Retours : locationValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.DeleteBlueprint(blueprintID)`
- Statut : **verifie en jeu : present**
- Role : Delete the specified owned blueprint; Listen for HousingBlueprintDeleteSuccess and HousingBlueprintDeleteFailure for results
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, HousingBlueprint)
- Arguments : blueprintID: BigUInteger
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.ExportBlueprint(type, name)`
- Statut : **verifie en jeu : present**
- Role : Saves out a new Blueprint of the specified type, using the specified name, if available, based on where the player is currently standing (see GetExportAvailability); Listen for HousingBlueprintExportSuccess and HousingBlueprintExportFailure for results
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : type: HousingBlueprintType; name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.ExportRoomBlueprint(name, roomGUID)`
- Statut : **verifie en jeu : present**
- Role : Saves out a new Blueprint of the specified room, using the specified name, if available (see GetExportAvailability); Listen for HousingBlueprintExportSuccess and HousingBlueprintExportFailure for results
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : name: cstring; roomGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.GetBlueprintHyperlink(blueprintShareCode) -> hyperLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingBlueprint)
- Arguments : blueprintShareCode: cstring
- Retours : hyperLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.GetBlueprintTypeForCode(shareCode) -> type`
- Statut : **verifie en jeu : present**
- Role : Returns what type of Blueprint the specified code is for; Will return HousingBlueprintType.None if code is invalid; Does NOT check whether the shareCode actually matches up to a real valid Blueprint
- Usage dans l'UI Blizzard : 2 appels (HousingBlueprint)
- Arguments : shareCode: cstring
- Retours : type: HousingBlueprintType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.GetExportAvailability() -> availability`
- Statut : **verifie en jeu : present**
- Role : Returns success if the player can currently export Blueprints, or a specific error type (ex: invalid location or permissions)
- Usage dans l'UI Blizzard : 3 appels (HousingControls, HouseEditor)
- Retours : availability: HousingResult

### `C_HousingBlueprint.GetFeatureAvailability() -> blueprintsAvailability`
- Statut : **verifie en jeu : present**
- Role : Returns success if Blueprints as a feature is currently enabled and available
- Usage dans l'UI Blizzard : 2 appels (HousingControls, HouseEditor)
- Retours : blueprintsAvailability: HousingResult

### `C_HousingBlueprint.GetImportAvailability() -> availability`
- Statut : **verifie en jeu : present**
- Role : Returns success if the player can currently import Blueprints, or a specific error type (ex: invalid location or permissions)
- Usage dans l'UI Blizzard : 5 appels (HousingControls, HousingBlueprint, HousingDashboard)
- Retours : availability: HousingResult

### `C_HousingBlueprint.ImportBlueprint(shareCode)`
- Statut : **verifie en jeu : present**
- Role : Imports the specified blueprint, if available (see GetImportAvailability and CanImportTypeFromCurrentLocation); Listen for HousingBlueprintImportSuccess and HousingBlueprintImportFailure for results
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : shareCode: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.IsShareCodeValid(shareCode) -> isValid`
- Statut : **verifie en jeu : present**
- Role : Returns true if the string matches the valid expected format for a Blueprint Share Code; Does NOT check whether the shareCode actually matches up to a real valid Blueprint
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : shareCode: cstring
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.RenameBlueprint(blueprintID, newName)`
- Statut : **verifie en jeu : present**
- Role : Rename the specified owned blueprint to the specified name; Listen for HousingBlueprintRenameSuccess and HousingBlueprintRenameFailure for results
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : blueprintID: BigUInteger; newName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.RequestBlueprintCollection()`
- Statut : **verifie en jeu : present**
- Role : Request the full list of all of the player's Blueprints; This is async, either the HOUSING_BLUEPRINT_COLLECTION_RECEIVED or HOUSING_BLUEPRINT_COLLECTION_FAILURE event will eventually be fired as a result
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)

### `C_HousingBlueprint.RequestBlueprintContents(shareCode)`
- Statut : **verifie en jeu : present**
- Role : Request the full contents of a specific Blueprint, in context of the current owned plot or house (if any); This is async as content info includes dynamic data from the server, either the HOUSING_BLUEPRINT_CONTENTS_RECEIVED or HOUSING_BLUEPRINT_CONTENTS_FAILURE event will eventually be fired as a result; Calling this again before a prior request has finished will cancel the prior request
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : shareCode: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.RequestBlueprintContentsForContext(shareCode, optionalHouseGUID)`
- Statut : **verifie en jeu : present**
- Role : Request the full contents of a specific Blueprint, either in context of a specific owned House or plot, or explicitly outside of any specific context; Typically used to update missing requirement info from previously-retrieved contents; See RequestBlueprintContents for other notes
- Usage dans l'UI Blizzard : 2 appels (HousingBlueprint)
- Arguments : shareCode: cstring; optionalHouseGUID: WOWGUID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.StartImportRoomBlueprint(shareCode)`
- Statut : **verifie en jeu : present**
- Role : Start the process of importing a Room Blueprint. This will lead to Layout Mode being opened, so the player can then select an available door to attach the room to
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : shareCode: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingBlueprint.UpdateBlueprintStringFromInput(inputShareCode) -> updatedShareCode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingBlueprint)
- Arguments : inputShareCode: cstring
- Retours : updatedShareCode: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_BLUEPRINT_COLLECTION_FAILURE`
- Arguments : result: HousingResult

### `HOUSING_BLUEPRINT_COLLECTION_RECEIVED`
- Arguments : collection: HousingBlueprintCollection

### `HOUSING_BLUEPRINT_CONTENTS_FAILURE`
- Arguments : blueprintShareCode: string; result: HousingResult

### `HOUSING_BLUEPRINT_CONTENTS_RECEIVED`
- Arguments : contentInfo: HousingBlueprintContentInfo

### `HOUSING_BLUEPRINT_DELETE_FAILURE`
- Arguments : blueprintID: BigUInteger; result: HousingResult

### `HOUSING_BLUEPRINT_DELETE_SUCCESS`
- Arguments : blueprintID: BigUInteger

### `HOUSING_BLUEPRINT_EXPORT_FAILURE`
- Arguments : result: HousingResult

### `HOUSING_BLUEPRINT_EXPORT_SUCCESS`
- Arguments : blueprintShareCode: string

### `HOUSING_BLUEPRINT_IMPORT_FAILURE`
- Arguments : result: HousingResult

### `HOUSING_BLUEPRINT_IMPORT_STARTED`
- Arguments : aucun documente

### `HOUSING_BLUEPRINT_IMPORT_SUCCESS`
- Arguments : aucun documente

### `HOUSING_BLUEPRINT_RENAME_FAILURE`
- Arguments : blueprintID: BigUInteger; result: HousingResult

### `HOUSING_BLUEPRINT_RENAME_SUCCESS`
- Arguments : blueprintID: BigUInteger; name: string

### `HOUSING_BLUEPRINTS_AVAILABILITY_CHANGED`
- Arguments : aucun documente

