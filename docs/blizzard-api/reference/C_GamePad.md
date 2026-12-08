---
title: Ref API - C_GamePad
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GamePad` (namespace `C_GamePad`) : 25 fonctions, 6 evenements, 9 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GamePad.AddSDLMapping(platform, mapping) -> success`
- Statut : **verifie en jeu : present**
- Arguments : platform: ClientPlatformType; mapping: cstring
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GamePad.ApplyConfigs()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `C_GamePad.AxisIndexToConfigName(axisIndex) -> configName`
- Statut : **verifie en jeu : present**
- Arguments : axisIndex: number
- Retours : configName: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.ButtonBindingToIndex(bindingName) -> buttonIndex`
- Statut : **verifie en jeu : present**
- Arguments : bindingName: cstring
- Retours : buttonIndex: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.ButtonIndexToBinding(buttonIndex) -> bindingName`
- Statut : **verifie en jeu : present**
- Arguments : buttonIndex: number
- Retours : bindingName: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.ButtonIndexToConfigName(buttonIndex) -> configName`
- Statut : **verifie en jeu : present**
- Arguments : buttonIndex: number
- Retours : configName: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.ClearLedColor()`
- Statut : **verifie en jeu : present**

### `C_GamePad.DeleteConfig(configID)`
- Statut : **verifie en jeu : present**
- Arguments : configID: GamePadConfigID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GamePad.GetActiveDeviceID() -> deviceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : deviceID: number

### `C_GamePad.GetAllConfigIDs() -> configIDs`
- Statut : **verifie en jeu : present**
- Retours : configIDs: table<GamePadConfigID>

### `C_GamePad.GetAllDeviceIDs() -> deviceIDs`
- Statut : **verifie en jeu : present**
- Retours : deviceIDs: table<number>

### `C_GamePad.GetAllowHoverEventsWithFreeLook() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `C_GamePad.GetCombinedDeviceID() -> deviceID`
- Statut : **verifie en jeu : present**
- Retours : deviceID: number

### `C_GamePad.GetConfig(configID) -> config`
- Statut : **verifie en jeu : present**
- Arguments : configID: GamePadConfigID
- Retours : config: GamePadConfig?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.GetDeviceMappedState(deviceID) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RestrictedAddOnEnvironment, GamepadSharedUtility, SharedXML)
- Arguments : deviceID: number?
- Retours : state: GamePadMappedState?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.GetDeviceRawState(deviceID) -> rawState`
- Statut : **verifie en jeu : present**
- Arguments : deviceID: number
- Retours : rawState: GamePadRawState?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.GetLedColor() -> color`
- Statut : **verifie en jeu : present**
- Retours : color: colorRGB

### `C_GamePad.GetPowerLevel(deviceID) -> powerLevel`
- Statut : **verifie en jeu : present**
- Arguments : deviceID: number?
- Retours : powerLevel: GamePadPowerLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RestrictedAddOnEnvironment)
- Retours : enabled: bool

### `C_GamePad.SetAllowHoverEventsWithFreeLook(enable)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadSharedUtility)
- Arguments : enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.SetConfig(config)`
- Statut : **verifie en jeu : present**
- Arguments : config: GamePadConfig
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GamePad.SetLedColor(color)`
- Statut : **verifie en jeu : present**
- Arguments : color: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.SetVibration(vibrationType, intensity)`
- Statut : **verifie en jeu : present**
- Arguments : vibrationType: cstring; intensity: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.StickIndexToConfigName(stickIndex) -> configName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadSharedUtility)
- Arguments : stickIndex: number
- Retours : configName: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GamePad.StopVibration()`
- Statut : **verifie en jeu : present**

## Evenements

### `GAME_PAD_ACTIVE_CHANGED`
- Arguments : isActive: bool

### `GAME_PAD_ALLOW_HOVER_EVENTS_WITH_FREE_LOOK_CHANGED`
- Arguments : enabled: bool

### `GAME_PAD_CONFIGS_CHANGED`
- Arguments : aucun documente

### `GAME_PAD_CONNECTED`
- Arguments : aucun documente

### `GAME_PAD_DISCONNECTED`
- Arguments : aucun documente

### `GAME_PAD_POWER_CHANGED`
- Arguments : powerLevel: GamePadPowerLevel

## Types

### `GamePadAxisConfig` (Structure)
- Champs : axis: string; shift: number?; scale: number?; deadzone: number?; buttonThreshold: number?; buttonPos: string?; buttonNeg: string?; comment: string?

### `GamePadConfig` (Structure)
- Champs : comment: string?; name: string?; configID: GamePadConfigID; labelStyle: string?; rawButtonMappings: table<GamePadRawButtonMapping>; rawAxisMappings: table<GamePadRawAxisMapping>; axisConfigs: table<GamePadAxisConfig>; stickConfigs: table<GamePadStickConfig>

### `GamePadConfigID` (Structure)
- Champs : vendorID: number?; productID: number?

### `GamePadMappedState` (Structure)
- Champs : name: string; labelStyle: string; buttonCount: number; axisCount: number; stickCount: number; buttons: table<bool>; axes: table<number>; sticks: table<GamePadStick>

### `GamePadRawAxisMapping` (Structure)
- Champs : rawIndex: number; axis: string?; comment: string?

### `GamePadRawButtonMapping` (Structure)
- Champs : rawIndex: number; button: string?; axis: string?; axisValue: number?; comment: string?

### `GamePadRawState` (Structure)
- Champs : name: string; vendorID: number; productID: number; rawButtonCount: number; rawAxisCount: number; rawButtons: table<bool>; rawAxes: table<number>

### `GamePadStick` (Structure)
- Champs : x: number; y: number; len: number

### `GamePadStickConfig` (Structure)
- Champs : stick: string; axisX: string?; axisY: string?; deadzone: number?; deadzoneX: number?; deadzoneY: number?; comment: string?

