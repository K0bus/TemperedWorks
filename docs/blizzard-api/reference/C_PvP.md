---
title: Ref API - C_PvP
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PvpInfo` (namespace `C_PvP`) : 114 fonctions, 43 evenements, 28 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PvP.ArePvpTalentsUnlocked() -> arePvpTalentsUnlocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : arePvpTalentsUnlocked: bool

### `C_PvP.AreTrainingGroundsEnabled() -> areTrainingGroundsEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : areTrainingGroundsEnabled: bool

### `C_PvP.CanDisplayDeaths() -> canDisplay`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : canDisplay: bool

### `C_PvP.CanDisplayHonorableKills() -> canDisplay`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : canDisplay: bool

### `C_PvP.CanPlayerUseRatedPVPUI() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Retours : canUse: bool; failureReason: string

### `C_PvP.CanPlayerUseTrainingGroundsUI() -> canUseTrainingGroundsUI, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Retours : canUseTrainingGroundsUI: bool; failureReason: string

### `C_PvP.CanSurrenderArena() -> CanSurrenderArena`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Retours : CanSurrenderArena: bool

### `C_PvP.CanToggleWarMode(toggle) -> canTogglePvP`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells)
- Arguments : toggle: bool
- Retours : canTogglePvP: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.CanToggleWarModeInArea() -> canTogglePvPInArea`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : canTogglePvPInArea: bool

### `C_PvP.DoesMatchOutcomeAffectRating() -> doesAffect`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : doesAffect: bool

### `C_PvP.GetActiveBrawlInfo() -> brawlInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (QueueStatusFrame, PVPMatch, Game)
- Retours : brawlInfo: PvpBrawlInfo?

### `C_PvP.GetActiveMatchBracket() -> bracket`
- Statut : **verifie en jeu : present**
- Retours : bracket: number

### `C_PvP.GetActiveMatchDuration() -> seconds`
- Statut : **verifie en jeu : present**
- Retours : seconds: time_t

### `C_PvP.GetActiveMatchState() -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PVPMatch, UnitFrame)
- Retours : state: PvPMatchState

### `C_PvP.GetActiveMatchWinner() -> winner`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPMatch)
- Retours : winner: number

### `C_PvP.GetArenaCrowdControlDuration(playerToken) -> duration`
- Statut : **verifie en jeu : present**
- Arguments : playerToken: UnitToken
- Retours : duration: LuaDurationObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetArenaCrowdControlInfo(playerToken) -> spellID, startTime, duration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Deprecated_ArenaUI, Commentator, UnitFrame)
- Arguments : playerToken: UnitToken
- Retours : spellID: number; startTime: number; duration: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenLossOfControlInfoRestricted

### `C_PvP.GetArenaOpponentSpec(index) -> specializationID, gender`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : index: luaIndex
- Retours : specializationID: number; gender: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `C_PvP.GetArenaRewards(teamSize) -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI, UIPanels_Game)
- Arguments : teamSize: number
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetArenaSkirmishRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetAssignedSpecForBattlefieldQueue(queueID) -> specializationID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Arguments : queueID: number
- Retours : specializationID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetAvailableBrawlInfo() -> brawlInfo`
- Statut : **verifie en jeu : present**
- Role : If nil is returned, PVP_BRAWL_INFO_UPDATED event will be sent when the data is ready.
- Usage dans l'UI Blizzard : 6 appels (PVPUI, QueueStatusFrame, UIPanels_Game)
- Retours : brawlInfo: PvpBrawlInfo?

