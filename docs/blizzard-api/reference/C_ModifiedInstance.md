---
title: Ref API - C_ModifiedInstance
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UIModifiedInstance` (namespace `C_ModifiedInstance`) : 1 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ModifiedInstance.GetModifiedInstanceInfoFromMapID(mapID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal, GroupFinder)
- Arguments : mapID: number
- Retours : info: ModifiedInstanceInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Types

### `ModifiedInstanceInfo` (Structure)
- Champs : lfrItemLevel: number?; normalItemLevel: number?; heroicItemLevel: number?; mythicItemLevel: number?; uiTextureKit: textureKit; description: string

