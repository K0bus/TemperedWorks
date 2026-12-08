---
title: Ref API - C_ZoneAbility
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ZoneAbility` (namespace `C_ZoneAbility`) : 2 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ZoneAbility.GetActiveAbilities() -> zoneAbilities`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ZoneAbility)
- Retours : zoneAbilities: table<ZoneAbilityInfo>

### `C_ZoneAbility.GetZoneAbilityIcon(zoneAbilitySpellID) -> zoneAbilityIconID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ZoneAbility)
- Arguments : zoneAbilitySpellID: number
- Retours : zoneAbilityIconID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `ZoneAbilityInfo` (Structure)
- Champs : zoneAbilityID: number; uiPriority: number; spellID: number; textureKit: textureKit; tutorialText: cstring?

