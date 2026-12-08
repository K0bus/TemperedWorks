---
title: Ref API - UnitHealPredictionCalculatorAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UnitHealPredictionCalculatorAPI` (fonctions globales) : 35 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `EvaluateCurrentHealthPercent(curve) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the percentage of current unit health and evaluates it against the supplied curve.
- Arguments : curve: LuaCurveObjectBase
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `EvaluateMissingHealthPercent(curve) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates the percentage of missing unit health and evaluates it against the supplied curve.
- Arguments : curve: LuaCurveObjectBase
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetCurrentHealth() -> currentHealth`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base amount of unit health.
- Retours : currentHealth: number

### `GetCurrentHealthPercent() -> currentHealthPercent`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the percentage of current unit health.
- Retours : currentHealthPercent: number

### `GetDamageAbsorbClampMode() -> damageAbsorbClampMode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured damage absorb clamping mode.
- Retours : damageAbsorbClampMode: UnitDamageAbsorbClampMode
- Restrictions : ReturnsNeverSecret

### `GetDamageAbsorbs() -> amount, clamped`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates damage absorb values and clamping according to the configured options.
- Retours : amount: number; clamped: bool

### `GetHealAbsorbClampMode() -> healAbsorbClampMode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured heal absorb clamping mode.
- Retours : healAbsorbClampMode: UnitHealAbsorbClampMode
- Restrictions : ReturnsNeverSecret

### `GetHealAbsorbMode() -> healAbsorbMode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured heal absorb processing mode.
- Retours : healAbsorbMode: UnitHealAbsorbMode
- Restrictions : ReturnsNeverSecret

### `GetHealAbsorbs() -> amount, clamped`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates heal absorb values and clamping according to the configured options.
- Retours : amount: number; clamped: bool

### `GetIncomingHealClampMode() -> incomingHealClampMode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured incoming heal clamping mode.
- Retours : incomingHealClampMode: UnitIncomingHealClampMode
- Restrictions : ReturnsNeverSecret

### `GetIncomingHealOverflowPercent() -> incomingHealOverflowPercent`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured incoming heal maximum overflow percentage.
- Retours : incomingHealOverflowPercent: number
- Restrictions : ReturnsNeverSecret

### `GetIncomingHeals() -> amount, amountFromHealer, amountFromOthers, clamped`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Calculates incoming heal values and clamping according to the configured options.
- Retours : amount: number; amountFromHealer: number; amountFromOthers: number; clamped: bool

### `GetMaximumDamageAbsorbs() -> maximumDamageAbsorbs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum clamping amount for damage absorbs.
- Retours : maximumDamageAbsorbs: number

### `GetMaximumHealAbsorbs() -> maximumHealAbsorbs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum clamping amount for heal absorbs.
- Retours : maximumHealAbsorbs: number

### `GetMaximumHealth() -> maximumHealth`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base amount of maximum unit health.
- Retours : maximumHealth: number

### `GetMaximumHealthMode() -> maximumHealthMode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured maximum health mode.
- Retours : maximumHealthMode: UnitMaximumHealthMode
- Restrictions : ReturnsNeverSecret

### `GetMaximumIncomingHeals() -> maximumIncomingHeals`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the maximum clamping amount for incoming heals.
- Retours : maximumIncomingHeals: number

### `GetMissingHealth() -> missingHealth`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base amount of missing unit health.
- Retours : missingHealth: number

### `GetMissingHealthPercent() -> missingHealthPercent`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the percentage of missing unit health.
- Retours : missingHealthPercent: number

### `GetPredictedValues() -> predictedValues`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the raw total figures used for data calculations.
- Retours : predictedValues: UnitHealPredictionValues

### `GetTotalDamageAbsorbs() -> totalDamageAbsorbs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base total amount of all applied damage absorb shields.
- Retours : totalDamageAbsorbs: number

### `GetTotalHealAbsorbs() -> totalHealAbsorbs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base total amount of all applied heal absorption effects.
- Retours : totalHealAbsorbs: number

### `GetTotalIncomingHeals() -> totalIncomingHeals`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base total amount of all incoming heals.
- Retours : totalIncomingHeals: number

### `GetTotalIncomingHealsFromHealer() -> totalIncomingHealsFromHealer`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the base total amount of all incoming heals from the healer unit, if any.
- Retours : totalIncomingHealsFromHealer: number

### `HasSecretValues() -> hasSecretValues`
- Statut : **verifie en jeu : present**
- Role : Returns true if the object has been configured with any secret values.
- Retours : hasSecretValues: bool
- Restrictions : ReturnsNeverSecret

### `Reset()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Resets all stored state on the object.
- Usage dans l'UI Blizzard : 3 appels (SocialUI, Menu)

### `ResetPredictedValues()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Resets all stored healing values used for calculations.

### `SetDamageAbsorbClampMode(damageAbsorbClampMode)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the clamping mode used when calculating damage absorb amounts.
- Arguments : damageAbsorbClampMode: UnitDamageAbsorbClampMode
- Restrictions : SecretArguments=NotAllowed

### `SetHealAbsorbClampMode(healAbsorbClampMode)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the clamping mode used when calculating heal absorb amounts.
- Arguments : healAbsorbClampMode: UnitHealAbsorbClampMode
- Restrictions : SecretArguments=NotAllowed

### `SetHealAbsorbMode(healAbsorbMode)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the processing mode used when calculating both heal absorb and incoming heal amounts.
- Arguments : healAbsorbMode: UnitHealAbsorbMode
- Restrictions : SecretArguments=NotAllowed

### `SetIncomingHealClampMode(incomingHealClampMode)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the clamping mode used when calculating incoming heal amounts.
- Arguments : incomingHealClampMode: UnitIncomingHealClampMode
- Restrictions : SecretArguments=NotAllowed

### `SetIncomingHealOverflowPercent(incomingHealOverflowPercent)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the maximum overflow percentage for incoming heals. Increasing this to a value over 1.0 will mean that incoming heals can extend beyond maximum health.
- Arguments : incomingHealOverflowPercent: number
- Restrictions : SecretArguments=NotAllowed

### `SetMaximumHealthMode(maximumHealthMode)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the calculation mode for maximum health values used for clamping.
- Arguments : maximumHealthMode: UnitMaximumHealthMode
- Restrictions : SecretArguments=NotAllowed

### `SetPredictedValues(predictedValues)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the healing values used for all calculations.
- Arguments : predictedValues: UnitHealPredictionValues
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetToDefaults()`
- Statut : **verifie en jeu : present**
- Role : Resets all state on the object, and clears the secret values flag.
- Usage dans l'UI Blizzard : 7 appels (Menu)