### `C_PvP.GetBattlefieldFlagPosition(flagIndex, uiMapId) -> uiPosx, uiPosy, flagTexture`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : flagIndex: luaIndex; uiMapId: number
- Retours : uiPosx: number?; uiPosy: number?; flagTexture: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetBattlefieldVehicleInfo(vehicleIndex, uiMapID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Arguments : vehicleIndex: luaIndex; uiMapID: number
- Retours : info: BattlefieldVehicleInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetBattlefieldVehicles(uiMapID) -> vehicles`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : vehicles: table<BattlefieldVehicleInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetBattlegroundInfo(battlegroundIndex) -> battlegroundInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Arguments : battlegroundIndex: luaIndex
- Retours : battlegroundInfo: BattlegroundInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetBrawlRewards(brawlType) -> honor, experience, itemRewards, currencyRewards, roleShortageBonus, hasWon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Arguments : brawlType: BrawlType
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?; hasWon: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetBrawlSoloRBGMinItemLevel() -> minItemLevel`
- Statut : **verifie en jeu : present**
- Retours : minItemLevel: number

### `C_PvP.GetCustomVictoryStatID() -> statID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PVPMatch)
- Retours : statID: number

### `C_PvP.GetGlobalPvpScalingInfoForSpecID(specializationID) -> pvpScalingData`
- Statut : **verifie en jeu : present**
- Arguments : specializationID: number
- Retours : pvpScalingData: table<PvpScalingData>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetHonorRewardInfo(honorLevel) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (FrameXML, PVPUI, UnitFrame)
- Arguments : honorLevel: number
- Retours : info: HonorRewardInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetLevelUpBattlegrounds(level) -> battlefields`
- Statut : **verifie en jeu : present**
- Arguments : level: number
- Retours : battlefields: table<LevelUpBattlegroundInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetMatchPVPStatColumn(pvpStatID) -> info`
- Statut : **verifie en jeu : present**
- Arguments : pvpStatID: number
- Retours : info: MatchPVPStatColumn?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetMatchPVPStatColumns() -> columns`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : columns: table<MatchPVPStatColumn>

### `C_PvP.GetNextHonorLevelForReward(honorLevel) -> nextHonorLevelWithReward`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, PVPUI)
- Arguments : honorLevel: number
- Retours : nextHonorLevelWithReward: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetOutdoorPvPWaitTime(uiMapID) -> pvpWaitTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : uiMapID: number
- Retours : pvpWaitTime: time_t
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetPVPActiveMatchPersonalRatedInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : info: PVPPersonalRatedInfo?

### `C_PvP.GetPVPActiveRatedMatchDeserterPenalty() -> deserterPenalty`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : deserterPenalty: RatedMatchDeserterPenalty?

### `C_PvP.GetPVPSeasonRewardAchievementID() -> achievementID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : achievementID: number
- Restrictions : MayReturnNothing

### `C_PvP.GetPersonalRatedBGBlitzSpecStats() -> specStats`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : specStats: RatedBGBlitzSpecStats?

### `C_PvP.GetPersonalRatedSoloShuffleSpecStats() -> specStats`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : specStats: RatedSoloShuffleSpecStats?

### `C_PvP.GetPostMatchCurrencyRewards() -> rewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : rewards: table<PVPPostMatchCurrencyReward>

### `C_PvP.GetPostMatchItemRewards() -> rewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : rewards: table<PVPPostMatchItemReward>

### `C_PvP.GetPvpTalentsUnlockedLevel() -> unlockLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Retours : unlockLevel: number

### `C_PvP.GetPvpTierID(tierEnum, bracketEnum) -> id`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : tierEnum: number; bracketEnum: luaIndex
- Retours : id: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetPvpTierInfo(tierID) -> pvpTierInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (PVPUI, WeeklyRewards, PVPMatch)
- Arguments : tierID: number
- Retours : pvpTierInfo: PvpTierInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetRandomBGInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Retours : info: RandomBGInfo

### `C_PvP.GetRandomBGRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI, UIPanels_Game)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRandomEpicBGInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : info: RandomBGInfo

### `C_PvP.GetRandomEpicBGRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRandomTrainingGroundArenaRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRandomTrainingGroundBGRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRatedBGRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI, UIPanels_Game)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRatedSoloRBGMinItemLevel() -> minItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : minItemLevel: number

### `C_PvP.GetRatedSoloRBGRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRatedSoloShuffleMinItemLevel() -> minItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : minItemLevel: number

### `C_PvP.GetRatedSoloShuffleRewards() -> honor, experience, itemRewards, currencyRewards, roleShortageBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `C_PvP.GetRewardItemLevelsByTierEnum(pvpTierEnum) -> activityItemLevel, weeklyItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Arguments : pvpTierEnum: number
- Retours : activityItemLevel: number; weeklyItemLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetScoreInfo(offsetIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Deprecated, PVPMatch)
- Arguments : offsetIndex: luaIndex
- Retours : info: PVPScoreInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInActivePvPMatch

### `C_PvP.GetScoreInfoByPlayerGuid(guid) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PVPMatch)
- Arguments : guid: WOWGUID
- Retours : info: PVPScoreInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInActivePvPMatch

### `C_PvP.GetSeasonBestInfo() -> tierID, nextTierID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : tierID: number; nextTierID: number?

### `C_PvP.GetSkirmishInfo(pvpBracket) -> battlemasterListInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Arguments : pvpBracket: number
- Retours : battlemasterListInfo: BattlemasterListInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PvP.GetSpecialEventBrawlInfo() -> brawlInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PVPUI)
- Retours : brawlInfo: PvpBrawlInfo?

