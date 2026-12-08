---
title: Ref API - C_StringUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `StringUtil` (namespace `C_StringUtil`) : 14 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_StringUtil.CreateAbbreviatedNumberFormatter() -> formatter`
- Statut : **verifie en jeu : present**
- Role : Creates a numeric formatter that converts numbers to abbreviated strings, eg. 123456 -> '123k'.
- Retours : formatter: AbbreviatedNumberFormatter

### `C_StringUtil.CreateNumericRuleFormatter() -> formatter`
- Statut : **verifie en jeu : present**
- Role : Creates a numeric formatter that converts numbers to strings with flexible rulesets.
- Retours : formatter: NumericRuleFormatter

### `C_StringUtil.CreateSecondsFormatter() -> formatter`
- Statut : **verifie en jeu : present**
- Role : Creates a numeric formatter that converts numbers measuring durations in seconds to strings, eg. 93 -> '1m 33s'.
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Retours : formatter: SecondsFormatter

### `C_StringUtil.EscapeDecimalNonPrintables(text) -> escapedText`
- Statut : **verifie en jeu : present**
- Role : Returns a string with ASCII control characters (except 
, , and 	) and invalid UTF-8 bytes replaced by decimal escape sequences (e.g. \127).
- Usage dans l'UI Blizzard : 3 appels (ScriptErrorsFrame)
- Arguments : text: stringView
- Retours : escapedText: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.EscapeLuaFormatString(text) -> escapedText`
- Statut : **verifie en jeu : present**
- Role : Returns a string with Lua format string tokens ('%') escaped.
- Arguments : text: string
- Retours : escapedText: stringView
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.EscapeLuaPatterns(text) -> escapedText`
- Statut : **verifie en jeu : present**
- Role : Returns a string with all Lua pattern characters escaped.
- Arguments : text: stringView
- Retours : escapedText: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.EscapeQuotedCodes(text) -> escaped`
- Statut : **verifie en jeu : present**
- Role : Returns a string with all quoted code sequences ('|' characters) escaped.
- Usage dans l'UI Blizzard : 2 appels (SharedXML)
- Arguments : text: string
- Retours : escaped: stringView
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.FloorToNearestString(number) -> text`
- Statut : **verifie en jeu : present**
- Arguments : number: number
- Retours : text: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.RemoveContiguousSpaces(text, maxAllowedSpaces) -> trimmedText`
- Statut : **verifie en jeu : present**
- Role : Returns a string with all contiguous occurrences of ASCII space characters truncated.
- Arguments : text: stringView; maxAllowedSpaces: number
- Retours : trimmedText: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.RoundToNearestString(number) -> text`
- Statut : **verifie en jeu : present**
- Arguments : number: number
- Retours : text: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.StripHyperlinks(text, maintainColor, maintainBrackets, stripNewlines, maintainAtlases, maintainTextures) -> stripped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SharedTalentUI, PerksProgram, Minimap)
- Arguments : text: string; maintainColor: bool = False; maintainBrackets: bool = False; stripNewlines: bool = False; maintainAtlases: bool = False; maintainTextures: bool = False
- Retours : stripped: stringView
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.StripTextureMarkupForLooseFiles(text) -> stripped`
- Statut : **verifie en jeu : present**
- Arguments : text: string
- Retours : stripped: stringView
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.TruncateWhenZero(number) -> text`
- Statut : **verifie en jeu : present**
- Role : Formats the given number to a string as an integer (rounding down). If the integer is zero, returns an empty string.
- Arguments : number: number
- Retours : text: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_StringUtil.WrapString(infix, prefix, suffix) -> text`
- Statut : **verifie en jeu : present**
- Role : Returns a string with 'prefix' and 'suffix' joined to 'infix' iif 'infix' is not an empty string. Else, an empty string is returned.
- Arguments : infix: stringView; prefix: stringView?; suffix: stringView?
- Retours : text: string
- Restrictions : SecretArguments=AllowedWhenTainted

## Types

### `StripHyperlinkOptions` (Structure)
- Champs : maintainColor: bool = False; maintainBrackets: bool = False; stripNewlines: bool = False; maintainAtlases: bool = False; maintainTextures: bool = False

