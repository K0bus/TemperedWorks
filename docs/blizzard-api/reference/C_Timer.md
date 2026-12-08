---
title: Ref API - C_Timer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UITimer` (namespace `C_Timer`) : 4 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Timer.After(seconds, callback)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 134 appels (Tutorials, BoostTutorial, FrameXML)
- Arguments : seconds: number; callback: TimerCallback
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Timer.NewTicker(seconds, callback, iterations) -> cbObject`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 51 appels (SharedXML, GamepadActionBars, GlueXML)
- Arguments : seconds: number; callback: TickerCallback; iterations: number?
- Retours : cbObject: TickerCallback
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Timer.NewTimedSignalMap(callback) -> signalMap`
- Statut : **verifie en jeu : present**
- Role : Creates a new timed signal map that invokes the supplied callback with each key as it becomes due.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : callback: TimedSignalMapCallback
- Retours : signalMap: TimedSignalMap
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Timer.NewTimer(seconds, callback) -> cbObject`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 113 appels (NewPlayerExperience, GlueXML, Tutorials)
- Arguments : seconds: number; callback: TickerCallback
- Retours : cbObject: TickerCallback
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `TickerCallback` (CallbackType)

### `TimerCallback` (CallbackType)

