---
title: Ref API - C_ToyBoxInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ToyBoxInfo` (namespace `C_ToyBoxInfo`) : 6 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ToyBoxInfo.ClearFanfare(itemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : itemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ToyBoxInfo.HasAnyToy() -> hasToy`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Collections)
- Retours : hasToy: bool

### `C_ToyBoxInfo.IsToySourceValid(source) -> isToySourceValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : source: luaIndex
- Retours : isToySourceValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ToyBoxInfo.IsUsingDefaultFilters() -> isUsingDefaultFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : isUsingDefaultFilters: bool

### `C_ToyBoxInfo.NeedsFanfare(itemID) -> needsFanfare`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : needsFanfare: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ToyBoxInfo.SetDefaultFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

## Evenements

### `NEW_TOY_ADDED`
- Arguments : itemID: number

### `TOYS_UPDATED`
- Arguments : itemID: number?; isNew: bool?; hasFanfare: bool?
- Restrictions : UniqueEvent

