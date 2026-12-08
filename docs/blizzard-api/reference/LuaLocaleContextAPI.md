---
title: Ref API - LuaLocaleContextAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaLocaleContextAPI` (fonctions globales) : 22 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CompareStrings(left, right, strength) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Compares two UTF-8 strings using the options specified on a collator.
- Arguments : left: cstring; right: cstring; strength: CollationStrength
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FindBreaks(text, breakType) -> byteOffsets`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Opens a break iterator for locating text boundaries in the context locale.
- Arguments : text: cstring; breakType: BreakType
- Retours : byteOffsets: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FindStringMatches(text, pattern, strength) -> byteOffsets`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Creates a string search iterator using a collator and returns every match position.
- Arguments : text: cstring; pattern: cstring; strength: CollationStrength
- Retours : byteOffsets: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FoldCase(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Case-folds the characters in a string; case-folding is locale-independent and not context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FormatCurrency(number, currencyCode) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats a double as a localized currency value using the provided ISO 4217 currency code.
- Arguments : number: number; currencyCode: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FormatDate(unixTimeSeconds, style, timeZone) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats Unix time as localized date text using locale date patterns, symbols, style, and optional time zone.
- Arguments : unixTimeSeconds: number; style: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FormatDateTime(unixTimeSeconds, dateStyle, timeStyle, timeZone) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats Unix time as localized date and time text using locale patterns, symbols, styles, and optional time zone.
- Arguments : unixTimeSeconds: number; dateStyle: DateTimeStyle; timeStyle: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FormatNumber(number, style) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats a double with locale number formatting using locale symbols, grouping, and the selected non-currency style.
- Arguments : number: number; style: NumberStyle
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `FormatTime(unixTimeSeconds, style, timeZone) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Formats Unix time as localized time text using locale time patterns, symbols, style, and optional time zone.
- Arguments : unixTimeSeconds: number; style: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `GetCurrencyName(currencyCode, style) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the display name for a currency in the context locale.
- Arguments : currencyCode: cstring; style: CurrencyNameStyle
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `GetDisplayName(displayLocale) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Gets a display name suitable for the specified locale.
- Arguments : displayLocale: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `GetLocale() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Gets the locale used by this locale context.
- Usage dans l'UI Blizzard : 3 appels (TimerunningCharacterCreate, LoadLocale, CharacterCreate)
- Retours : result: string

### `GetSortKey(text, strength) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Transforms a string into a collation sort key.
- Arguments : text: cstring; strength: CollationStrength
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `Length(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Counts character break boundaries in UTF-8 text.
- Arguments : text: cstring
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `ParseCurrency(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Parses an entire localized currency string into a double amount and ISO 4217 currency code.
- Arguments : text: cstring
- Retours : result: CurrencyParseResult
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `ParseNumber(text, style) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Parses an entire localized number string into a double using the selected non-currency number formatter.
- Arguments : text: cstring; style: NumberStyle
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `SelectPlural(number, pluralType) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the keyword of the first plural rule that applies to a number.
- Arguments : number: number; pluralType: PluralType
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `SetLocale(locale) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the locale used by this locale context.
- Arguments : locale: cstring
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ToLower(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Lowercases the characters in a string; casing is locale-dependent and context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `ToTitle(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Titlecases a string using titlecase positions determined by the default Unicode algorithm.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `ToUpper(text) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Uppercases the characters in a string; casing is locale-dependent and context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `TransformLocale(transform) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Applies a locale transform to the context locale and returns the transformed locale string.
- Arguments : transform: LocaleTransform
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

