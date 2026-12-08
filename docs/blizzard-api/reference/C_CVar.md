---
title: Ref API - C_CVar
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CVarScripts` (namespace `C_CVar`) : 12 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CVar.AreCVarsLoaded() -> loaded`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials, SharedXML)
- Retours : loaded: bool

### `C_CVar.GetCVar(name) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 59 appels (SettingsDefinitions_Frame, SettingsDefinitions_Shared, SharedXMLBase)
- Arguments : name: cstring
- Retours : value: string?
- Restrictions : SecretArguments=NotAllowed

### `C_CVar.GetCVarBitfield(name, index) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (HousingTutorials, SharedXMLBase, HouseEditor)
- Arguments : name: cstring; index: luaIndex
- Retours : value: bool?
- Restrictions : SecretArguments=NotAllowed

### `C_CVar.GetCVarBool(name) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 35 appels (HousingTutorials, Collections, NewPlayerExperience)
- Arguments : name: cstring
- Retours : value: bool?
- Restrictions : SecretArguments=NotAllowed

### `C_CVar.GetCVarDefault(name) -> defaultValue`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : name: cstring
- Retours : defaultValue: string?
- Restrictions : RequiresValidAndPublicCVar, SecretArguments=NotAllowed

### `C_CVar.GetCVarInfo(name) -> value, defaultValue, isStoredServerAccount, isStoredServerCharacter, isLockedFromUser, isSecure, isReadOnly`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Console)
- Arguments : name: cstring
- Retours : value: cstring; defaultValue: cstring; isStoredServerAccount: bool; isStoredServerCharacter: bool; isLockedFromUser: bool; isSecure: bool; isReadOnly: bool
- Restrictions : SecretArguments=NotAllowed

### `C_CVar.RegisterCVar(name, value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : name: cstring; value: cstring?
- Restrictions : SecretArguments=NotAllowed

### `C_CVar.RemoveTempCVar(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Gamepad)
- Arguments : name: cstring
- Restrictions : RequiresNonReadOnlyCVar, RequiresNonSecureCVar, RequiresValidAndPublicCVar, SecretArguments=NotAllowed

### `C_CVar.ResetTestCVars()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)

### `C_CVar.SetCVar(name, value) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 20 appels (Gamepad, NewPlayerExperience, SettingsDefinitions_Shared)
- Arguments : name: cstring; value: cstring?
- Retours : success: bool
- Restrictions : RequiresNonReadOnlyCVar, RequiresNonSecureCVar, RequiresValidAndPublicCVar, SecretArguments=NotAllowed

### `C_CVar.SetCVarBitfield(name, index, value) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase, HousingTutorials)
- Arguments : name: cstring; index: luaIndex; value: bool
- Retours : success: bool
- Restrictions : RequiresIndexInRange, RequiresNonReadOnlyCVar, RequiresNonSecureCVar, RequiresValidAndPublicCVar, SecretArguments=NotAllowed

### `C_CVar.SetTempCVar(name, value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadTargeting, Gamepad)
- Arguments : name: cstring; value: cstring?
- Restrictions : RequiresNonReadOnlyCVar, RequiresNonSecureCVar, RequiresValidAndPublicCVar, SecretArguments=NotAllowed

## Types

### `CVarInfo` (Structure)
- Champs : value: cstring; defaultValue: cstring; isStoredServerAccount: bool; isStoredServerCharacter: bool; isLockedFromUser: bool; isSecure: bool; isReadOnly: bool

