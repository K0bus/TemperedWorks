---
title: Ref API - C_KeyBindings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `KeyBindings` (namespace `C_KeyBindings`) : 11 fonctions, 4 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_KeyBindings.ActivateBindingContext(newContext)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (HouseEditor, Gamepad)
- Arguments : newContext: BindingContext
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.DeactivateBindingContext(context)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (HouseEditor, Gamepad)
- Arguments : context: BindingContext
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetBindingByKey(action, context) -> binding`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingEventHandler, SharedXML)
- Arguments : action: cstring; context: BindingContext?
- Retours : binding: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetBindingContextForAction(action) -> context`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Settings_Shared)
- Arguments : action: cstring
- Retours : context: BindingContext?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetBindingIndex(action) -> bindingIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame, Tutorials)
- Arguments : action: cstring
- Retours : bindingIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetCustomBindingType(bindingIndex) -> customBindingType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Arguments : bindingIndex: luaIndex
- Retours : customBindingType: CustomBindingType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetSearchTagsForAction(action) -> searchTags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Arguments : action: cstring
- Retours : searchTags: table<string>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.GetTurnStrafeStyle() -> style`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RPE_TurnStrafe)
- Retours : style: TurnStrafeStyle

### `C_KeyBindings.IsBindingContextActive(context) -> isActive`
- Statut : **verifie en jeu : present**
- Arguments : context: BindingContext
- Retours : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.SetTurnStrafeStyle(style)`
- Statut : **verifie en jeu : present**
- Role : Can only set to Modern or Legacy.
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared, RPE_TurnStrafe)
- Arguments : style: TurnStrafeStyle
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_KeyBindings.UpdateTurnStrafeBindingsForCharacter()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RPE_TurnStrafe)

## Evenements

### `BINDINGS_LOADED`
- Arguments : aucun documente

### `MODIFIER_STATE_CHANGED`
- Arguments : key: cstring; down: number

### `NOTIFY_TURN_STRAFE_CHANGE`
- Arguments : aucun documente

### `UPDATE_BINDINGS`
- Arguments : aucun documente

## Types

### `BindingContext` (Enumeration)
- Valeurs : None=0, HousingEditor=1, HousingEditorBasicDecorMode=2, HousingEditorExpertDecorMode=3, HousingEditorCustomizeMode=4, HousingEditorCleanupMode=5, HousingEditorLayoutMode=6, HousingEditorBasicAndExpertDecorMode=7, HousingEditorExteriorCustomizationMode=8, GamepadModeInGameCore=9

### `BindingSet` (Enumeration)
- Valeurs : Default=0, Account=1, Character=2, Current=3

### `CustomBindingType` (Enumeration)
- Valeurs : VoicePushToTalk=0

### `TurnStrafeStyle` (Enumeration)
- Valeurs : Modern=0, Legacy=1, Custom=2

### `InputCommandCallback` (CallbackType)

