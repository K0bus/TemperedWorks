---
title: Ref API - C_DateAndTime
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DateAndTime` (namespace `C_DateAndTime`) : 11 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DateAndTime.AdjustTimeByDays(date, days) -> newDate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)
- Arguments : date: CalendarTime; days: number
- Retours : newDate: CalendarTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DateAndTime.AdjustTimeByMinutes(date, minutes) -> newDate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : date: CalendarTime; minutes: number
- Retours : newDate: CalendarTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DateAndTime.AdjustTimeByMonths(date, months) -> newDate`
- Statut : **verifie en jeu : present**
- Arguments : date: CalendarTime; months: number
- Retours : newDate: CalendarTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DateAndTime.CompareCalendarTime(lhsCalendarTime, rhsCalendarTime) -> comparison`
- Statut : **verifie en jeu : present**
- Arguments : lhsCalendarTime: CalendarTime; rhsCalendarTime: CalendarTime
- Retours : comparison: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DateAndTime.GetCalendarTimeFromEpoch(epoch) -> date`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : epoch: BigUInteger
- Retours : date: CalendarTime
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DateAndTime.GetCurrentCalendarTime() -> date`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (Communities, Calendar, FrameXMLUtil)
- Retours : date: CalendarTime

### `C_DateAndTime.GetSecondsUntilDailyReset() -> seconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AnimaDiversionUI)
- Retours : seconds: time_t

### `C_DateAndTime.GetSecondsUntilWeeklyReset() -> seconds`
- Statut : **verifie en jeu : present**
- Retours : seconds: time_t

### `C_DateAndTime.GetServerTimeLocal() -> serverTimeLocal`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : serverTimeLocal: time_t

### `C_DateAndTime.GetWeeklyResetStartTime() -> seconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Retours : seconds: time_t

### `C_DateAndTime.IsDayTime() -> isDayTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)
- Retours : isDayTime: bool

## Evenements

### `DIEL_CYCLE_CHANGED`
- Role : Signaled when the game time transitions between day and night.
- Arguments : isDayTime: bool

## Types

### `TimeEventFlag` (Enumeration)
- Valeurs : GlueScreenShortcut=1, WeeklyReset=2, GlobalLaunch=4

