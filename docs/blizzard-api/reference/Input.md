---
title: Ref API - Input
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Input` (fonctions globales) : 31 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetCursorCenterPosition() -> posX, posY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Gamepad)
- Retours : posX: number; posY: number

### `GetCursorDelta() -> deltaX, deltaY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, GlueParent)
- Retours : deltaX: number; deltaY: number

### `GetCursorPosition() -> posX, posY`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 59 appels (SharedXML, GarrisonUI, GlueXML)
- Retours : posX: number; posY: number

### `GetMouseButtonClicked() -> buttonName`
- Statut : **verifie en jeu : present**
- Retours : buttonName: cstring

### `GetMouseButtonName(button) -> buttonName`
- Statut : **verifie en jeu : present**
- Arguments : button: mouseButton
- Retours : buttonName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetMouseFoci() -> region`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 33 appels (SharedTalentUI, GroupFinder, Narration)
- Retours : region: table<ScriptRegion>

### `GetStringFromModifiers(modifiers) -> modifierString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ClickBindingUI, Deprecated)
- Arguments : modifiers: number
- Retours : modifierString: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsAltKeyDown() -> down`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 9 appels (SharedXML, ChatFrameBase, WorldMap)
- Retours : down: bool

### `IsControlKeyDown() -> down`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 16 appels (SharedXML, SharedTalentUI, Console)
- Retours : down: bool

### `IsCursorVisible() -> visible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Gamepad)
- Retours : visible: bool

### `IsKeyDown(keyOrMouseName, excludeBindingState) -> down`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (GamepadActionBars, SpectateFrame, SharedXML)
- Arguments : keyOrMouseName: cstring; excludeBindingState: bool = False
- Retours : down: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsLeftAltKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsLeftControlKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsLeftMetaKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsLeftShiftKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsMetaKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML)
- Retours : down: bool

### `IsModifierKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Game)
- Retours : down: bool

### `IsMouseButtonDown(button) -> down`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 7 appels (SharedXML, SharedTalentUI, Console)
- Arguments : button: mouseButton?
- Retours : down: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsRightAltKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsRightControlKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsRightMetaKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsRightShiftKeyDown() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsShiftKeyDown() -> down`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 52 appels (SharedXML, ProfessionsTemplates, UIPanels_Game)
- Retours : down: bool

### `IsUsingGamepad() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `IsUsingMouse() -> down`
- Statut : **verifie en jeu : present**
- Retours : down: bool

### `MakeModifiers() -> modifiers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, ClickBindingUI, Deprecated)
- Retours : modifiers: number

### `SetCursorPosition(xPosition, yPosition)`
- Statut : **verifie en jeu : present**
- Role : Insecure code can only call this once in response to gamepad input hardware events.
- Arguments : xPosition: uiUnit; yPosition: uiUnit
- Restrictions : RequiresLimitedInput, SecretArguments=AllowedWhenUntainted

### `SimulateMouseClick(button)`
- Statut : **verifie en jeu : present**
- Role : Effectively the same as SimulateMouseDown plus SimulateMouseUp and consumes limited input for both.
- Arguments : button: mouseButton
- Restrictions : MouseFocusValidForLimitedInput, RequiresLimitedInput, SecretArguments=AllowedWhenUntainted

### `SimulateMouseDown(button)`
- Statut : **verifie en jeu : present**
- Role : Insecure code can only call this once in response to gamepad input hardware events.
- Arguments : button: mouseButton
- Restrictions : MouseFocusValidForLimitedInput, RequiresLimitedInput, SecretArguments=AllowedWhenUntainted

### `SimulateMouseUp(button)`
- Statut : **verifie en jeu : present**
- Role : Insecure code can only call this once in response to gamepad input hardware events.
- Arguments : button: mouseButton
- Restrictions : MouseFocusValidForLimitedInput, RequiresLimitedInput, SecretArguments=AllowedWhenUntainted

### `SimulateMouseWheel(delta)`
- Statut : **verifie en jeu : present**
- Role : Insecure code can only call this once in response to gamepad input hardware events.
- Arguments : delta: number
- Restrictions : MouseFocusValidForLimitedInput, RequiresLimitedInput, SecretArguments=AllowedWhenUntainted

## Evenements

### `INPUT_DEVICE_INTERFACE_TRANSITION`
- Arguments : newMode: InputDeviceInterfaceType; oldMode: InputDeviceInterfaceType

