---
title: Ref API - DurationTextBindingObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DurationTextBindingObjectAPI` (fonctions globales) : 30 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `Assign(other)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Copies another duration text binding and assigns it to this one.
- Arguments : other: DurationTextBinding
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CanFormatText() -> canFormatText`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if this binding has enough configuration to produce formatted text.
- Retours : canFormatText: bool

### `CanUpdateFontString() -> canUpdateText`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if this binding has enough configuration to update its font string with formatted text.
- Retours : canUpdateText: bool

### `ClearTextColorCurve()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Clears the text color curve used by this binding.

### `Copy() -> copy`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a copy of this duration text binding.
- Retours : copy: DurationTextBinding
- Restrictions : ReturnsNeverSecret

### `Disable()`
- Statut : **verifie en jeu : present**
- Role : Disables automatic updates for this duration text binding.

### `Enable()`
- Statut : **verifie en jeu : present**
- Role : Enables automatic updates for this duration text binding.

### `GetDuration() -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns the duration object used by this duration text binding.
- Retours : duration: LuaDurationObject?

### `GetExpiredText() -> text`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the text shown when the duration has fully expired.
- Retours : text: string?

### `GetFontString() -> fontString`
- Statut : **verifie en jeu : present**
- Role : Returns the font string updated by this duration text binding.
- Retours : fontString: SimpleFontString?

### `GetFormattedText() -> text`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the text that would currently be assigned to the configured font string.
- Retours : text: string

### `GetFormattedTextColor() -> color`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the text color that would currently be assigned to the configured font string.
- Retours : color: colorRGBA
- Restrictions : MayReturnNothing

### `GetTextColorCurve() -> curve, property`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the text color curve used by this binding.
- Retours : curve: LuaColorCurveObject; property: DurationTextBindingProperty
- Restrictions : MayReturnNothing

### `GetTimeModifier() -> modifier`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the time modifier used when sampling duration values for this binding.
- Retours : modifier: DurationTimeModifier

### `GetUpdateInterval() -> updateInterval`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the minimum number of seconds between automatic text updates. A value of zero updates every game tick.
- Retours : updateInterval: number

### `GetZeroDurationText() -> text`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the text shown when the duration is not configured, or represents a zero-duration time span.
- Retours : text: string?

### `HasSecretValues() -> hasSecretValues`
- Statut : **verifie en jeu : present**
- Role : Returns true if the duration text binding has been configured with any secret values.
- Retours : hasSecretValues: bool
- Restrictions : ReturnsNeverSecret

### `IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Role : Returns true if this duration text binding updates its font string automatically.
- Retours : enabled: bool

### `SetDuration(duration)`
- Statut : **verifie en jeu : present**
- Role : Configures the duration object used by this duration text binding.
- Arguments : duration: LuaDurationObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Role : Configures whether this duration text binding updates its font string automatically.
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetExpiredText(text)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the text shown when the duration has fully expired.
- Arguments : text: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFontString(fontString)`
- Statut : **verifie en jeu : present**
- Role : Configures the font string updated by this duration text binding.
- Arguments : fontString: SimpleFontString
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFormatter(formatter)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the text format used by this duration text binding to display the remaining duration using the supplied formatter.
- Arguments : formatter: NumericFormatter
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextColorCurve(curve, property)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures this duration text binding to adjust fontstring text color by evaluating a duration property through a curve.
- Arguments : curve: LuaColorCurveObject; property: DurationTextBindingProperty
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextFormat(formatString, components)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the text format used by this duration text binding. The format string may contain '{}' placeholders, each of which is substituted by the corresponding component in the supplied array.
- Arguments : formatString: stringView; components: table<DurationTextBindingFormatComponent>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTimeModifier(modifier)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the time modifier used when sampling duration values for this binding.
- Arguments : modifier: DurationTimeModifier
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetToDefaults()`
- Statut : **verifie en jeu : present**
- Role : Resets this duration text binding to its default state, clearing the configured font string, duration, format, formatter, and fallback text.
- Usage dans l'UI Blizzard : 7 appels (Menu)

### `SetUpdateInterval(updateInterval)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the minimum number of seconds between automatic text updates. A value of zero updates every game tick.
- Arguments : updateInterval: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetZeroDurationText(text)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Configures the text shown when the duration is not configured, or represents a zero-duration time span.
- Arguments : text: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UpdateFontString()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Immediately updates the configured font string from the current duration state.