### `C_PvP.GetTeamInfo(factionIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (PVPMatch)
- Arguments : factionIndex: number
- Retours : info: PVPTeamInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.GetTrainingGrounds() -> trainingGrounds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : trainingGrounds: table<BattlegroundInfo>

### `C_PvP.GetUIDisplaySeason() -> uiDisplaySeason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Retours : uiDisplaySeason: number

### `C_PvP.GetWarModeRewardBonus() -> rewardBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FrameXMLUtil, PlayerSpells, UIPanels_Game)
- Retours : rewardBonus: number

### `C_PvP.GetWarModeRewardBonusDefault() -> defaultBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : defaultBonus: number

### `C_PvP.GetWeeklyChestInfo() -> rewardAchieved, lastWeekRewardAchieved, lastWeekRewardClaimed, pvpTierMaxFromWins`
- Statut : **verifie en jeu : present**
- Retours : rewardAchieved: bool; lastWeekRewardAchieved: bool; lastWeekRewardClaimed: bool; pvpTierMaxFromWins: number

### `C_PvP.GetZonePVPInfo() -> pvpType, isSubZonePvP, factionName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Minimap, FrameXML)
- Retours : pvpType: cstring; isSubZonePvP: bool; factionName: cstring?
- Restrictions : MayReturnNothing

### `C_PvP.HasArenaSkirmishWinToday() -> hasArenaSkirmishWinToday`
- Statut : **verifie en jeu : present**
- Retours : hasArenaSkirmishWinToday: bool

### `C_PvP.HasMatchStarted() -> hasStarted`
- Statut : **verifie en jeu : present**
- Role : Returns true if a match is either active or complete.
- Retours : hasStarted: bool

### `C_PvP.HasRandomTrainingGroundArenaWinToday() -> hasRandomTrainingGroundArenaWinToday`
- Statut : **verifie en jeu : present**
- Retours : hasRandomTrainingGroundArenaWinToday: bool

### `C_PvP.HasRandomTrainingGroundBGWinToday() -> hasRandomTrainingGroundBGWinToday`
- Statut : **verifie en jeu : present**
- Retours : hasRandomTrainingGroundBGWinToday: bool

### `C_PvP.IsActiveBattlefield() -> isActiveBattlefield`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PVPMatch, UIPanels_Game, StatusTrackingBar)
- Retours : isActiveBattlefield: bool

### `C_PvP.IsActiveMatchRegistered() -> registered`
- Statut : **verifie en jeu : present**
- Retours : registered: bool

### `C_PvP.IsArena() -> isArena`
- Statut : **verifie en jeu : present**
- Retours : isArena: bool

### `C_PvP.IsBattleground() -> isBattleground`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Retours : isBattleground: bool

### `C_PvP.IsBattlegroundEnlistmentBonusActive() -> battlegroundActive, brawlActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Retours : battlegroundActive: bool; brawlActive: bool

### `C_PvP.IsBrawlSoloRBG() -> isBrawlSoloRBG`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPMatch)
- Retours : isBrawlSoloRBG: bool

### `C_PvP.IsBrawlSoloShuffle() -> isBrawlSoloShuffle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPMatch)
- Retours : isBrawlSoloShuffle: bool

### `C_PvP.IsInBrawl() -> isInBrawl`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (QueueStatusFrame, StaticPopup_Game, Deprecated_ArenaUI)
- Retours : isInBrawl: bool

### `C_PvP.IsInRatedMatchWithDeserterPenalty() -> isInRatedMatchWithDeserterPenalty`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase, LFGUtil)
- Retours : isInRatedMatchWithDeserterPenalty: bool

### `C_PvP.IsMatchActive() -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PVPMatch, QueueStatusFrame, UnitFrame)
- Retours : isActive: bool

### `C_PvP.IsMatchComplete() -> isComplete`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (PVPMatch, UnitFrame, QueueStatusFrame)
- Retours : isComplete: bool

### `C_PvP.IsMatchConsideredArena() -> asArena`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (QueueStatusFrame, UnitFrame)
- Retours : asArena: bool

### `C_PvP.IsMatchFactional() -> isFactional`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PVPMatch)
- Retours : isFactional: bool

### `C_PvP.IsPVPMap() -> isPVPMap`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NamePlates, FrameXML)
- Retours : isPVPMap: bool

