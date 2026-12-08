---
title: Ref API - Cinematic
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Cinematic` (fonctions globales) : 7 fonctions, 6 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CinematicFinished(movieType, userCanceled, didError)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GlueXML, FrameXML)
- Arguments : movieType: CinematicType; userCanceled: bool = False; didError: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CinematicStarted(movieType, movieID, canCancel)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GlueXML, FrameXML)
- Arguments : movieType: CinematicType; movieID: number; canCancel: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetCurrentCinematicSummary() -> summary`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : summary: cstring

### `InCinematic() -> inCinematic`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Gamepad, StaticPopup)
- Retours : inCinematic: bool

### `MouseOverrideCinematicDisable(doOverride)`
- Statut : **verifie en jeu : present**
- Arguments : doOverride: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `OpeningCinematic()`
- Statut : **verifie en jeu : present**

### `StopCinematic()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, Gamepad)

## Evenements

### `CINEMATIC_START`
- Arguments : canBeCancelled: bool; forcedAspectRatio: CameraModeAspectRatio

### `CINEMATIC_STOP`
- Arguments : aucun documente

### `HIDE_SUBTITLE`
- Arguments : aucun documente

### `PLAY_MOVIE`
- Arguments : movieID: number

### `SHOW_SUBTITLE`
- Arguments : subtitle: cstring; sender: cstring?

### `STOP_MOVIE`
- Arguments : aucun documente

