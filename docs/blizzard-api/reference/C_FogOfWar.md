---
title: Ref API - C_FogOfWar
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FogOfWar` (namespace `C_FogOfWar`) : 2 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_FogOfWar.GetFogOfWarForMap(uiMapID) -> fogOfWarID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : uiMapID: number
- Retours : fogOfWarID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_FogOfWar.GetFogOfWarInfo(fogOfWarID) -> fogOfWarInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : fogOfWarID: number
- Retours : fogOfWarInfo: FogOfWarInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `FOG_OF_WAR_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `FogOfWarInfo` (Structure)
- Champs : fogOfWarID: number; backgroundAtlas: textureAtlas; maskAtlas: textureAtlas; maskScalar: number

