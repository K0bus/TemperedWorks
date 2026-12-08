---
title: Ref API - C_AlliedRaces
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AlliedRaces` (namespace `C_AlliedRaces`) : 2 fonctions, 2 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AlliedRaces.GetAllRacialAbilitiesFromID(raceID) -> allDisplayInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AlliedRacesUI)
- Arguments : raceID: number
- Retours : allDisplayInfo: table<AlliedRaceRacialAbility>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AlliedRaces.GetRaceInfoByID(raceID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AlliedRacesUI)
- Arguments : raceID: number
- Retours : info: AlliedRaceInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `ALLIED_RACE_CLOSE`
- Arguments : aucun documente

### `ALLIED_RACE_OPEN`
- Arguments : raceID: number

## Types

### `AlliedRaceInfo` (Structure)
- Champs : raceID: number; maleModelID: number; femaleModelID: number; achievementIds: table<number>; maleName: cstring; femaleName: cstring; description: cstring; raceFileString: cstring; crestAtlas: textureAtlas; modelBackgroundAtlas: textureAtlas; bannerColor: colorRGB

### `AlliedRaceRacialAbility` (Structure)
- Champs : description: cstring; name: cstring; icon: fileID

