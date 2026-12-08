---
title: Ref API - C_HeirloomInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HeirloomInfo` (namespace `C_HeirloomInfo`) : 8 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HeirloomInfo.AreAllCollectionFiltersChecked() -> areAllCollectionFiltersChecked`
- Statut : **verifie en jeu : present**
- Retours : areAllCollectionFiltersChecked: bool

### `C_HeirloomInfo.AreAllSourceFiltersChecked() -> areAllSourceFiltersChecked`
- Statut : **verifie en jeu : present**
- Retours : areAllSourceFiltersChecked: bool

### `C_HeirloomInfo.HeirloomsAvailable() -> areHeirloomsAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : areHeirloomsAvailable: bool

### `C_HeirloomInfo.IsHeirloomSourceValid(source) -> isHeirloomSourceValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : source: luaIndex
- Retours : isHeirloomSourceValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HeirloomInfo.IsUsingDefaultFilters() -> isUsingDefaultFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : isUsingDefaultFilters: bool

### `C_HeirloomInfo.SetAllCollectionFilters(checked)`
- Statut : **verifie en jeu : present**
- Arguments : checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HeirloomInfo.SetAllSourceFilters(checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HeirloomInfo.SetDefaultFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)

## Evenements

### `HEIRLOOM_UPGRADE_TARGETING_CHANGED`
- Arguments : pendingHeirloomUpgradeSpellcast: bool

### `HEIRLOOMS_UPDATED`
- Arguments : itemID: number?; updateReason: cstring?; hideUntilLearned: bool?
- Restrictions : UniqueEvent

