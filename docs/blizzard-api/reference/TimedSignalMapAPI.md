---
title: Ref API - TimedSignalMapAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TimedSignalMapAPI` (fonctions globales) : 8 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

An object that manages a collection of integer keys, each scheduled to signal at a specific time. When a key's time arrives it is removed from the map and passed to the map's callback, letting you track many keyed deadlines through a single callback rather than scheduling each one individually.

## Fonctions

### `CancelAllSignals()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Cancels all scheduled signals.
- Restrictions : RequiresTimedSignalMapAccess

### `CancelSignal(key)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Cancels the scheduled signal for the specified key, if one exists.
- Arguments : key: number
- Restrictions : RequiresTimedSignalMapAccess, SecretArguments=AllowedWhenUntainted

### `GetNextSignal() -> key, time`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the next key due to signal along with its scheduled time.
- Retours : key: number; time: FrameTime
- Restrictions : RequiresTimedSignalMapAccess

### `GetSignalCount() -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the number of keys currently scheduled to signal.
- Retours : count: size
- Restrictions : RequiresTimedSignalMapAccess

### `GetSignalTime(key) -> time`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the absolute time at which the specified key is scheduled to signal.
- Arguments : key: number
- Retours : time: FrameTime?
- Restrictions : ConstSecretAccessor, RequiresTimedSignalMapAccess, SecretArguments=AllowedWhenUntainted

### `HasSignal(key) -> hasSignal`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns whether the specified key is currently scheduled to signal.
- Arguments : key: number
- Retours : hasSignal: bool
- Restrictions : ConstSecretAccessor, RequiresTimedSignalMapAccess, SecretArguments=AllowedWhenUntainted

### `SignalAfter(key, secondsFromNow)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Schedules the specified key to signal after a delay from the current time, replacing any existing schedule for that key.
- Arguments : key: number; secondsFromNow: Seconds
- Restrictions : RequiresTimedSignalMapAccess, SecretArguments=AllowedWhenUntainted

### `SignalAt(key, time)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Schedules the specified key to signal at an absolute time, replacing any existing schedule for that key.
- Arguments : key: number; time: FrameTime
- Restrictions : RequiresTimedSignalMapAccess, SecretArguments=AllowedWhenUntainted

