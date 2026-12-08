---
title: Ref API - Movie
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Movie` (fonctions globales) : 6 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CancelPreloadingMovie(movieId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Arguments : movieId: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetMovieDownloadProgress(movieId) -> inProgress, downloaded, total`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerformanceBar, GlueXML)
- Arguments : movieId: number
- Retours : inProgress: bool; downloaded: BigUInteger; total: BigUInteger
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsMovieLocal(movieId) -> isLocal`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Arguments : movieId: number
- Retours : isLocal: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsMoviePlayable(movieId) -> isPlayable`
- Statut : **verifie en jeu : present**
- Arguments : movieId: number
- Retours : isPlayable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsMovieReadable(movieId) -> readable`
- Statut : **verifie en jeu : present**
- Arguments : movieId: number
- Retours : readable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `PreloadMovie(movieId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Arguments : movieId: number
- Restrictions : SecretArguments=AllowedWhenUntainted

