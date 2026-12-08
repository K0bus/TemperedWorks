---
title: Ref API - C_EncounterInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncounterInfo` (namespace `C_EncounterInfo`) : 0 fonctions, 10 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Evenements

### `BOSS_KILL`
- Arguments : encounterID: number; encounterName: cstring

### `DISABLE_LOW_LEVEL_RAID`
- Arguments : aucun documente

### `ENABLE_LOW_LEVEL_RAID`
- Arguments : aucun documente

### `ENCOUNTER_END`
- Arguments : encounterID: number; encounterName: cstring; difficultyID: number; groupSize: number; success: number; encounterUnitStatus: table<EncounterUnitStatus>

### `ENCOUNTER_START`
- Arguments : encounterID: number; encounterName: cstring; difficultyID: number; groupSize: number

### `INSTANCE_LOCK_START`
- Arguments : aucun documente

### `INSTANCE_LOCK_STOP`
- Arguments : aucun documente

### `INSTANCE_LOCK_WARNING`
- Arguments : aucun documente

### `RAID_TARGET_UPDATE`
- Arguments : aucun documente

### `UPDATE_INSTANCE_INFO`
- Arguments : aucun documente

## Types

### `EncounterUnitStatus` (Structure)
- Champs : creatureID: number; creatureName: string; remainingHealthPercent: number

