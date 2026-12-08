---
title: Ref API - math
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaMathExtensions` (namespace `math`) : 11 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `math.clamp(value, minimum, maximum) -> clampedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Clamps a value to the inclusive range defined by the minimum and maximum values.
- Arguments : value: number; minimum: number; maximum: number
- Retours : clampedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.isfinite(value) -> finite`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns whether a value is finite.
- Arguments : value: number
- Retours : finite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.isinf(value) -> infinite`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns whether a value is positive or negative infinity.
- Arguments : value: number
- Retours : infinite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.isnan(value) -> nan`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns whether a value is NaN.
- Arguments : value: number
- Retours : nan: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.lerp(startValue, endValue, amount) -> interpolatedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Linearly interpolates between two values.
- Arguments : startValue: number; endValue: number; amount: number
- Retours : interpolatedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.normalize(value, minimum, maximum) -> normalizedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the relative position of a value within a range, where the minimum maps to 0 and the maximum maps to 1.
- Arguments : value: number; minimum: number; maximum: number
- Retours : normalizedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.remap(value, sourceMinimum, sourceMaximum, destinationMinimum, destinationMaximum) -> remappedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Maps a value from one range to the corresponding position in another range.
- Arguments : value: number; sourceMinimum: number; sourceMaximum: number; destinationMinimum: number; destinationMaximum: number
- Retours : remappedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.round(value, decimalPlaces) -> roundedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Rounds a value to the specified number of decimal places, with halfway values rounded away from zero.
- Arguments : value: number; decimalPlaces: number = 0
- Retours : roundedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.saturate(value) -> saturatedValue`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Clamps a value to the inclusive range [0, 1].
- Arguments : value: number
- Retours : saturatedValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.sign(value) -> sign`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns -1 for negative values, 0 for zero, and 1 for positive values.
- Arguments : value: number
- Retours : sign: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `math.wrap(value, minimum, maximum) -> wrapped`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Wraps a value into the half-open range [minimum, maximum).
- Arguments : value: number; minimum: number; maximum: number
- Retours : wrapped: number
- Restrictions : SecretArguments=AllowedWhenUntainted