### `C_PvP.IsRatedArena() -> isRatedArena`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : isRatedArena: bool

### `C_PvP.IsRatedBattleground() -> isRatedBattleground`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : isRatedBattleground: bool

### `C_PvP.IsRatedMap() -> isRatedMap`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UnitPopup, PVPMatch)
- Retours : isRatedMap: bool

### `C_PvP.IsRatedSoloRBG() -> isRatedSoloRBG`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PVPMatch)
- Retours : isRatedSoloRBG: bool

### `C_PvP.IsRatedSoloShuffle() -> isRatedSoloShuffle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PVPMatch)
- Retours : isRatedSoloShuffle: bool

### `C_PvP.IsSoloRBG() -> isSoloRBG`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPMatch)
- Retours : isSoloRBG: bool

### `C_PvP.IsSoloShuffle() -> isSoloShuffle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (QueueStatusFrame, PVPMatch, Deprecated_ArenaUI)
- Retours : isSoloShuffle: bool

### `C_PvP.IsSubZonePVPPOI() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `C_PvP.IsTrainingGroundsArena(lfgDungeonsID) -> isTrainingGroundsArena`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : lfgDungeonsID: number
- Retours : isTrainingGroundsArena: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.IsTrainingGroundsBG(lfgDungeonsID) -> isTrainingGroundsBG`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : lfgDungeonsID: number
- Retours : isTrainingGroundsBG: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.IsWarModeActive() -> warModeActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, UnitPopup)
- Retours : warModeActive: bool

### `C_PvP.IsWarModeDesired() -> warModeDesired`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (FrameXMLUtil, PlayerSpells, GroupFinder)
- Retours : warModeDesired: bool

### `C_PvP.IsWarModeFeatureEnabled() -> warModeEnabled`
- Statut : **verifie en jeu : present**
- Retours : warModeEnabled: bool

### `C_PvP.JoinBattlefield(battlemasterListId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PVPUI, LFGUtil, UIPanels_Game)
- Arguments : battlemasterListId: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PvP.JoinBrawl(isSpecialBrawl)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Arguments : isSpecialBrawl: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.JoinRandomTrainingGroundArena()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)

### `C_PvP.JoinRandomTrainingGroundBG()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)

### `C_PvP.JoinRatedBGBlitz()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)

### `C_PvP.JoinTrainingGround(trainingGroundID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Arguments : trainingGroundID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.RequestCrowdControlSpell(playerToken)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Commentator, Deprecated_ArenaUI, UnitFrame)
- Arguments : playerToken: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.SetPVP(enablePVP)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Arguments : enablePVP: bool = False
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PvP.SetWarModeDesired(warModeDesired)`
- Statut : **verifie en jeu : present**
- Arguments : warModeDesired: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PvP.StartSoloRBGWarGameByName(args) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : args: cstring
- Retours : success: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.StartSpectatorSoloRBGWarGame(opaqueID1, opaqueID2, specifiedMap, tournamentRules) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : opaqueID1: number; opaqueID2: number; specifiedMap: cstring; tournamentRules: bool
- Retours : success: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PvP.TogglePVP()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Restrictions : HasRestrictions

### `C_PvP.ToggleWarMode()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Restrictions : HasRestrictions

## Evenements

### `ARENA_OPPONENT_UPDATE`
- Arguments : unitToken: cstring; updateReason: cstring

### `ARENA_PREP_OPPONENT_SPECIALIZATIONS`
- Arguments : aucun documente

### `ARENA_SEASON_WORLD_STATE`
- Arguments : aucun documente

### `BATTLEFIELD_AUTO_QUEUE`
- Arguments : aucun documente

### `BATTLEFIELD_AUTO_QUEUE_EJECT`
- Arguments : aucun documente

### `BATTLEFIELD_QUEUE_TIMEOUT`
- Arguments : aucun documente

### `BATTLEFIELDS_CLOSED`
- Arguments : aucun documente

### `BATTLEFIELDS_SHOW`
- Arguments : isArena: bool?; battleMasterListID: number?

### `BATTLEGROUND_OBJECTIVES_UPDATE`
- Arguments : aucun documente

### `BATTLEGROUND_POINTS_UPDATE`
- Arguments : aucun documente

### `GDF_SIM_COMPLETE`
- Arguments : aucun documente

### `HONOR_LEVEL_UPDATE`
- Arguments : isHigherLevel: bool

### `NOTIFY_PVP_AFK_RESULT`
- Arguments : offender: cstring; numBlackMarksOnOffender: number; numPlayersIHaveReported: number

