---
title: Ref API - Instance
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Instance` (fonctions globales) : 18 fonctions, 0 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanChangePlayerDifficulty() -> canChange, notOnCooldown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UnitPopup, UnitPopupShared, FrameXMLUtil)
- Retours : canChange: bool; notOnCooldown: bool
- Restrictions : MayReturnNothing

### `CanMapChangeDifficulty(mapID) -> canChange`
- Statut : **verifie en jeu : present**
- Arguments : mapID: number?
- Retours : canChange: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CanShowResetInstances() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `GetBaseDifficultyID(difficultyID) -> baseDifficultyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil)
- Arguments : difficultyID: number
- Retours : baseDifficultyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetDifficultyInfo(difficultyID) -> name, instanceType, isHeroic, isChallengeMode, displayHeroic, displayMythic, toggleDifficultyID, isLFR, minPlayers, maxPlayers, isUserSelectable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (FrameXML, FrameXMLUtil, UnitPopup)
- Arguments : difficultyID: number
- Retours : name: cstring; instanceType: cstring; isHeroic: bool; isChallengeMode: bool; displayHeroic: bool; displayMythic: bool; toggleDifficultyID: number?; isLFR: bool; minPlayers: number?; maxPlayers: number?; isUserSelectable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetDungeonDifficultyID() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CompactRaidFrames, UnitPopupShared, FrameXML)
- Retours : result: number

### `GetInstanceBootTimeRemaining() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Retours : result: number

### `GetInstanceInfo() -> name, instanceType, difficultyID, difficultyName, maxPlayers, dynamicDifficulty, isDynamic, instanceID, instanceGroupSize, lfgDungeonID, hasWorldTier`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 30 appels (FrameXML, FrameXMLUtil, UnitPopup)
- Retours : name: cstring; instanceType: cstring; difficultyID: number; difficultyName: cstring; maxPlayers: number; dynamicDifficulty: number; isDynamic: bool?; instanceID: number; instanceGroupSize: number; lfgDungeonID: number?; hasWorldTier: bool

### `GetInstanceLockTimeRemaining() -> timeLeft, extending, encountersTotal, encountersCompleted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Retours : timeLeft: number; extending: bool; encountersTotal: number; encountersCompleted: number

### `GetInstanceLockTimeRemainingEncounter(encounterIndex) -> encounterName, texture, isKilled, ineligible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : encounterIndex: luaIndex
- Retours : encounterName: cstring; texture: cstring; isKilled: bool; ineligible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetLegacyRaidDifficultyID() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, UnitPopup)
- Retours : result: number?

### `GetRaidDifficultyID() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UnitPopupShared, UnitPopup, FrameXMLUtil)
- Retours : result: number?

### `IsInInstance() -> isInInstance, instanceType`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 25 appels (UnitPopupShared, FrameXMLUtil, Deprecated_ArenaUI)
- Retours : isInInstance: bool; instanceType: cstring

### `IsLegacyDifficulty(difficultyID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UnitPopup, FrameXMLUtil)
- Arguments : difficultyID: number
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ResetInstances()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `SetDungeonDifficultyID(difficultyID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, CompactRaidFrames)
- Arguments : difficultyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLegacyRaidDifficultyID(difficultyID, force)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopup)
- Arguments : difficultyID: number; force: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRaidDifficultyID(difficultyID, force)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Arguments : difficultyID: number; force: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `DifficultyInfo` (Structure)
- Champs : name: cstring; instanceType: cstring; isHeroic: bool; isChallengeMode: bool; displayHeroic: bool; displayMythic: bool; toggleDifficultyID: number?; isLFR: bool; minPlayers: number?; maxPlayers: number?; isUserSelectable: bool

### `DungeonEncounterInfo` (Structure)
- Champs : encounterName: cstring; texture: cstring; isKilled: bool; ineligible: bool

### `InstanceInfo` (Structure)
- Champs : name: cstring; instanceType: cstring; difficultyID: number; difficultyName: cstring; maxPlayers: number; dynamicDifficulty: number; isDynamic: bool?; instanceID: number; instanceGroupSize: number; lfgDungeonID: number?; hasWorldTier: bool = False

