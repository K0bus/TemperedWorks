---
title: Ref API - C_QuestHub
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestHubUI` (namespace `C_QuestHub`) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestHub.IsAreaPOICurrentlyRelatedToHub(areaPoiID, hubAreaPoiID) -> isRelated`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : areaPoiID: number; hubAreaPoiID: number
- Retours : isRelated: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestHub.IsQuestCurrentlyRelatedToHub(questID, hubAreaPoiID) -> isRelated`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number; hubAreaPoiID: number
- Retours : isRelated: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

