---
title: Ref API - C_ChallengeMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ChallengeModeInfo` (namespace `C_ChallengeMode`) : 29 fonctions, 14 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ChallengeMode.CanUseKeystoneInCurrentMap(itemLocation) -> canUse`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLocation: ItemLocation
- Retours : canUse: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.ClearKeystone()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)

### `C_ChallengeMode.CloseKeystoneFrame()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)

### `C_ChallengeMode.GetActiveChallengeMapID() -> mapChallengeModeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : mapChallengeModeID: number?

### `C_ChallengeMode.GetActiveKeystoneInfo() -> activeKeystoneLevel, activeAffixIDs, wasActiveKeystoneCharged`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitPopupShared, PTRFeedback, ObjectiveTracker)
- Retours : activeKeystoneLevel: number; activeAffixIDs: table<number>; wasActiveKeystoneCharged: bool

### `C_ChallengeMode.GetAffixInfo(affixID) -> name, description, filedataid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ChallengesUI, ObjectiveTracker)
- Arguments : affixID: number
- Retours : name: cstring; description: cstring; filedataid: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetChallengeCompletionInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : info: ChallengeCompletionInfo

### `C_ChallengeMode.GetDeathCount() -> numDeaths, timeLost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : numDeaths: number; timeLost: number
- Restrictions : MayReturnNothing

### `C_ChallengeMode.GetDungeonScoreRarityColor(dungeonScore) -> scoreColor`
- Statut : **verifie en jeu : present**
- Role : Returns a color value from the passed in overall season M+ rating.
- Usage dans l'UI Blizzard : 8 appels (GroupFinder, ChallengesUI, UIPanels_Game)
- Arguments : dungeonScore: number
- Retours : scoreColor: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetGuildLeaders() -> topAttempt`
- Statut : **verifie en jeu : present**
- Retours : topAttempt: table<ChallengeModeGuildTopAttempt>
- Restrictions : MayReturnNothing

### `C_ChallengeMode.GetKeystoneLevelRarityColor(level) -> levelScore`
- Statut : **verifie en jeu : present**
- Role : Returns a color value from the passed in keystone level.
- Arguments : level: number
- Retours : levelScore: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetLeaverPenaltyWarningTimeLeft() -> timeLeftSeconds`
- Statut : **verifie en jeu : present**
- Role : Returns how much time is left before player is automatically flagged as a leaver (and removed from the group) for exiting a restricted challenge mode instance
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : timeLeftSeconds: number

### `C_ChallengeMode.GetMapScoreInfo() -> displayScores`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : displayScores: table<MythicPlusRatingLinkInfo>
- Restrictions : MayReturnNothing

### `C_ChallengeMode.GetMapTable() -> mapChallengeModeIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : mapChallengeModeIDs: table<number>

### `C_ChallengeMode.GetMapUIInfo(mapChallengeModeID) -> name, id, timeLimit, texture, backgroundTexture, mapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (ChallengesUI, WeeklyRewards, ObjectiveTracker)
- Arguments : mapChallengeModeID: number
- Retours : name: cstring; id: number; timeLimit: number; texture: number?; backgroundTexture: number; mapID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetOverallDungeonScore() -> overallDungeonScore`
- Statut : **verifie en jeu : present**
- Role : Gets the overall season mythic+ rating for the player.
- Usage dans l'UI Blizzard : 4 appels (ChallengesUI, GroupFinder, UIPanels_Game)
- Retours : overallDungeonScore: number

### `C_ChallengeMode.GetPowerLevelDamageHealthMod(powerLevel) -> damageMod, healthMod`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Arguments : powerLevel: number
- Retours : damageMod: number; healthMod: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetSlottedKeystoneInfo() -> mapChallengeModeID, affixIDs, keystoneLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : mapChallengeModeID: number; affixIDs: table<number>; keystoneLevel: number
- Restrictions : MayReturnNothing

### `C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor(specificDungeonOverallScore) -> specificDungeonOverallScoreColor`
- Statut : **verifie en jeu : present**
- Role : Returns a color value from the passed in mythic+ rating from the combined affix scores for a specific dungeon
- Usage dans l'UI Blizzard : 4 appels (ChallengesUI, GroupFinder)
- Arguments : specificDungeonOverallScore: number
- Retours : specificDungeonOverallScoreColor: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetSpecificDungeonScoreRarityColor(specificDungeonScore) -> specificDungeonScoreColor`
- Statut : **verifie en jeu : present**
- Role : Returns a color value from the passed in mythic+ rating for a specific dungeon.
- Arguments : specificDungeonScore: number
- Retours : specificDungeonScoreColor: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.GetStartTime() -> startTime`
- Statut : **verifie en jeu : present**
- Retours : startTime: number

### `C_ChallengeMode.HasSlottedKeystone() -> hasSlottedKeystone`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : hasSlottedKeystone: bool

### `C_ChallengeMode.IsChallengeModeActive() -> challengeModeActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Retours : challengeModeActive: bool

