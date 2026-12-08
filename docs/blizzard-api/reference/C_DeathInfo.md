---
title: Ref API - C_DeathInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DeathInfo` (namespace `C_DeathInfo`) : 5 fonctions, 14 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DeathInfo.GetCorpseMapPosition(uiMapID) -> position`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders, NewPlayerExperience)
- Arguments : uiMapID: number
- Retours : position: vector2?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathInfo.GetDeathReleasePosition(uiMapID) -> position`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : position: vector2?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathInfo.GetGraveyardsForMap(uiMapID) -> graveyards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : graveyards: table<GraveyardMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathInfo.GetSelfResurrectOptions() -> options`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Retours : options: table<SelfResurrectOption>
- Restrictions : MayReturnNothing

### `C_DeathInfo.UseSelfResurrectOption(optionType, id)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : optionType: SelfResurrectOptionType; id: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `AREA_SPIRIT_HEALER_IN_RANGE`
- Arguments : aucun documente

### `AREA_SPIRIT_HEALER_OUT_OF_RANGE`
- Arguments : aucun documente

### `CEMETERY_PREFERENCE_UPDATED`
- Arguments : aucun documente

### `CONFIRM_XP_LOSS`
- Arguments : aucun documente

### `CORPSE_IN_INSTANCE`
- Arguments : aucun documente

### `CORPSE_IN_RANGE`
- Arguments : aucun documente

### `CORPSE_OUT_OF_RANGE`
- Arguments : aucun documente

### `PLAYER_ALIVE`
- Arguments : aucun documente

### `PLAYER_DEAD`
- Arguments : aucun documente

### `PLAYER_SKINNED`
- Arguments : hasFreeRepop: number

### `PLAYER_UNGHOST`
- Arguments : aucun documente

### `REQUEST_CEMETERY_LIST_RESPONSE`
- Arguments : isGossipTriggered: bool

### `RESURRECT_REQUEST`
- Arguments : inviter: cstring

### `SELF_RES_SPELL_CHANGED`
- Arguments : aucun documente

## Types

### `SelfResurrectOptionType` (Enumeration)
- Valeurs : Spell=0, Item=1

### `GraveyardMapInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; textureIndex: number; graveyardID: number; isGraveyardSelectable: bool

### `SelfResurrectOption` (Structure)
- Champs : name: string; optionType: SelfResurrectOptionType; id: number; canUse: bool; isLimited: bool; priority: number

