---
title: Ref API - C_SwingTimer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SwingTimer` (namespace `C_SwingTimer`) : 2 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SwingTimer.EnableRangeCheck(swingType, enable)`
- Statut : **verifie en jeu : present**
- Role : Used in conjunction with PlayerSwingRangeUpdate to inform the UI when the current target goes in or out of auto attack range.
- Usage dans l'UI Blizzard : 1 appels (SwingTimer)
- Arguments : swingType: PlayerSwingType; enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SwingTimer.IsTargetWithinSwingRange(swingType) -> isInRange`
- Statut : **verifie en jeu : present**
- Role : Whether the current target is within range of the player's auto attack for the given swing type. Auto attacks only ever apply to the current target, so no other unit can be queried.
- Usage dans l'UI Blizzard : 1 appels (SwingTimer)
- Arguments : swingType: PlayerSwingType
- Retours : isInRange: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PLAYER_SWING`
- Arguments : swingDuration: number; swingType: PlayerSwingType

### `PLAYER_SWING_RANGE_UPDATE`
- Role : Only signaled for swing types that have an active range check. See C_SwingTimer.EnableRangeCheck.
- Arguments : swingType: PlayerSwingType; isInRange: bool; checksRange: bool

## Types

### `PlayerSwingType` (Enumeration)
- Valeurs : MainHand=0, OffHand=1, Ranged=2

