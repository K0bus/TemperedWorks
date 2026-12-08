---
title: Ref API - C_IslandsQueue
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `IslandsQueue` (namespace `C_IslandsQueue`) : 6 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_IslandsQueue.CloseIslandsQueueScreen()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (IslandsQueueUI)

### `C_IslandsQueue.GetIslandDifficultyInfo() -> islandDifficultyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (IslandsQueueUI)
- Retours : islandDifficultyInfo: table<IslandsQueueDifficultyInfo>

### `C_IslandsQueue.GetIslandsMaxGroupSize() -> maxGroupSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (IslandsQueueUI)
- Retours : maxGroupSize: number

### `C_IslandsQueue.GetIslandsWeeklyQuestID() -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (IslandsQueueUI)
- Retours : questID: number?

### `C_IslandsQueue.QueueForIsland(difficultyID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (IslandsQueueUI)
- Arguments : difficultyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_IslandsQueue.RequestPreloadRewardData(questId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (IslandsQueueUI)
- Arguments : questId: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ISLANDS_QUEUE_CLOSE`
- Arguments : aucun documente

### `ISLANDS_QUEUE_OPEN`
- Arguments : aucun documente

## Types

### `IslandsQueueDifficultyInfo` (Structure)
- Champs : difficultyId: number; previewRewardQuestId: number

