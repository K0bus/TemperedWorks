---
title: Ref API - FrameAPICooldown
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPICooldown` (fonctions globales) : 46 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `Clear()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Restrictions : IsProtectedFunction

### `GetCooldownDisplayDuration() -> duration`
- Statut : **verifie en jeu : present**
- Role : The returned duration unit is milliseconds, unaffected by modRate.
- Retours : duration: number
- Restrictions : SecretReturnsForAspect

### `GetCooldownDuration() -> duration`
- Statut : **verifie en jeu : present**
- Role : The returned duration unit is milliseconds and is multiplied by the modRate.
- Retours : duration: number
- Restrictions : SecretReturnsForAspect

### `GetCooldownTimes() -> start, duration`
- Statut : **verifie en jeu : present**
- Retours : start: number; duration: number
- Restrictions : SecretReturnsForAspect

### `GetCountdownAbbrevThreshold() -> seconds`
- Statut : **verifie en jeu : present**
- Role : Returns the threshold below which cooldown numbers are displayed as an abbreviated form without a unit suffix (eg. '1:31').
- Retours : seconds: Seconds

### `GetCountdownFontString() -> countdownString`
- Statut : **verifie en jeu : present**
- Retours : countdownString: SimpleFontString

### `GetCountdownFormatter() -> formatter`
- Statut : **verifie en jeu : present**
- Retours : formatter: NumericFormatter?

### `GetCountdownMillisecondsThreshold() -> seconds`
- Statut : **verifie en jeu : present**
- Role : Returns the threshold below which cooldown numbers are displayed as a decimal value with one place for milliseconds (eg. '8.7').
- Retours : seconds: Seconds

### `GetDrawBling() -> drawBling`
- Statut : **verifie en jeu : present**
- Retours : drawBling: bool
- Restrictions : SecretReturnsForAspect

### `GetDrawEdge() -> drawEdge`
- Statut : **verifie en jeu : present**
- Retours : drawEdge: bool
- Restrictions : SecretReturnsForAspect

### `GetDrawSwipe() -> drawSwipe`
- Statut : **verifie en jeu : present**
- Retours : drawSwipe: bool
- Restrictions : SecretReturnsForAspect

### `GetEdgeScale() -> edgeScale`
- Statut : **verifie en jeu : present**
- Retours : edgeScale: number

### `GetHideCountdownNumbers() -> hideNumbers`
- Statut : **verifie en jeu : present**
- Retours : hideNumbers: bool

### `GetMinimumCountdownDuration() -> milliseconds`
- Statut : **verifie en jeu : present**
- Retours : milliseconds: Milliseconds

### `GetReverse() -> reverse`
- Statut : **verifie en jeu : present**
- Retours : reverse: bool

### `GetRotation() -> rotationRadians`
- Statut : **verifie en jeu : present**
- Retours : rotationRadians: number

### `GetUseAuraDisplayTime() -> useAuraDisplayTime`
- Statut : **verifie en jeu : present**
- Retours : useAuraDisplayTime: bool

### `IsPaused() -> isPaused`
- Statut : **verifie en jeu : present**
- Retours : isPaused: bool

### `Pause()`
- Statut : **verifie en jeu : present**

### `Resume()`
- Statut : **verifie en jeu : present**

### `SetBlingTexture(texture, colorR, colorG, colorB, colorA)`
- Statut : **verifie en jeu : present**
- Arguments : texture: FileAsset; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCooldown(start, duration, modRate)`
- Statut : **verifie en jeu : present**
- Arguments : start: Seconds; duration: Seconds; modRate: number = 1
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetCooldownDuration(duration, modRate)`
- Statut : **verifie en jeu : present**
- Arguments : duration: Seconds; modRate: number = 1
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetCooldownFromDurationObject(duration, clearIfZero)`
- Statut : **verifie en jeu : present**
- Arguments : duration: LuaDurationObject; clearIfZero: bool = True
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetCooldownFromExpirationTime(expirationTime, duration, modRate)`
- Statut : **verifie en jeu : present**
- Arguments : expirationTime: Seconds; duration: Seconds; modRate: number = 1
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetCooldownUNIX(start, duration, modRate)`
- Statut : **verifie en jeu : present**
- Arguments : start: number; duration: number; modRate: number = 1
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetCountdownAbbrevThreshold(seconds)`
- Statut : **verifie en jeu : present**
- Role : Sets the threshold below which cooldown numbers are displayed as an abbreviated form without a unit suffix (eg. '1:31').
- Arguments : seconds: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCountdownFont(fontName)`
- Statut : **verifie en jeu : present**
- Arguments : fontName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCountdownFormatter(formatter)`
- Statut : **verifie en jeu : present**
- Arguments : formatter: NumericFormatter?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCountdownMillisecondsThreshold(seconds)`
- Statut : **verifie en jeu : present**
- Role : Sets the threshold below which cooldown numbers are displayed as a decimal value with one place for milliseconds (eg. '8.7').
- Arguments : seconds: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDrawBling(drawBling)`
- Statut : **verifie en jeu : present**
- Arguments : drawBling: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetDrawEdge(drawEdge)`
- Statut : **verifie en jeu : present**
- Arguments : drawEdge: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetDrawSwipe(drawSwipe)`
- Statut : **verifie en jeu : present**
- Arguments : drawSwipe: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetEdgeColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetEdgeScale(scale)`
- Statut : **verifie en jeu : present**
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetEdgeTexture(texture, colorR, colorG, colorB, colorA)`
- Statut : **verifie en jeu : present**
- Arguments : texture: FileAsset; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHideCountdownNumbers(hideNumbers)`
- Statut : **verifie en jeu : present**
- Arguments : hideNumbers: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinimumCountdownDuration(milliseconds)`
- Statut : **verifie en jeu : present**
- Role : Controls the minimum duration above which countdown text will be shown. This is applied based upon the total duration of the cooldown, not the remaining duration as it ticks down.
- Arguments : milliseconds: Milliseconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPaused(paused)`
- Statut : **verifie en jeu : present**
- Arguments : paused: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetReverse(reverse)`
- Statut : **verifie en jeu : present**
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRotation(rotationRadians)`
- Statut : **verifie en jeu : present**
- Arguments : rotationRadians: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSwipeColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetSwipeTexture(texture, colorR, colorG, colorB, colorA)`
- Statut : **verifie en jeu : present**
- Arguments : texture: FileAsset?; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTexCoordRange(low, high)`
- Statut : **verifie en jeu : present**
- Arguments : low: vector2; high: vector2
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseAuraDisplayTime(useAuraDisplayTime)`
- Statut : **verifie en jeu : present**
- Role : Aura durations are displayed slightly differently than cooldown durations. Setting this to true will adjust the display logic to stay in sync with aura timers.
- Arguments : useAuraDisplayTime: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseCircularEdge(useCircularEdge)`
- Statut : **verifie en jeu : present**
- Arguments : useCircularEdge: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

