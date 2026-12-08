---
title: Ref API - C_AdventureMap
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AdventureMap` (namespace `C_AdventureMap`) : 5 fonctions, 5 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AdventureMap.GetAdventureMapTextureKit() -> adventureMapTextureKit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AdventureMap, GarrisonUI)
- Retours : adventureMapTextureKit: textureKit

### `C_AdventureMap.GetNumMapInsets() -> numMapInsets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AdventureMap)
- Retours : numMapInsets: number

### `C_AdventureMap.GetNumQuestOffers() -> numQuestOffers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AdventureMap)
- Retours : numQuestOffers: number

### `C_AdventureMap.GetNumZoneChoices() -> numZoneChoices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AdventureMap)
- Retours : numZoneChoices: number

### `C_AdventureMap.GetQuestPortraitInfo(questID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AdventureMap)
- Arguments : questID: number
- Retours : info: AdventureMapQuestPortraitInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `ADVENTURE_MAP_CLOSE`
- Arguments : aucun documente

### `ADVENTURE_MAP_OPEN`
- Arguments : followerTypeID: number

### `ADVENTURE_MAP_QUEST_UPDATE`
- Arguments : questID: number

### `ADVENTURE_MAP_UPDATE_INSETS`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `ADVENTURE_MAP_UPDATE_POIS`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `AdventureMapQuestPortraitInfo` (Structure)
- Champs : portraitDisplayID: number; mountPortraitDisplayID: number; name: string; text: string; modelSceneID: number?

