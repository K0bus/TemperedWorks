---
title: Ref API - LuaDurationObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaDurationObjectAPI` (fonctions globales) : 31 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `Assign(other)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Copies another duration object and assigns it to this one.
- Arguments : other: LuaDurationObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Copy() -> copy`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a copy of this duration object.
- Retours : copy: LuaDurationObject
- Restrictions : ReturnsNeverSecret

### `EvaluateElapsedDuration(curve, modifier) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the elapsed duration in seconds and evaluates it against a supplied curve.
- Arguments : curve: LuaCurveObjectBase; modifier: DurationTimeModifier = RealTime
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret

### `EvaluateElapsedPercent(curve, modifier) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the elapsed duration as a percentage value and evaluates it against a supplied curve.
- Arguments : curve: LuaCurveObjectBase; modifier: DurationTimeModifier = RealTime
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret

### `EvaluateRemainingDuration(curve, modifier) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the remaining duration in seconds and evaluates it against a supplied curve.
- Arguments : curve: LuaCurveObjectBase; modifier: DurationTimeModifier = RealTime
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret

### `EvaluateRemainingPercent(curve, modifier) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the remaining duration as a percentage value and evaluates it against a supplied curve.
- Arguments : curve: LuaCurveObjectBase; modifier: DurationTimeModifier = RealTime
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret

### `EvaluateTotalDuration(curve, modifier) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the total duration in seconds and evaluates it against a supplied curve.
- Arguments : curve: LuaCurveObjectBase; modifier: DurationTimeModifier = RealTime
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret

### `FormatElapsedDuration(formatter, modifier) -> formatted`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats the elapsed duration of this object to a string.
- Arguments : formatter: NumericFormatter; modifier: DurationTimeModifier = RealTime
- Retours : formatted: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenNumericFormatterSecret

### `FormatRemainingDuration(formatter, modifier) -> formatted`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats the remaining duration of this object to a string.
- Arguments : formatter: NumericFormatter; modifier: DurationTimeModifier = RealTime
- Retours : formatted: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenNumericFormatterSecret

### `FormatTotalDuration(formatter, modifier) -> formatted`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats the total duration of this object to a string.
- Arguments : formatter: NumericFormatter; modifier: DurationTimeModifier = RealTime
- Retours : formatted: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenNumericFormatterSecret

### `GetClock() -> clock`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the clock source used by this object.
- Retours : clock: LuaDurationClock?

### `GetClockTime() -> clockTime`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the current time of the clock source used by this object.
- Retours : clockTime: FrameTime

### `GetElapsedDuration(modifier) -> elapsedDuration`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the elapsed duration of the stored time span.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : elapsedDuration: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetElapsedPercent(modifier) -> elapsedPercent`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the elapsed duration as a percentage value.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : elapsedPercent: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetEndTime(modifier) -> endTime`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the end time of the stored time span.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : endTime: FrameTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetModRate() -> modRate`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the divisor used to convert a duration from real time to base time.
- Retours : modRate: number

### `GetRemainingDuration(modifier) -> remainingDuration`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the remaining duration of the stored time span.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : remainingDuration: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetRemainingPercent(modifier) -> remainingPercent`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the remaining duration as a percentage value.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : remainingPercent: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetStartTime(modifier) -> startTime`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the start time of the stored time span.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : startTime: FrameTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetTotalDuration(modifier) -> totalDuration`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the total duration of the stored time span.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : totalDuration: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `HasExpired(modifier) -> hasExpired`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true once the duration has reached its end time.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : hasExpired: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `HasSecretValues() -> hasSecretValues`
- Statut : **verifie en jeu : present**
- Role : Returns true if the duration has been configured with any secret values.
- Retours : hasSecretValues: bool
- Restrictions : ReturnsNeverSecret

### `HasStarted(modifier) -> hasStarted`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true once the duration has reached its start time.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : hasStarted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsActive(modifier) -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true while the duration is at or after its start time and before its end time.
- Arguments : modifier: DurationTimeModifier = RealTime
- Retours : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsZero() -> isZero`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if the duration object is measuring a zero duration time span.
- Retours : isZero: bool

### `Reset()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Resets the duration object to represent a zero duration time span.
- Usage dans l'UI Blizzard : 3 appels (SocialUI, Menu)

### `SetClock(clock)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the clock source used by this object.
- Arguments : clock: LuaDurationClock?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTimeFromEnd(endTime, duration, modRate)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the duration object to represent an end time and a duration.
- Arguments : endTime: FrameTime; duration: Seconds; modRate: number = 1
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTimeFromStart(startTime, duration, modRate)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the duration object to represent a start time and a duration.
- Arguments : startTime: FrameTime; duration: Seconds; modRate: number = 1
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTimeSpan(startTime, endTime)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the duration object to represent a fixed start and end time span. If the end time is earlier than the start time, the duration will clamp to zero.
- Arguments : startTime: FrameTime; endTime: FrameTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetToDefaults()`
- Statut : **verifie en jeu : present**
- Role : Resets all state on the duration, and clears the secret values flag.
- Usage dans l'UI Blizzard : 7 appels (Menu)

