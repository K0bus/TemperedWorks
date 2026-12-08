---
title: Ref API - Locale
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Locale` (fonctions globales) : 5 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAvailableLocaleInfo(ignoreLocaleRestrictions) -> localeInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)
- Arguments : ignoreLocaleRestrictions: bool = False
- Retours : localeInfos: table<LocaleInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAvailableLocales(ignoreLocaleRestrictions) -> localeName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : ignoreLocaleRestrictions: bool = False
- Retours : localeName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetCurrentRegion() -> region`
- Statut : **verifie en jeu : present**
- Retours : region: number

### `GetLocale() -> localeName`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (TimerunningCharacterCreate, LoadLocale, CharacterCreate)
- Retours : localeName: cstring

### `GetOSLocale() -> localeName`
- Statut : **verifie en jeu : present**
- Retours : localeName: cstring

## Types

### `LocaleInfo` (Structure)
- Champs : localeId: number; localeName: cstring

