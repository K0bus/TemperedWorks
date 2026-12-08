---
title: Ref API - C_HousingCleanupMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingCleanupModeUI` (namespace `C_HousingCleanupMode`) : 3 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingCleanupMode.GetHoveredDecorInfo() -> info`
- Statut : **verifie en jeu : present**
- Retours : info: HousingDecorInstanceInfo?

### `C_HousingCleanupMode.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Retours : isHoveringDecor: bool

### `C_HousingCleanupMode.RemoveSelectedDecor()`
- Statut : **verifie en jeu : present**

## Evenements

### `HOUSING_CLEANUP_MODE_HOVERED_TARGET_CHANGED`
- Arguments : hasHoveredTarget: bool; targetType: HousingCleanupModeTargetType

### `HOUSING_CLEANUP_MODE_TARGET_SELECTED`
- Arguments : aucun documente

## Types

### `HousingCleanupModeTargetType` (Enumeration)
- Valeurs : None=0, Decor=1, HouseExterior=2