### `PLAYER_ENTERING_BATTLEGROUND`
- Arguments : aucun documente

### `PLAYER_JOINED_PVP_MATCH`
- Arguments : aucun documente

### `PLAYER_PVP_FLAG_CHANGED`
- Arguments : isPvpFlagged: bool

### `POST_MATCH_CURRENCY_REWARD_UPDATE`
- Arguments : reward: PVPPostMatchCurrencyReward

### `POST_MATCH_ITEM_REWARD_UPDATE`
- Arguments : aucun documente

### `PVP_BRAWL_INFO_UPDATED`
- Arguments : aucun documente

### `PVP_MATCH_ACTIVE`
- Arguments : aucun documente

### `PVP_MATCH_COMPLETE`
- Arguments : winner: number; duration: time_t

### `PVP_MATCH_INACTIVE`
- Arguments : aucun documente

### `PVP_MATCH_STATE_CHANGED`
- Arguments : aucun documente

### `PVP_RATED_STATS_UPDATE`
- Arguments : aucun documente

### `PVP_REWARDS_UPDATE`
- Arguments : aucun documente

### `PVP_ROLE_POPUP_HIDE`
- Arguments : readyCheckInfo: PvpReadyCheckInfo?

### `PVP_ROLE_POPUP_SHOW`
- Arguments : readyCheckInfo: PvpReadyCheckInfo

### `PVP_ROLE_UPDATE`
- Arguments : aucun documente

### `PVP_SPECIAL_EVENT_INFO_UPDATED`
- Arguments : aucun documente

### `PVP_TYPES_ENABLED`
- Arguments : wargameBattlegrounds: bool; ratedBattlegrounds: bool; ratedArenas: bool; ratedSoloShuffle: bool; ratedBGBlitz: bool

### `PVP_VEHICLE_INFO_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PVP_WORLDSTATE_UPDATE`
- Arguments : aucun documente

### `PVPQUEUE_ANYWHERE_SHOW`
- Arguments : aucun documente

### `PVPQUEUE_ANYWHERE_UPDATE_AVAILABLE`
- Arguments : aucun documente

### `TRAINING_GROUNDS_ENABLED_STATUS_UPDATED`
- Arguments : aucun documente

### `UPDATE_ACTIVE_BATTLEFIELD`
- Arguments : aucun documente

### `UPDATE_BATTLEFIELD_SCORE`
- Arguments : aucun documente

### `UPDATE_BATTLEFIELD_STATUS`
- Arguments : battleFieldIndex: number

### `WAR_MODE_STATUS_UPDATE`
- Arguments : warModeEnabled: bool

### `WARGAME_INVITE_SENT`
- Arguments : aucun documente

### `WARGAME_REQUEST_RESPONSE`
- Arguments : responderGUID: WOWGUID; responderName: cstring?; accepted: bool

### `WARGAME_REQUESTED`
- Arguments : opposingPartyMemberName: cstring; battlegroundName: cstring; timeoutSeconds: time_t; tournamentRules: bool

### `WORLD_PVP_QUEUE`
- Arguments : aucun documente

## Types

### `BrawlType` (Enumeration)
- Valeurs : None=0, Battleground=1, Arena=2, LFG=3, SoloShuffle=4, SoloRbg=5

### `PvPMatchState` (Enumeration)
- Valeurs : Inactive=0, Waiting=1, StartUp=2, Engaged=3, PostRound=4, Complete=5

### `BattlefieldCurrencyReward` (Structure)
- Champs : id: number; quantity: number

### `BattlefieldItemReward` (Structure)
- Champs : id: number; name: cstring; texture: fileID; quantity: number

### `BattlefieldRewards` (Structure)
- Champs : honor: number; experience: number; itemRewards: table<BattlefieldItemReward>?; currencyRewards: table<BattlefieldCurrencyReward>?; roleShortageBonus: RoleShortageReward?

### `BattlefieldVehicleInfo` (Structure)
- Champs : x: number; y: number; name: cstring; isOccupied: bool; atlas: textureAtlas; textureWidth: number; textureHeight: number; facing: number; isPlayer: bool; isAlive: bool; shouldDrawBelowPlayerBlips: bool

### `BattlegroundInfo` (Structure)
- Champs : name: cstring; icon: fileID?; gameType: cstring; shortDescription: cstring; longDescription: cstring; mapDescription: cstring; maxPlayers: number; battlegroundID: number?; lfgDungeonID: number?; mapID: number?; isHoliday: bool; isRandom: bool; canEnter: bool; isTrainingGround: bool

