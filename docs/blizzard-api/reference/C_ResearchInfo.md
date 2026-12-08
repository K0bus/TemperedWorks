---
title: Ref API - C_ResearchInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ResearchInfo` (namespace `C_ResearchInfo`) : 1 fonctions, 8 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ResearchInfo.GetDigSitesForMap(uiMapID) -> digSites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : digSites: table<DigSiteMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ARCHAEOLOGY_CLOSED`
- Arguments : aucun documente

### `ARCHAEOLOGY_FIND_COMPLETE`
- Arguments : numFindsCompleted: number; totalFinds: number; researchBranchID: number

### `ARCHAEOLOGY_SURVEY_CAST`
- Arguments : numFindsCompleted: number; totalFinds: number; researchBranchID: number; successfulFind: number

### `ARCHAEOLOGY_TOGGLE`
- Arguments : aucun documente

### `ARTIFACT_DIGSITE_COMPLETE`
- Arguments : researchBranchID: number

### `RESEARCH_ARTIFACT_COMPLETE`
- Arguments : name: cstring

### `RESEARCH_ARTIFACT_DIG_SITE_UPDATED`
- Arguments : aucun documente

### `RESEARCH_ARTIFACT_UPDATE`
- Arguments : aucun documente

## Types

### `DigSiteMapInfo` (Structure)
- Champs : researchSiteID: number; position: vector2; name: cstring; poiBlobID: number; textureIndex: number

