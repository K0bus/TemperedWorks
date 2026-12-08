---
title: Ref API - C_GamepadUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GamepadUI` (namespace `C_GamepadUI`) : 5 fonctions, 2 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GamepadUI.GetFirstGamepadActionBarStorageSlotIndexForActiveStance() -> activeStanceFirstGamepadStorageSlotIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GamepadActionBars, ActionBar)
- Retours : activeStanceFirstGamepadStorageSlotIndex: luaIndex?

### `C_GamepadUI.GetFirstGamepadActionStorageSlotIndex() -> firstGamepadActionStorageSlotIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadActionBars, ActionBar)
- Retours : firstGamepadActionStorageSlotIndex: luaIndex

### `C_GamepadUI.GetFirstGamepadPetActionStorageSlotIndex() -> firstGamepadPetActionStorageSlotID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Retours : firstGamepadPetActionStorageSlotID: luaIndex

### `C_GamepadUI.IsValidGamepadActionStorageSlotIndex(gamepadActionStorageSlotIndex) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GamepadActionBars)
- Arguments : gamepadActionStorageSlotIndex: luaIndex
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamepadUI.IsValidGamepadPossessBarStorageSlotIndex(gamepadPossessBarStorageSlotIndex) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GamepadActionBars)
- Arguments : gamepadPossessBarStorageSlotIndex: luaIndex
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `GAMEPAD_POSSESS_BAR_OVERRIDE_CHANGED`
- Arguments : oldOverride: GamepadPossessBarOverride; newOverride: GamepadPossessBarOverride
- Restrictions : UniqueEvent

### `GAMEPAD_STANCE_BAR_OVERRIDE_CHANGED`
- Arguments : oldOverride: GamepadStanceBarOverride; newOverride: GamepadStanceBarOverride
- Restrictions : UniqueEvent

## Types

### `GamepadPossessBarOverride` (Enumeration)
- Valeurs : SpecialPageTopBar=1, Page1LeftBar=2, Page1RightBar=3, Page1BottomBar=4, Page2TopBar=5, Page2LeftBar=6, Page2RightBar=7, Page2BottomBar=8, Page3TopBar=9, Page3LeftBar=10, Page3RightBar=11, Page3BottomBar=12

### `GamepadStanceBarOverride` (Enumeration)
- Valeurs : None=1, Page1LeftBar=2, Page1RightBar=3, Page1BottomBar=4, Page2TopBar=5, Page2LeftBar=6, Page2RightBar=7, Page2BottomBar=8, Page3TopBar=9, Page3LeftBar=10, Page3RightBar=11, Page3BottomBar=12

### `GamepadActionBarConstants` (Constants)
- Constantes : 

