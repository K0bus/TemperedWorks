---
title: Ref API - C_AddOns
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AddOns` (namespace `C_AddOns`) : 29 fonctions, 3 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AddOns.DisableAddOn(name, character)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AddOnList, StaticPopup_Game, SharedXMLBase)
- Arguments : name: uiAddon; character: cstring = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.DisableAllAddOns(character)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game, AddOnList, ChatFrameBase)
- Arguments : character: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.DoesAddOnExist(name) -> exists`
- Statut : **verifie en jeu : present**
- Arguments : name: uiAddon
- Retours : exists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.DoesAddOnHaveLoadError(name) -> hadError`
- Statut : **verifie en jeu : present**
- Arguments : name: uiAddon
- Retours : hadError: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.EnableAddOn(name, character)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SharedXMLBase, AddOnList, EditMode)
- Arguments : name: uiAddon; character: cstring = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.EnableAllAddOns(character)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AddOnList, ChatFrameBase)
- Arguments : character: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnDependencies(name) -> deps`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AddOnList, SharedXMLBase)
- Arguments : name: uiAddon
- Retours : deps: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnEnableState(name, character) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXMLBase, AddOnList, Minimap)
- Arguments : name: uiAddon; character: cstring = 0
- Retours : state: AddOnEnableState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnInfo(name) -> name, title, notes, loadable, reason, security`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 7 appels (AddOnList, Minimap, PerformanceBar)
- Arguments : name: uiAddon
- Retours : name: cstring; title: cstring; notes: cstring; loadable: bool; reason: cstring; security: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnInterfaceVersion(name) -> interfaceVersion`
- Statut : **verifie en jeu : present**
- Arguments : name: uiAddon
- Retours : interfaceVersion: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnLocalTable(name) -> table`
- Statut : **verifie en jeu : present**
- Role : Returns the addon table (passed as the second argument of ... to files) for any addon that opts in through setting AllowAddOnTableAccess: 1 in the toc file. Insecure code cannot query addon tables from Blizzard addons.
- Arguments : name: uiAddon
- Retours : table: LuaValueVariant
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnMetadata(name, variable) -> value`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (AddOnList, Minimap)
- Arguments : name: uiAddon; variable: cstring
- Retours : value: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnName(index) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AddOnList)
- Arguments : index: uiAddon
- Retours : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnNotes(name) -> notes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AddOnList)
- Arguments : name: uiAddon
- Retours : notes: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnOptionalDependencies(name) -> deps`
- Statut : **verifie en jeu : present**
- Arguments : name: uiAddon
- Retours : deps: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnSecurity(name) -> security`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AddOnList)
- Arguments : name: uiAddon
- Retours : security: AddOnSecurityStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetAddOnTitle(name) -> title`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AddOnList)
- Arguments : name: uiAddon
- Retours : title: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.GetNumAddOns() -> numAddOns`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 11 appels (AddOnList, SharedXML, PerformanceBar)
- Retours : numAddOns: number

### `C_AddOns.GetScriptsDisallowedForBeta() -> disallowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, GameMenu)
- Retours : disallowed: bool

### `C_AddOns.IsAddOnDefaultEnabled(name) -> defaultEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AddOnList)
- Arguments : name: uiAddon
- Retours : defaultEnabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.IsAddOnLoadOnDemand(name) -> loadOnDemand`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AddOnList)
- Arguments : name: uiAddon
- Retours : loadOnDemand: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.IsAddOnLoadable(name, character, demandLoaded) -> loadable, reason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AddOnList)
- Arguments : name: uiAddon; character: cstring = 0; demandLoaded: bool = False
- Retours : loadable: bool; reason: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.IsAddOnLoaded(name) -> loadedOrLoading, loaded`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 37 appels (ChatFrameBase, AddOnList, SharedXMLBase)
- Arguments : name: uiAddon
- Retours : loadedOrLoading: bool; loaded: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.IsAddonVersionCheckEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AddOnList)
- Retours : isEnabled: bool

### `C_AddOns.LoadAddOn(name) -> loaded, value`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 44 appels (HousingEventHandler, GlueXML, HousingControls)
- Arguments : name: uiAddon
- Retours : loaded: bool?; value: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOns.ResetAddOns()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AddOnList)

### `C_AddOns.ResetDisabledAddOns()`
- Statut : **verifie en jeu : present**

### `C_AddOns.SaveAddOns()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AddOnList)

### `C_AddOns.SetAddonVersionCheck(enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AddOnList)
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ADDON_LOADED`
- Arguments : addOnName: cstring; containsBindings: bool

### `ADDONS_UNLOADING`
- Arguments : closingClient: bool

### `SAVED_VARIABLES_TOO_LARGE`
- Arguments : addOnName: cstring

## Types

### `AddOnInfo` (Structure)
- Champs : name: cstring; title: cstring; notes: cstring; loadable: bool; reason: cstring; security: cstring

### `AddOnLoadableInfo` (Structure)
- Champs : loadable: bool; reason: cstring

