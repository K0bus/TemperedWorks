---
title: Ref API - C_WorldStateInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WorldStateInfo` (namespace `C_WorldStateInfo`) : 0 fonctions, 6 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Evenements

### `CANCEL_PLAYER_COUNTDOWN`
- Arguments : initiatedBy: WOWGUID; informChat: bool; initiatedByName: string?
- Restrictions : SecretInChatMessagingLockdown

### `START_PLAYER_COUNTDOWN`
- Arguments : initiatedBy: WOWGUID; timeRemaining: time_t; totalTime: time_t; informChat: bool; initiatedByName: string?
- Restrictions : SecretInChatMessagingLockdown

### `START_TIMER`
- Arguments : timerType: StartTimerType; timeRemaining: time_t; totalTime: time_t

### `STOP_TIMER_OF_TYPE`
- Arguments : timerType: StartTimerType

### `WORLD_STATE_TIMER_START`
- Arguments : timerID: number

### `WORLD_STATE_TIMER_STOP`
- Arguments : timerID: number

