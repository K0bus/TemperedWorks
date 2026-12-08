---
title: Ref API - Localization
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Localization` (fonctions globales) : 11 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AbbreviateLargeNumbers(number, options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (DamageMeter, TextStatusBar, TokenUI)
- Arguments : number: number; options: NumberAbbrevOptions?
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `AbbreviateNumbers(number, options) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 14 appels (Communities, GarrisonUI, ItemButton)
- Arguments : number: number; options: NumberAbbrevOptions?
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `BreakUpLargeNumbers(largeNumber, natural) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 196 appels (UIPanels_Game, GarrisonUI, TokenUI)
- Arguments : largeNumber: number; natural: bool = False
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `CaseAccentInsensitiveParse(name) -> result`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CreateAbbreviateConfig(data) -> config`
- Statut : **verifie en jeu : present**
- Arguments : data: table<NumberAbbreviationBreakpoint>
- Retours : config: AbbreviateConfig
- Restrictions : RequiresRestrictedAbbreviationBreakpoints, SecretArguments=NotAllowed

### `DeclineName(name, gender, declensionSet, namePartType) -> declinedNames`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (DeclensionFrame)
- Arguments : name: cstring; gender: UnitSex?; declensionSet: luaIndex; namePartType: NamePartType?
- Retours : declinedNames: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetDefaultAbbreviationBreakpoints(locale) -> breakpoints`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : locale: WowLocale?
- Retours : breakpoints: table<NumberAbbreviationBreakpoint>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetNumDeclensionSets(name, gender, namePartType) -> numDeclensionSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (DeclensionFrame)
- Arguments : name: cstring; gender: UnitSex?; namePartType: NamePartType?
- Retours : numDeclensionSets: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsEuropeanNumbers() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `LocalizedClassList(isFemale) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLBase)
- Arguments : isFemale: bool = False
- Retours : result: LuaValueVariant
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetEuropeanNumbers(enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `NumberAbbrevOptions` (Structure)
- Champs : breakpointData: table<NumberAbbreviationBreakpoint>?; locale: cstring?; config: AbbreviateConfig?

