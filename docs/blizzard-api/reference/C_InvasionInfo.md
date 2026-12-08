---
title: Ref API - C_InvasionInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `InvasionInfo` (namespace `C_InvasionInfo`) : 4 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_InvasionInfo.AreInvasionsAvailable() -> areInvasionsAvailable`
- Statut : **verifie en jeu : present**
- Role : Returns true if invasions are active in the same physical area as the player.
- Retours : areInvasionsAvailable: bool

### `C_InvasionInfo.GetInvasionForUiMapID(uiMapID) -> invasionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap, SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : invasionID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_InvasionInfo.GetInvasionInfo(invasionID) -> invasionInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Arguments : invasionID: number
- Retours : invasionInfo: InvasionMapInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_InvasionInfo.GetInvasionTimeLeft(invasionID) -> timeLeftMinutes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : invasionID: number
- Retours : timeLeftMinutes: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `InvasionMapInfo` (Structure)
- Champs : invasionID: number; name: string; position: vector2; atlasName: textureAtlas; rewardQuestID: number?

