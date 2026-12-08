---
title: Ref API - MirrorTimer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MirrorTimer` (fonctions globales) : 2 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetMirrorTimerInfo(timerIndex) -> name, startValue, maxValue, scale, paused, label, spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MirrorTimer)
- Arguments : timerIndex: luaIndex
- Retours : name: cstring; startValue: number; maxValue: number; scale: number; paused: number; label: cstring; spellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetMirrorTimerProgress(timerName) -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MirrorTimer)
- Arguments : timerName: cstring
- Retours : progress: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `MirrorTimerInfo` (Structure)
- Champs : name: cstring; startValue: number; maxValue: number; scale: number; paused: number; label: cstring; spellID: number

