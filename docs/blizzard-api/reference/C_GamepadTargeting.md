---
title: Ref API - C_GamepadTargeting
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GamepadTargetingManager` (namespace `C_GamepadTargeting`) : 3 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GamepadTargeting.Disable() -> targetAlreadySelected`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadTargeting)
- Retours : targetAlreadySelected: bool

### `C_GamepadTargeting.Enable()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadTargeting)

### `C_GamepadTargeting.SetFilter(filter)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadTargeting)
- Arguments : filter: GamepadTargetingFilters
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `GamepadTargetingFilters` (Enumeration)
- Valeurs : Hostile=0, Friendly=1, All=2

