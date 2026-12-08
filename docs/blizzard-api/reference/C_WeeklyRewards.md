---
title: Ref API - C_WeeklyRewards
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WeeklyRewards` (namespace `C_WeeklyRewards`) : 21 fonctions, 2 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_WeeklyRewards.AreRewardsForCurrentRewardPeriod() -> isCurrentPeriod`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Retours : isCurrentPeriod: bool

### `C_WeeklyRewards.CanClaimRewards() -> canClaimRewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (WeeklyRewards)
- Retours : canClaimRewards: bool

### `C_WeeklyRewards.ClaimReward(id)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : id: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.CloseInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)

### `C_WeeklyRewards.GetActivities(type) -> activities`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (WeeklyRewardsUtil, WeeklyRewards)
- Arguments : type: WeeklyRewardChestThresholdType?
- Retours : activities: table<WeeklyRewardActivityInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetActivityEncounterInfo(type, index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (WeeklyRewards)
- Arguments : type: WeeklyRewardChestThresholdType; index: luaIndex
- Retours : info: table<WeeklyRewardActivityEncounterInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetConquestWeeklyProgress() -> weeklyProgress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : weeklyProgress: ConquestWeeklyProgress

### `C_WeeklyRewards.GetDifficultyIDForActivityTier(activityTierID) -> difficultyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : activityTierID: number
- Retours : difficultyID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetExampleRewardItemHyperlinks(id) -> hyperlink, upgradeHyperlink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : id: number
- Retours : hyperlink: string; upgradeHyperlink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetItemHyperlink(itemDBID) -> hyperlink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (WeeklyRewards)
- Arguments : itemDBID: WeeklyRewardItemDBID
- Retours : hyperlink: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetNextActivitiesIncrease(activityTierID, level) -> hasSeasonData, nextActivityTierID, nextLevel, itemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WeeklyRewards)
- Arguments : activityTierID: number; level: number
- Retours : hasSeasonData: bool; nextActivityTierID: number?; nextLevel: number?; itemLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetNextMythicPlusIncrease(mythicPlusLevel) -> hasSeasonData, nextMythicPlusLevel, itemLevel`
- Statut : **verifie en jeu : present**
- Arguments : mythicPlusLevel: number
- Retours : hasSeasonData: bool; nextMythicPlusLevel: number?; itemLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.GetNumCompletedDungeonRuns() -> numHeroic, numMythic, numMythicPlus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WeeklyRewardsUtil, WeeklyRewards)
- Retours : numHeroic: number; numMythic: number; numMythicPlus: number

### `C_WeeklyRewards.GetSortedProgressForActivity(type, combineSharedDifficulty) -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : type: WeeklyRewardChestThresholdType; combineSharedDifficulty: bool
- Retours : progress: table<WeeklyRewardActivityTierProgress>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_WeeklyRewards.HasAvailableRewards() -> hasAvailableRewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (WeeklyRewards, ChallengesUI)
- Retours : hasAvailableRewards: bool

### `C_WeeklyRewards.HasGeneratedRewards() -> hasGeneratedRewards`
- Statut : **verifie en jeu : present**
- Retours : hasGeneratedRewards: bool

### `C_WeeklyRewards.HasInteraction() -> isInteracting`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WeeklyRewards)
- Retours : isInteracting: bool

### `C_WeeklyRewards.IsWeeklyChestRetired() -> isRetired`
- Statut : **verifie en jeu : present**
- Retours : isRetired: bool

### `C_WeeklyRewards.OnUIInteract()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)

### `C_WeeklyRewards.ShouldShowFinalRetirementMessage() -> showRetirementMessage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WeeklyRewards)
- Retours : showRetirementMessage: bool

### `C_WeeklyRewards.ShouldShowRetirementMessage() -> showRetirementMessage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Retours : showRetirementMessage: bool

## Evenements

### `WEEKLY_REWARDS_ITEM_CHANGED`
- Arguments : aucun documente

### `WEEKLY_REWARDS_UPDATE`
- Arguments : aucun documente

## Types

### `ConquestProgressBarDisplayType` (Enumeration)
- Valeurs : FirstChest=0, AdditionalChest=1, Seasonal=2

### `ConquestWeeklyProgress` (Structure)
- Champs : progress: number; maxProgress: number; displayType: ConquestProgressBarDisplayType; unlocksCompleted: number; maxUnlocks: number; sampleItemHyperlink: string

### `WeeklyRewardActivityEncounterInfo` (Structure)
- Champs : encounterID: number; bestDifficulty: number; uiOrder: number; instanceID: number

### `WeeklyRewardActivityInfo` (Structure)
- Champs : type: WeeklyRewardChestThresholdType; index: luaIndex; threshold: number; progress: number; id: number; activityTierID: number; level: number; claimID: number?; raidString: cstring?; rewards: table<WeeklyRewardActivityRewardInfo>

### `WeeklyRewardActivityRewardInfo` (Structure)
- Champs : type: CachedRewardType; id: number; quantity: number; itemDBID: WeeklyRewardItemDBID?

### `WeeklyRewardActivityTierProgress` (Structure)
- Champs : activityTierID: number; difficulty: number; numPoints: number

