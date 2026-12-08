---
title: Ref API - C_WarbandScene
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WarbandSceneInfo` (namespace `C_WarbandScene`) : 7 fonctions, 2 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_WarbandScene.GetRandomEntryID() -> warbandSceneID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedXML, GlueCollections, GlueXML)
- Retours : warbandSceneID: number

### `C_WarbandScene.GetWarbandSceneEntry(warbandSceneID) -> warbandSceneEntry`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, SharedXML, UIPanels_Game)
- Arguments : warbandSceneID: number
- Retours : warbandSceneEntry: WarbandSceneEntry
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WarbandScene.HasWarbandScene(warbandSceneID) -> owned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, UIPanels_Game)
- Arguments : warbandSceneID: number
- Retours : owned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WarbandScene.IsFavorite(warbandSceneID) -> favorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : warbandSceneID: number
- Retours : favorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WarbandScene.SearchWarbandSceneEntries(searchParams) -> matchingEntryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GlueCollections, Collections)
- Arguments : searchParams: WarbandSceneSearchInfo
- Retours : matchingEntryIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WarbandScene.SetFavorite(warbandSceneID, favorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : warbandSceneID: number; favorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WarbandScene.WarbandScenesAvailable() -> areWarbandScenesAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : areWarbandScenesAvailable: bool

## Evenements

### `NEW_WARBAND_SCENE_ADDED`
- Arguments : warbandScenID: number

### `WARBAND_SCENE_FAVORITES_UPDATED`
- Arguments : aucun documente

## Types

### `WarbandSceneEntry` (Structure)
- Champs : warbandSceneID: number = 0; name: cstring; description: cstring; source: cstring; quality: number; textureKit: textureKit; isFavorite: bool = False; hasFanfare: bool = False; sourceType: number = 0

### `WarbandSceneSearchInfo` (Structure)
- Champs : ownedOnly: bool = False; favoritesOnly: bool = False

