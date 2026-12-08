---
title: Ref API - SimpleMovieAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleMovieAPI` (fonctions globales) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `EnableSubtitles(enable)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StartMovie(movieID, looping) -> success, returnCode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : movieID: number; looping: bool = False
- Retours : success: bool; returnCode: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StartMovieByName(movieName, looping, resolution) -> success, returnCode`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : movieName: cstring; looping: bool = False; resolution: number = 0
- Retours : success: bool; returnCode: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StopMovie()`
- Statut : **en jeu : ABSENT** (la doc le liste)

