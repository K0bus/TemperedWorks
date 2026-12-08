---
title: Ref API - C_CombatLogSecure
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CombatLogSecure` (namespace `C_CombatLogSecure`) : 9 fonctions, 3 evenements, 0 types. Environnement : SecureOnly. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CombatLogSecure.AddEventFilter()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (CombatLogProcessor)
- Restrictions : HasRestrictions

### `C_CombatLogSecure.ClearEventFilters()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Restrictions : HasRestrictions

### `C_CombatLogSecure.CreateCombatLogMessage(message, colorR, colorG, colorB, order)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (CombatLogProcessor)
- Arguments : message: string; colorR: number; colorG: number; colorB: number; order: CombatLogMessageOrder
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatLogSecure.GetCurrentEntryInfo()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (CombatLogProcessor)
- Restrictions : HasRestrictions

### `C_CombatLogSecure.GetCurrentEventInfo()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Restrictions : HasRestrictions

### `C_CombatLogSecure.GetEntryCount(ignoreFilter) -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Arguments : ignoreFilter: bool = False
- Retours : count: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatLogSecure.SeekToNewestEntry(ignoreFilter) -> isValidEntry`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Arguments : ignoreFilter: bool = False
- Retours : isValidEntry: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatLogSecure.SeekToPreviousEntry(ignoreFilter) -> isValidEntry`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (CombatLogProcessor)
- Arguments : ignoreFilter: bool = False
- Retours : isValidEntry: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatLogSecure.ShouldShowCurrentEntry() -> shouldShow`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Retours : shouldShow: bool
- Restrictions : HasRestrictions

## Evenements

### `COMBAT_LOG_APPLY_FILTER_SETTINGS`
- Arguments : filterSettings: LuaValueVariant
- Restrictions : CallbackEvent, HasRestrictions

### `COMBAT_LOG_MESSAGE`
- Arguments : message: string; colorR: number; colorG: number; colorB: number; order: CombatLogMessageOrder

### `COMBAT_LOG_REFILTER_ENTRIES`
- Arguments : aucun documente
- Restrictions : CallbackEvent, HasRestrictions

