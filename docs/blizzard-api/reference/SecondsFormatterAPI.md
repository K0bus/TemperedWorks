---
title: Ref API - SecondsFormatterAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SecondsFormatterAPI` (fonctions globales) : 35 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanApproximate(seconds) -> canApproximate`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the given number of seconds is within an appropriate range for approximated formatting.
- Arguments : seconds: Seconds
- Retours : canApproximate: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `CanRoundUpIntervals() -> canRound`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the formatter can promote values to higher interval bands.
- Retours : canRound: bool

### `CanRoundUpLastUnit() -> canRound`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the formatter should round the final unit up rather than down.
- Retours : canRound: bool

### `EvaluateDesiredUnitCount(seconds) -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the unit count that a given number of seconds will use for formatting.
- Arguments : seconds: Seconds
- Retours : count: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `EvaluateMaxInterval(seconds) -> interval`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum interval band that a given number of seconds will use for formatting.
- Arguments : seconds: Seconds
- Retours : interval: SecondsFormatterInterval
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `EvaluateMinInterval(seconds) -> interval`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the minimum interval band that a given number of seconds will use for formatting.
- Arguments : seconds: Seconds
- Retours : interval: SecondsFormatterInterval
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `Format(seconds, abbreviation) -> formattedSeconds`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats a number of seconds and returns the resulting string.
- Arguments : seconds: Seconds; abbreviation: SecondsFormatterAbbreviation?
- Retours : formattedSeconds: string
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `FormatZero(abbreviation) -> formattedSeconds`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns formatted string representing a zero second duration.
- Arguments : abbreviation: SecondsFormatterAbbreviation?
- Retours : formattedSeconds: string
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetApproximationSeconds() -> approximationSeconds`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the threshold below which numeric values are formatted as approximated strings.
- Retours : approximationSeconds: Seconds

### `GetConvertToLower() -> convert`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the formatter should lowercase all unit format strings.
- Retours : convert: bool

### `GetDefaultAbbreviation() -> abbreviation`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the default abbreviation mode used for formatting.
- Retours : abbreviation: SecondsFormatterAbbreviation?

### `GetDesiredUnitCount() -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the desired unit count for formatting.
- Retours : count: number?

### `GetDesiredUnitCountCurve() -> curve`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the desired unit count curve for formatting.
- Retours : curve: LuaCurveObject?

### `GetMaxInterval() -> interval`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum interval band permitted for formatting.
- Retours : interval: SecondsFormatterInterval?

### `GetMaxIntervalCurve() -> curve`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum interval band curve permitted for formatting.
- Retours : curve: LuaCurveObject?

### `GetMillisecondsThreshold() -> threshold`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the threshold below which a value will be formatted as a decimal number of seconds with one place for milliseconds (eg. '3.4')
- Retours : threshold: Seconds

### `GetMinInterval() -> interval`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the minimum interval band permitted for formatting.
- Retours : interval: SecondsFormatterInterval?

### `GetMinIntervalCurve() -> curve`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the minimum interval band curve permitted for formatting.
- Retours : curve: LuaCurveObject?

### `GetRounding() -> rounding`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns how fractional seconds are rounded when not displaying milliseconds.
- Retours : rounding: SecondsFormatterRounding

### `GetStripIntervalWhitespace() -> strip`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the whitespace stripping mode of the formatter.
- Retours : strip: SecondsFormatterIntervalWhitespace

### `Reset()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Resets all stored configuration of the formatter.
- Usage dans l'UI Blizzard : 3 appels (SocialUI, Menu)

### `SetApproximationSeconds(seconds)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the formatter to render numeric values between zero and this value as approximated strings (eg. '< 1m').
- Arguments : seconds: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCanRoundUpIntervals(canRound)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the formatter to promote intervals if values are large enough (eg. '60m' -> '1h').
- Arguments : canRound: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCanRoundUpLastUnit(canRound)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the formatter to round the last formatted unit up, rather than down.
- Arguments : canRound: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetConvertToLower(convert)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the formatter to convert all interval format strings to lowercase.
- Arguments : convert: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDefaultAbbreviation(abbreviation)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the default abbreviation mode used for formatting.
- Arguments : abbreviation: SecondsFormatterAbbreviation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesiredUnitCount(count)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the desired unit count used for formatting.
- Arguments : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesiredUnitCountCurve(curve)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the desired unit count used for formatting to a curve that will be evaluated with seconds values to produce a desired unit count.
- Arguments : curve: LuaCurveObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxInterval(interval)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the maximum interval band used for formatting.
- Arguments : interval: SecondsFormatterInterval
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxIntervalCurve(curve)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the maximum interval band used for formatting to a curve that will be evaluated with seconds values to produce a value matching a SecondsFormatterInterval enum member.
- Arguments : curve: LuaCurveObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMillisecondsThreshold(threshold)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the threshold below which a value will be formatted as a decimal number of seconds with one place for milliseconds (eg. '3.4')
- Arguments : threshold: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinInterval(interval)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the minimum interval band used for formatting.
- Arguments : interval: SecondsFormatterInterval
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinIntervalCurve(curve)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the minimum interval band used for formatting to a curve that will be evaluated with seconds values to produce a value matching a SecondsFormatterInterval enum member.
- Arguments : curve: LuaCurveObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRounding(rounding)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets how fractional seconds are rounded when not displaying milliseconds.
- Arguments : rounding: SecondsFormatterRounding
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStripIntervalWhitespace(strip)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the whitespace stripping mode for the formatter.
- Arguments : strip: SecondsFormatterIntervalWhitespace
- Restrictions : SecretArguments=AllowedWhenUntainted

