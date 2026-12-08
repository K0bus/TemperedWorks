---
title: Ref API - LuaDurationManualClockAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaDurationManualClockAPI` (fonctions globales) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AdvanceTime(delta)`
- Statut : **verifie en jeu : present**
- Role : Advances the clock by a specified number of seconds.
- Arguments : delta: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ResetTime()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Resets the clock to a zero time value.

### `RewindTime(delta)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Rewinds the clock by a specified number of seconds.
- Arguments : delta: Seconds
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTime(time)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the current clock timestamp to a given value.
- Arguments : time: FrameTime
- Restrictions : SecretArguments=AllowedWhenUntainted

