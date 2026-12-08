---
title: Ref API - SimpleStatusBarAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleStatusBarAPI` (fonctions globales) : 28 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetFillStyle() -> fillStyle`
- Statut : **verifie en jeu : present**
- Retours : fillStyle: StatusBarFillStyle

### `GetInterpolatedValue() -> value`
- Statut : **verifie en jeu : present**
- Role : Returns the current interpolated value displayed by the bar.
- Retours : value: number
- Restrictions : SecretReturnsForAspect

### `GetMinMaxValues() -> minValue, maxValue`
- Statut : **verifie en jeu : present**
- Retours : minValue: number; maxValue: number
- Restrictions : SecretReturnsForAspect

### `GetOrientation() -> orientation`
- Statut : **verifie en jeu : present**
- Retours : orientation: Orientation

### `GetRenderMode() -> renderMode`
- Statut : **verifie en jeu : present**
- Retours : renderMode: StatusBarRenderMode

### `GetReverseFill() -> isReverseFill`
- Statut : **verifie en jeu : present**
- Retours : isReverseFill: bool

### `GetRotatesTexture() -> rotatesTexture`
- Statut : **verifie en jeu : present**
- Retours : rotatesTexture: bool

### `GetStatusBarColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretReturnsForAspect

### `GetStatusBarDesaturation() -> desaturation`
- Statut : **verifie en jeu : present**
- Retours : desaturation: normalizedValue
- Restrictions : SecretReturnsForAspect

### `GetStatusBarTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetTimerDuration() -> duration`
- Statut : **verifie en jeu : present**
- Retours : duration: LuaDurationObject

### `GetValue() -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 80 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame, Settings_Shared)
- Retours : value: number
- Restrictions : SecretReturnsForAspect

### `IsInterpolating() -> isInterpolating`
- Statut : **verifie en jeu : present**
- Role : Returns true if the status bar is currently interpolating toward a target value.
- Retours : isInterpolating: bool
- Restrictions : SecretReturnsForAspect

### `IsStatusBarDesaturated() -> desaturated`
- Statut : **verifie en jeu : present**
- Retours : desaturated: bool
- Restrictions : RequiresStatusBarDesaturationAccess, SecretReturnsForAspect

### `SetColorFill(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFillStyle(fillStyle)`
- Statut : **verifie en jeu : present**
- Arguments : fillStyle: StatusBarFillStyle
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinMaxValues(minValue, maxValue, interpolation)`
- Statut : **verifie en jeu : present**
- Arguments : minValue: number; maxValue: number; interpolation: StatusBarInterpolation = Immediate
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetOrientation(orientation)`
- Statut : **verifie en jeu : present**
- Arguments : orientation: Orientation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRenderMode(renderMode)`
- Statut : **verifie en jeu : present**
- Arguments : renderMode: StatusBarRenderMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetReverseFill(isReverseFill)`
- Statut : **verifie en jeu : present**
- Arguments : isReverseFill: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRotatesTexture(rotatesTexture)`
- Statut : **verifie en jeu : present**
- Arguments : rotatesTexture: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStatusBarColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetStatusBarDesaturated(desaturated)`
- Statut : **verifie en jeu : present**
- Arguments : desaturated: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetStatusBarDesaturation(desaturation)`
- Statut : **verifie en jeu : present**
- Arguments : desaturation: normalizedValue
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetStatusBarTexture(asset) -> success`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Retours : success: bool
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetTimerDuration(duration, interpolation, direction)`
- Statut : **verifie en jeu : present**
- Arguments : duration: LuaDurationObject; interpolation: StatusBarInterpolation = Immediate; direction: StatusBarTimerDirection = ElapsedTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetToTargetValue()`
- Statut : **verifie en jeu : present**
- Role : Immediately finishes any interpolation of the bar and snaps it to the target value.

### `SetValue(value, interpolation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 78 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame, Settings_Shared)
- Arguments : value: number; interpolation: StatusBarInterpolation = Immediate
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