### `C_ChallengeMode.IsChallengeModeResettable() -> canReset`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Retours : canReset: bool

### `C_ChallengeMode.RemoveKeystone() -> removalSuccessful`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : removalSuccessful: bool

### `C_ChallengeMode.RequestLeaders(mapChallengeModeID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Arguments : mapChallengeModeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChallengeMode.Reset()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, StaticPopup_Game)

### `C_ChallengeMode.SlotKeystone()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChallengesUI)

### `C_ChallengeMode.StartChallengeMode() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChallengesUI)
- Retours : success: bool

## Evenements

### `CHALLENGE_MODE_COMPLETED`
- Arguments : aucun documente

### `CHALLENGE_MODE_COMPLETED_REWARDS`
- Arguments : mapID: number; medal: number; timeMS: number; money: number; rewards: table<ChallengeModeReward>

### `CHALLENGE_MODE_DEATH_COUNT_UPDATED`
- Arguments : aucun documente

### `CHALLENGE_MODE_KEYSTONE_RECEPTABLE_OPEN`
- Arguments : aucun documente

### `CHALLENGE_MODE_KEYSTONE_SLOTTED`
- Arguments : keystoneID: number

### `CHALLENGE_MODE_LEADERBOARD_RESULT`
- Arguments : mapID: number; challengeModeID: number; page: number; results: table<MythicPlusLeaderboardResult>

### `CHALLENGE_MODE_LEADERS_UPDATE`
- Arguments : aucun documente

### `CHALLENGE_MODE_LEAVER_TIMER_ENDED`
- Arguments : aucun documente

### `CHALLENGE_MODE_LEAVER_TIMER_STARTED`
- Arguments : aucun documente

### `CHALLENGE_MODE_MAPS_UPDATE`
- Arguments : aucun documente

### `CHALLENGE_MODE_MEMBER_INFO_UPDATED`
- Arguments : aucun documente

### `CHALLENGE_MODE_NEW_RECORD`
- Arguments : mapID: number; timeMS: number; medal: number

### `CHALLENGE_MODE_RESET`
- Arguments : mapID: number

### `CHALLENGE_MODE_START`
- Arguments : mapID: number

## Types

### `ChallengeCompletionInfo` (Structure)
- Champs : mapChallengeModeID: number = 0; level: number = 0; time: number = 0; onTime: bool = False; keystoneUpgradeLevels: number = 0; practiceRun: bool = False; oldOverallDungeonScore: number?; newOverallDungeonScore: number?; isMapRecord: bool = False; isAffixRecord: bool = False; isEligibleForScore: bool = False; members: table<ChallengeModeCompletionMemberInfo>

### `ChallengeModeBestTime` (Structure)
- Champs : mapChallengeModeID: number; durationMs: number; members: table<ChallengeModeBestTimeMember>

### `ChallengeModeBestTimeMember` (Structure)
- Champs : name: string; classFileName: cstring; className: cstring; specializationID: number

### `ChallengeModeCompletionMemberInfo` (Structure)
- Champs : memberGUID: WOWGUID; name: string

### `ChallengeModeGuildAttemptMember` (Structure)
- Champs : name: string; classFileName: cstring

### `ChallengeModeGuildTopAttempt` (Structure)
- Champs : name: string; classFileName: cstring; keystoneLevel: number; mapChallengeModeID: number; isYou: bool; members: table<ChallengeModeGuildAttemptMember>

### `ChallengeModeReward` (Structure)
- Champs : rewardID: number; displayInfoID: number; quantity: number; isCurrency: bool

