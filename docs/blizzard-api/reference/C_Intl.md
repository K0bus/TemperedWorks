---
title: Ref API - C_Intl
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Intl` (namespace `C_Intl`) : 27 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Intl.CompareStrings(left, right, strength) -> result`
- Statut : **verifie en jeu : present**
- Role : Compares two UTF-8 strings using the options specified on a collator.
- Arguments : left: cstring; right: cstring; strength: CollationStrength
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.CreateLocaleContext(locale) -> context`
- Statut : **verifie en jeu : present**
- Role : Creates a locale context object for locale-scoped internationalization operations.
- Arguments : locale: cstring
- Retours : context: LuaLocaleContext
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Intl.FindBreaks(text, breakType) -> byteOffsets`
- Statut : **verifie en jeu : present**
- Role : Opens a break iterator for locating text boundaries in a specified locale.
- Arguments : text: cstring; breakType: BreakType
- Retours : byteOffsets: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FindStringMatches(text, pattern, strength) -> byteOffsets`
- Statut : **verifie en jeu : present**
- Role : Creates a string search iterator using a collator and returns every match position.
- Arguments : text: cstring; pattern: cstring; strength: CollationStrength
- Retours : byteOffsets: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FoldCase(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Case-folds the characters in a string; case-folding is locale-independent and not context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FormatCurrency(number, currencyCode) -> result`
- Statut : **verifie en jeu : present**
- Role : Formats a double as a localized currency value using the provided ISO 4217 currency code.
- Arguments : number: number; currencyCode: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FormatDate(unixTimeSeconds, style, timeZone) -> result`
- Statut : **verifie en jeu : present**
- Role : Formats Unix time as localized date text using locale date patterns, symbols, style, and optional time zone.
- Arguments : unixTimeSeconds: number; style: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FormatDateTime(unixTimeSeconds, dateStyle, timeStyle, timeZone) -> result`
- Statut : **verifie en jeu : present**
- Role : Formats Unix time as localized date and time text using locale patterns, symbols, styles, and optional time zone.
- Arguments : unixTimeSeconds: number; dateStyle: DateTimeStyle; timeStyle: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FormatNumber(number, style) -> result`
- Statut : **verifie en jeu : present**
- Role : Formats a double with locale number formatting using locale symbols, grouping, and the selected non-currency style.
- Arguments : number: number; style: NumberStyle
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.FormatTime(unixTimeSeconds, style, timeZone) -> result`
- Statut : **verifie en jeu : present**
- Role : Formats Unix time as localized time text using locale time patterns, symbols, style, and optional time zone.
- Arguments : unixTimeSeconds: number; style: DateTimeStyle; timeZone: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.GetCharacterProperties(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns Unicode property values for the first code point in a string.
- Arguments : text: cstring
- Retours : result: CharacterProperties
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.GetCurrencyFractionDigits(currencyCode) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns the number of fraction digits that should be displayed for the given currency.
- Arguments : currencyCode: cstring
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.GetCurrencyName(currencyCode, nameStyle) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns the display name for a currency in the given locale.
- Arguments : currencyCode: cstring; nameStyle: CurrencyNameStyle
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.GetCurrentLocale() -> result`
- Statut : **verifie en jeu : present**
- Role : Gets the current locale used by C_Intl.
- Retours : result: cstring

### `C_Intl.GetDisplayName(displayLocale) -> result`
- Statut : **verifie en jeu : present**
- Role : Gets a display name suitable for the specified locale.
- Arguments : displayLocale: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.GetSortKey(text, strength) -> sortKey`
- Statut : **verifie en jeu : present**
- Role : Transforms a string into a collation sort key.
- Arguments : text: cstring; strength: CollationStrength
- Retours : sortKey: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.IsNormalized(text, form) -> isNormalized`
- Statut : **verifie en jeu : present**
- Role : Tests if the string is normalized according to the specified normalization form.
- Arguments : text: cstring; form: NormalizationForm
- Retours : isNormalized: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Intl.Length(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Counts character break boundaries in UTF-8 text.
- Arguments : text: cstring
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.Normalize(text, form) -> result`
- Statut : **verifie en jeu : present**
- Role : Writes the normalized form of the source string to the destination string.
- Arguments : text: cstring; form: NormalizationForm
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.ParseCurrency(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Parses an entire localized currency string into a double amount and ISO 4217 currency code.
- Arguments : text: cstring
- Retours : result: CurrencyParseResult
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.ParseNumber(text, style) -> result`
- Statut : **verifie en jeu : present**
- Role : Parses an entire localized number string into a double using the selected non-currency number formatter.
- Arguments : text: cstring; style: NumberStyle
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.SelectPlural(number, pluralType) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns the keyword of the first plural rule that applies to a number.
- Arguments : number: number; pluralType: PluralType
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.ToLower(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Lowercases the characters in a string; casing is locale-dependent and context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.ToTitle(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Titlecases a string using titlecase positions determined by the default Unicode algorithm.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.ToUpper(text) -> result`
- Statut : **verifie en jeu : present**
- Role : Uppercases the characters in a string; casing is locale-dependent and context-sensitive.
- Arguments : text: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.TransformLocale(transform) -> result`
- Statut : **verifie en jeu : present**
- Role : Applies a locale transform to the current locale and returns the transformed locale string.
- Arguments : transform: LocaleTransform
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Intl.Transliterate(text, transliteratorID) -> result`
- Statut : **verifie en jeu : present**
- Role : Opens a system transliterator by ID and transliterates the text in place.
- Arguments : text: cstring; transliteratorID: cstring
- Retours : result: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted, TransliteratorAllowed

