---
title: Ref API - C_BlizzCon2026
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `BlizzCon2026Scripts` (namespace `C_BlizzCon2026`) : 4 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_BlizzCon2026.GetExperience() -> experience`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Kiosk)
- Retours : experience: Bc26Experience

### `C_BlizzCon2026.IsActive() -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Kiosk)
- Retours : isActive: bool

### `C_BlizzCon2026.IsColdSwapFeatureEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Kiosk)
- Retours : isEnabled: bool

### `C_BlizzCon2026.SetExperience(experience)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Kiosk)
- Arguments : experience: Bc26Experience
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BC_26_COLD_SWAP_FEATURE_ENABLED_CHANGED`
- Arguments : newEnabled: bool; oldEnabled: bool
- Restrictions : UniqueEvent

### `BC_26_EXPERIENCE_CHANGED`
- Arguments : newExperience: Bc26Experience; oldExperience: Bc26Experience
- Restrictions : UniqueEvent

## Types

### `Bc26Experience` (Enumeration)
- Valeurs : Skyborne=0, Dungeon=1