### `BattlemasterListInfo` (Structure)
- Champs : name: string; matchmakingType: PvPMatchmakingType; minPlayers: number; maxPlayers: number; icon: fileID; longDescription: string; shortDescription: string

### `HonorRewardInfo` (Structure)
- Champs : honorLevelName: string; badgeFileDataID: fileID; achievementRewardedID: number

### `LevelUpBattlegroundInfo` (Structure)
- Champs : id: number; icon: fileID; name: string; isEpic: bool

### `MatchPVPStatColumn` (Structure)
- Champs : pvpStatID: number; columnHeaderID: number; orderIndex: number; name: string; tooltipTitle: string; tooltip: string

### `PvpBrawlInfo` (Structure)
- Champs : brawlID: number; name: string; shortDescription: string; longDescription: string; canQueue: bool; minLevel: number; maxLevel: number; groupsAllowed: bool; crossFactionAllowed: bool = False; timeLeftUntilNextChange: number?; brawlType: BrawlType; mapNames: table<string>; includesAllArenas: bool = False; minItemLevel: number = 0; shouldHideRewardIcon: bool = False

### `PVPPersonalRatedInfo` (Structure)
- Champs : personalRating: number; bestSeasonRating: number; bestWeeklyRating: number; seasonPlayed: number; seasonWon: number; weeklyPlayed: number; weeklyWon: number; lastWeeksBestRating: number; hasWonBracketToday: bool; tier: number; ranking: number?; roundsSeasonPlayed: number; roundsSeasonWon: number; roundsWeeklyPlayed: number; roundsWeeklyWon: number

### `PVPPostMatchCurrencyReward` (Structure)
- Champs : currencyType: number; quantityChanged: number

### `PVPPostMatchItemReward` (Structure)
- Champs : type: string; link: string; quantity: number; specID: number; sex: number; isUpgraded: bool

### `PvpReadyCheckInfo` (Structure)
- Champs : roles: table<PvpRoleQueueInfo>; numPlayersAccepted: number; numPlayersDeclined: number; totalNumPlayers: number

### `PvpRoleQueueInfo` (Structure)
- Champs : role: cstring; totalRole: number; totalAccepted: number; totalDeclined: number

### `PvpScalingData` (Structure)
- Champs : scalingDataID: number; specializationID: number; name: cstring; value: number

### `PVPScoreInfo` (Structure)
- Champs : name: string; guid: WOWGUID; killingBlows: number; honorableKills: number; deaths: number; honorGained: number; faction: number; raceName: string; gender: number; className: string; classToken: string; damageDone: number; healingDone: number; rating: number; ratingChange: number; prematchMMR: number; mmrChange: number; postmatchMMR: number; talentSpec: string; honorLevel: number; roleAssigned: number; stats: table<PVPStatInfo>

### `PVPStatInfo` (Structure)
- Champs : pvpStatID: number; pvpStatValue: number; orderIndex: number; name: string; tooltip: string; iconName: string

### `PVPTeamInfo` (Structure)
- Champs : name: string; size: number; rating: number; ratingNew: number; ratingMMR: number

### `PvpTierInfo` (Structure)
- Champs : name: string; descendRating: number; ascendRating: number; descendTier: number; ascendTier: number; pvpTierEnum: number; tierIconID: fileID

### `RandomBGInfo` (Structure)
- Champs : canQueue: bool; bgID: number; bgIndex: luaIndex; hasRandomWinToday: bool; minLevel: number; maxLevel: number; name: string

### `RatedBGBlitzSpecStats` (Structure)
- Champs : weeklyMostPlayedSpecID: number; weeklyMostPlayedSpecGames: number; seasonMostPlayedSpecID: number; seasonMostPlayedSpecGames: number

### `RatedMatchDeserterPenalty` (Structure)
- Champs : personalRatingChange: number; queuePenaltySpellID: number; queuePenaltyDuration: number

### `RatedSoloShuffleSpecStats` (Structure)
- Champs : weeklyMostPlayedSpecID: number; weeklyMostPlayedSpecRounds: number; seasonMostPlayedSpecID: number; seasonMostPlayedSpecRounds: number

### `RoleShortageReward` (Structure)
- Champs : validRoles: table<cstring>; rewardSpellID: number; rewardItemID: number

### `WorldPVPBattlegroundInfo` (Structure)
- Champs : bgID: number; name: string; isActive: bool; canQueue: bool; canEnter: bool; startTime: time_t; minLevel: number; maxLevel: number

