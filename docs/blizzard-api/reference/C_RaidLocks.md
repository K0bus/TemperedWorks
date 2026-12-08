---
title: Ref API - C_RaidLocks
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RaidLocks` (namespace `C_RaidLocks`) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_RaidLocks.GetRedirectedDifficultyID(mapID, difficultyID) -> redirectedDifficultyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder_VanillaStyle)
- Arguments : mapID: number; difficultyID: number
- Retours : redirectedDifficultyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RaidLocks.IsEncounterComplete(mapID, encounterID, difficultyID) -> encounterIsComplete`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : mapID: number; encounterID: number; difficultyID: number?
- Retours : encounterIsComplete: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RaidLocks.IsRaidLockExtendFeatureEnabled() -> raidLockExtendFeatureEnabled`
- Statut : **verifie en jeu : present**
- Retours : raidLockExtendFeatureEnabled: bool

### `C_RaidLocks.IsRaidLockExtendFeatureSupported() -> raidLockExtendFeatureSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RaidFrame)
- Retours : raidLockExtendFeatureSupported: bool

