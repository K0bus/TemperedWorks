---
title: Ref API - C_ClientScene
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ClientScene` (namespace `C_ClientScene`) : 1 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ClientScene.IsSceneTypeActive(desiredSceneType) -> isPlaying`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ClientSceneVisManager)
- Arguments : desiredSceneType: ClientSceneType?
- Retours : isPlaying: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CLIENT_SCENE_CLOSED`
- Arguments : aucun documente

### `CLIENT_SCENE_OPENED`
- Arguments : sceneType: ClientSceneType

## Types

### `ClientSceneType` (Enumeration)
- Valeurs : DefaultSceneType=0, MinigameSceneType=1

