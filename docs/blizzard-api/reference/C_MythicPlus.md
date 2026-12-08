---
title: Ref API - C_MythicPlus
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MythicPlusInfo` (namespace `C_MythicPlus`) : 21 fonctions, 2 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MythicPlus.GetCurrentAffixes() -> affixIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChallengesUI)
- Retours : affixIDs: table<MythicPlusKeystoneAffix>
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetCurrentSeason() -> seasonID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChallengesUI)
- Retours : seasonID: number

### `C_MythicPlus.GetCurrentSeasonValues() -> displaySeasonID, milestoneSeasonID, rewardSeasonID`
- Statut : **verifie en jeu : present**
- Retours : displaySeasonID: number; milestoneSeasonID: number; rewardSeasonID: number

### `C_MythicPlus.GetCurrentUIDisplaySeason() -> seasonID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : seasonID: number?

### `C_MythicPlus.GetEndOfRunGearSequenceLevel(keystoneLevel) -> sequenceLevel`
- Statut : **verifie en jeu : present**
- Arguments : keystoneLevel: number
- Retours : sequenceLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetLastWeeklyBestInformation() -> challengeMapId, level`
- Statut : **verifie en jeu : present**
- Retours : challengeMapId: number; level: number
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetOwnedKeystoneChallengeMapID() -> challengeMapID`
- Statut : **verifie en jeu : present**
- Retours : challengeMapID: number
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetOwnedKeystoneLevel() -> keyStoneLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChallengesUI)
- Retours : keyStoneLevel: number
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetOwnedKeystoneMapID() -> mapID`
- Statut : **verifie en jeu : present**
- Retours : mapID: number
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetRewardLevelForDifficultyLevel(difficultyLevel) -> weeklyRewardLevel, endOfRunRewardLevel`
- Statut : **verifie en jeu : present**
- Arguments : difficultyLevel: number
- Retours : weeklyRewardLevel: number; endOfRunRewardLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetRewardLevelFromKeystoneLevel(keystoneLevel) -> rewardLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Arguments : keystoneLevel: number
- Retours : rewardLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetRunHistory(includePreviousWeeks, includeIncompleteRuns, currentSeasonOnly) -> runs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (WeeklyRewardsUtil, WeeklyRewards, ChallengesUI)
- Arguments : includePreviousWeeks: bool = False; includeIncompleteRuns: bool = False; currentSeasonOnly: bool = False
- Retours : runs: table<MythicPlusRunInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetSeasonBestAffixScoreInfoForMap(mapChallengeModeID) -> affixScores, bestOverAllScore`
- Statut : **verifie en jeu : present**
- Role : Gets the active players best runs by the seasonal tracked affixes as well as their overall score for the current season.
- Usage dans l'UI Blizzard : 2 appels (ChallengesUI)
- Arguments : mapChallengeModeID: number
- Retours : affixScores: table<MythicPlusAffixScoreInfo>; bestOverAllScore: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetSeasonBestForMap(mapChallengeModeID) -> intimeInfo, overtimeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChallengesUI)
- Arguments : mapChallengeModeID: number
- Retours : intimeInfo: MapSeasonBestInfo?; overtimeInfo: MapSeasonBestInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetSeasonBestMythicRatingFromThisExpansion() -> bestSeasonScore, bestSeason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : bestSeasonScore: number; bestSeason: number
- Restrictions : MayReturnNothing

### `C_MythicPlus.GetWeeklyBestForMap(mapChallengeModeID) -> durationSec, level, completionDate, affixIDs, members, dungeonScore`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Arguments : mapChallengeModeID: number
- Retours : durationSec: number; level: number; completionDate: CalendarTime; affixIDs: table<number>; members: table<MythicPlusMember>; dungeonScore: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_MythicPlus.GetWeeklyChestRewardLevel() -> currentWeekBestLevel, weeklyRewardLevel, nextDifficultyWeeklyRewardLevel, nextBestLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : currentWeekBestLevel: number; weeklyRewardLevel: number; nextDifficultyWeeklyRewardLevel: number; nextBestLevel: number

### `C_MythicPlus.IsMythicPlusActive() -> isMythicPlusActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities, GroupFinder)
- Retours : isMythicPlusActive: bool

### `C_MythicPlus.RequestCurrentAffixes()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)

### `C_MythicPlus.RequestMapInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (WeeklyRewards, ChallengesUI)

### `C_MythicPlus.RequestRewards()`
- Statut : **verifie en jeu : present**

## Evenements

### `MYTHIC_PLUS_CURRENT_AFFIX_UPDATE`
- Arguments : aucun documente

### `MYTHIC_PLUS_NEW_WEEKLY_RECORD`
- Arguments : mapChallengeModeID: number; completionMilliseconds: number; level: number

## Types

### `MapSeasonBestInfo` (Structure)
- Champs : durationSec: number; level: number; completionDate: CalendarTime; affixIDs: table<number>; members: table<MythicPlusMember>; dungeonScore: number

### `MythicPlusDate` (Structure)
- Champs : year: number; month: number; day: number; hour: number; minute: number; weekday: luaIndex

### `MythicPlusKeystoneAffix` (Structure)
- Champs : id: number; seasonID: number

### `MythicPlusMember` (Structure)
- Champs : name: string?; specID: number; classID: number

### `MythicPlusRunInfo` (Structure)
- Champs : mapChallengeModeID: number; level: number; thisWeek: bool; completed: bool; runScore: number; durationSec: number; completionDate: CalendarTime; season: number

### `SeasonTimeInfo` (Structure)
- Champs : bestTime: number; lastTime: number; medal: number

