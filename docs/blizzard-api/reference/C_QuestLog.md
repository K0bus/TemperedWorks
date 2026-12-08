---
title: Ref API - C_QuestLog
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestLog` (namespace `C_QuestLog`) : 93 fonctions, 17 evenements, 10 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestLog.AbandonQuest()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)

### `C_QuestLog.AddQuestWatch(questID) -> wasWatched`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, POIButton, ObjectiveTracker)
- Arguments : questID: number
- Retours : wasWatched: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.AddWorldQuestWatch(questID, watchType) -> wasWatched`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Arguments : questID: number; watchType: QuestWatchType?
- Retours : wasWatched: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.CanAbandonQuest(questID) -> canAbandon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : canAbandon: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.DoesQuestAwardReputationWithFaction(questID, targetFactionID) -> awardsReputation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedMapDataProviders, GameTooltip, UIPanels_Game)
- Arguments : questID: number; targetFactionID: number
- Retours : awardsReputation: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetAbandonQuest() -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : questID: number

### `C_QuestLog.GetAbandonQuestItems() -> itemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : itemIDs: table<number>
- Restrictions : MayReturnNothing

### `C_QuestLog.GetActivePreyQuest() -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Retours : questID: number
- Restrictions : MayReturnNothing

### `C_QuestLog.GetActiveThreatMaps() -> uiMapIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (WorldMap)
- Retours : uiMapIDs: table<number>
- Restrictions : MayReturnNothing

### `C_QuestLog.GetAllCompletedQuestIDs() -> quests`
- Statut : **verifie en jeu : present**
- Retours : quests: table<number>

### `C_QuestLog.GetBountiesForMapID(uiMapID) -> bounties`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, FrameXMLUtil)
- Arguments : uiMapID: number
- Retours : bounties: table<BountyInfo>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetBountySetInfoForMapID(uiMapID) -> displayLocation, lockQuestID, bountySetID, isActivitySet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game, WorldMap, FrameXMLUtil)
- Arguments : uiMapID: number
- Retours : displayLocation: MapOverlayDisplayLocation; lockQuestID: number; bountySetID: number; isActivitySet: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetDistanceSqToQuest(questID) -> distanceSq, onContinent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : questID: number
- Retours : distanceSq: number; onContinent: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetHeaderIndexForQuest(questID) -> index`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : index: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetInfo(questLogIndex) -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 12 appels (UIPanels_Game, PTRFeedback, FrameXML)
- Arguments : questLogIndex: luaIndex
- Retours : info: QuestInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetLogIndexForQuestID(questID) -> questLogIndex`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Only returns a log index for actual quests, not headers
- Usage dans l'UI Blizzard : 42 appels (NewPlayerExperience, UIPanels_Game, FrameXMLUtil)
- Arguments : questID: number
- Retours : questLogIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetMapForQuestPOIs() -> uiMapID`
- Statut : **verifie en jeu : present**
- Retours : uiMapID: number

### `C_QuestLog.GetMaxNumQuests() -> maxNumQuests`
- Statut : **verifie en jeu : present**
- Role : This is the maximum number of quests a player can be on, including hidden quests, world quests, emissaries etc
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Retours : maxNumQuests: number

### `C_QuestLog.GetMaxNumQuestsCanAccept() -> maxNumQuestsCanAccept`
- Statut : **verifie en jeu : present**
- Role : This is the maximum number of standard quests a player can accept. These are quests that are normally visible in the quest log.
- Retours : maxNumQuestsCanAccept: number

### `C_QuestLog.GetNextWaypoint(questID) -> mapID, x, y`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : mapID: number; x: number; y: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetNextWaypointForMap(questID, uiMapID) -> x, y`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number; uiMapID: number
- Retours : x: number; y: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetNextWaypointText(questID) -> waypointText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ObjectiveTracker, SharedMapDataProviders, UIPanels_Game)
- Arguments : questID: number
- Retours : waypointText: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetNumQuestLogEntries() -> numShownEntries, numQuests`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 17 appels (UIPanels_Game, BoostTutorial, PTRFeedback)
- Retours : numShownEntries: number; numQuests: number

### `C_QuestLog.GetNumQuestObjectives(questID) -> leaderboardCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders, GameTooltip)
- Arguments : questID: number
- Retours : leaderboardCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetNumQuestWatches() -> numQuestWatches`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (ObjectiveTracker, UIPanels_Game)
- Retours : numQuestWatches: number

### `C_QuestLog.GetNumWorldQuestWatches() -> numQuestWatches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : numQuestWatches: number

### `C_QuestLog.GetQuestAdditionalHighlights(questID) -> uiMapID, worldQuests, worldQuestsElite, dungeons, treasures`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : uiMapID: number; worldQuests: bool; worldQuestsElite: bool; dungeons: bool; treasures: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestDetailsTheme(questID) -> theme`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FrameXMLUtil, UIPanels_Game, POIButton)
- Arguments : questID: number
- Retours : theme: QuestTheme?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestDifficultyLevel(questID) -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : level: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestIDForLogIndex(questLogIndex) -> questID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Only returns a questID for actual quests, not headers
- Usage dans l'UI Blizzard : 5 appels (BoostTutorial, TutorialManager, ObjectiveTracker)
- Arguments : questLogIndex: luaIndex
- Retours : questID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestIDForQuestWatchIndex(questWatchIndex) -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : questWatchIndex: luaIndex
- Retours : questID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestIDForWorldQuestWatchIndex(questWatchIndex) -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : questWatchIndex: luaIndex
- Retours : questID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestLogMajorFactionReputationRewards(questID) -> reputationRewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : reputationRewards: table<QuestRewardReputationInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestLogPortraitGiver(questLogIndex) -> portraitGiver, portraitGiverText, portraitGiverName, portraitGiverMount, portraitGiverModelSceneID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : questLogIndex: luaIndex?
- Retours : portraitGiver: number; portraitGiverText: cstring; portraitGiverName: cstring; portraitGiverMount: number; portraitGiverModelSceneID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestObjectives(questID) -> objectives`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (Tutorials, PTRFeedback, NewPlayerExperience)
- Arguments : questID: number
- Retours : objectives: table<QuestObjectiveInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestRewardCurrencies(questID) -> questRewardCurrencies`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (ObjectiveTracker, IslandsQueueUI, HousingDashboard)
- Arguments : questID: number
- Retours : questRewardCurrencies: table<QuestRewardCurrencyInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestRewardCurrencyInfo(questID, currencyIndex, isChoice) -> questRewardCurrencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, UIPanels_Game)
- Arguments : questID: number; currencyIndex: luaIndex; isChoice: bool
- Retours : questRewardCurrencyInfo: QuestRewardCurrencyInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestTagInfo(questID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (FrameXMLUtil, SharedMapDataProviders, UIPanels_Game)
- Arguments : questID: number
- Retours : info: QuestTagInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestTimers() -> questTimers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestTimer)
- Retours : questTimers: table<QuestTimerInfo>

### `C_QuestLog.GetQuestType(questID) -> questType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Arguments : questID: number
- Retours : questType: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestWatchType(questID) -> watchType`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (FrameXMLUtil, UIPanels_Game, SharedMapDataProviders)
- Arguments : questID: number
- Retours : watchType: QuestWatchType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetQuestsOnMap(uiMapID) -> quests`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : quests: table<QuestPOIMapInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetRequiredMoney(questID) -> requiredMoney`
- Statut : **verifie en jeu : present**
- Role : Uses the selected quest if no questID is provided
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, ObjectAPI)
- Arguments : questID: number?
- Retours : requiredMoney: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetSelectedQuest() -> questID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game)
- Retours : questID: number

### `C_QuestLog.GetSuggestedGroupSize(questID) -> suggestedGroupSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : suggestedGroupSize: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetTimeAllowed(questID) -> totalTime, elapsedTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : questID: number
- Retours : totalTime: number; elapsedTime: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetTitleForLogIndex(questLogIndex) -> title`
- Statut : **verifie en jeu : present**
- Role : Returns a valid title for anything that is in the quest log.
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, QuestTimer)
- Arguments : questLogIndex: luaIndex
- Retours : title: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetTitleForQuestID(questID) -> title`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Only returns a valid title for quests, header titles cannot be discovered using this.
- Usage dans l'UI Blizzard : 12 appels (ObjectiveTracker, SharedMapDataProviders, TutorialManager)
- Arguments : questID: number
- Retours : title: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.GetTrivialRange() -> range`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Retours : range: number

### `C_QuestLog.GetZoneStoryInfo(uiMapID) -> achievementID, storyMapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : uiMapID: number
- Retours : achievementID: number; storyMapID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestLog.HasActiveThreats() -> hasActiveThreats`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Retours : hasActiveThreats: bool

### `C_QuestLog.IsAccountQuest(questID) -> isAccountQuest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (BoostTutorial, FrameXMLUtil, GameTooltip)
- Arguments : questID: number
- Retours : isAccountQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsComplete(questID) -> isComplete`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 22 appels (NewPlayerExperience, UIPanels_Game, Tutorials)
- Arguments : questID: number
- Retours : isComplete: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsEliteQuest(questID) -> isEliteQuest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : isEliteQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsFailed(questID) -> isFailed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, ObjectiveTracker)
- Arguments : questID: number
- Retours : isFailed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsImportantQuest(questID) -> isImportant`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questID: number
- Retours : isImportant: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsMetaQuest(questID) -> isMeta`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questID: number
- Retours : isMeta: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsOnMap(questID) -> onMap, hasLocalPOI`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questID: number
- Retours : onMap: bool; hasLocalPOI: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsOnQuest(questID) -> isOnQuest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Tutorials, ObjectAPI, FrameXMLUtil)
- Arguments : questID: number
- Retours : isOnQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsPushableQuest(questID) -> isPushable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, ObjectiveTracker)
- Arguments : questID: number
- Retours : isPushable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestBounty(questID) -> isBounty`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, FrameXMLUtil)
- Arguments : questID: number
- Retours : isBounty: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestCalling(questID) -> isCalling`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SharedMapDataProviders, POIButton, CovenantCallings)
- Arguments : questID: number
- Retours : isCalling: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestCriteriaForBounty(questID, bountyQuestID) -> isCriteriaForBounty`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedMapDataProviders, UIPanels_Game)
- Arguments : questID: number; bountyQuestID: number
- Retours : isCriteriaForBounty: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestDisabledForSession(questID) -> isDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (UIPanels_Game, FrameXMLUtil, PTRFeedback)
- Arguments : questID: number
- Retours : isDisabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestFlaggedCompleted(questID) -> isCompleted`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 47 appels (NewPlayerExperience, Tutorials, TutorialManager)
- Arguments : questID: number
- Retours : isCompleted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestFlaggedCompletedOnAccount(questID) -> isCompletedOnAccount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders, HousingTutorials, UIPanels_Game)
- Arguments : questID: number
- Retours : isCompletedOnAccount: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestFromContentPush(questID) -> isFromContentPush`
- Statut : **verifie en jeu : present**
- Arguments : questID: number
- Retours : isFromContentPush: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestInvasion(questID) -> isInvasion`
- Statut : **verifie en jeu : present**
- Arguments : questID: number
- Retours : isInvasion: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestReplayable(questID) -> isReplayable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : questID: number
- Retours : isReplayable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestReplayedRecently(questID) -> recentlyReplayed`
- Statut : **verifie en jeu : present**
- Arguments : questID: number
- Retours : recentlyReplayed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestTask(questID) -> isTask`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ObjectiveTracker, FrameXMLUtil, UIPanels_Game)
- Arguments : questID: number
- Retours : isTask: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsQuestTrivial(questID) -> isTrivial`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number
- Retours : isTrivial: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsRepeatableQuest(questID) -> isRepeatable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questID: number
- Retours : isRepeatable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsThreatQuest(questID) -> isThreat`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SharedMapDataProviders, ObjectiveTracker, CovenantCallings)
- Arguments : questID: number
- Retours : isThreat: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsUnitOnQuest(unit, questID) -> isOnQuest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : unit: UnitToken; questID: number
- Retours : isOnQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.IsWorldQuest(questID) -> isWorldQuest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, GameTooltip)
- Arguments : questID: number
- Retours : isWorldQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.QuestCanHaveWarModeBonus(questID) -> hasBonus`
- Statut : **verifie en jeu : present**
- Role : Tests whether a quest is eligible for warmode bonuses (e.g. most world quests, some daily quests
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : questID: number
- Retours : hasBonus: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.QuestContainsFirstTimeRepBonusForPlayer(questID) -> questContainsFirstTimeRepBonusForPlayer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : questContainsFirstTimeRepBonusForPlayer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.QuestHasQuestSessionBonus(questID) -> hasBonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : hasBonus: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.QuestHasWarModeBonus(questID) -> hasBonus`
- Statut : **verifie en jeu : present**
- Role : Tests whether a quest in the player's quest log that is eligible for warmode bonuses (see 'QuestCanHaveWarModeBOnus') has been completed in warmode (including accepting it)
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : hasBonus: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.QuestIgnoresAccountCompletedFiltering(questID) -> questIgnoresAccountCompletedFiltering`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number
- Retours : questIgnoresAccountCompletedFiltering: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.ReadyForTurnIn(questID) -> readyForTurnIn`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (NewPlayerExperience, FrameXMLUtil, Tutorials)
- Arguments : questID: number
- Retours : readyForTurnIn: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.RemoveQuestWatch(questID) -> wasRemoved`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (ObjectiveTracker, UIPanels_Game, POIButton)
- Arguments : questID: number
- Retours : wasRemoved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.RemoveWorldQuestWatch(questID) -> wasRemoved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : wasRemoved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.RequestLoadQuestByID(questID)`
- Statut : **verifie en jeu : present**
- Arguments : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.SetAbandonQuest()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)

### `C_QuestLog.SetMapForQuestPOIs(uiMapID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : uiMapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.SetSelectedQuest(questID)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, BoostTutorial)
- Arguments : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.ShouldDisplayTimeRemaining(questID) -> displayTimeRemaining`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Arguments : questID: number
- Retours : displayTimeRemaining: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.ShouldShowQuestRewards(questID) -> shouldShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : questID: number
- Retours : shouldShow: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.SortQuestWatches()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker)

### `C_QuestLog.UnitIsRelatedToActiveQuest(unit) -> isRelatedToActiveQuest`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : unit: UnitToken
- Retours : isRelatedToActiveQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLog.UpdateCampaignHeaders()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)

## Evenements

### `QUEST_ACCEPTED`
- Arguments : questId: number

### `QUEST_AUTOCOMPLETE`
- Arguments : questId: number

### `QUEST_COMPLETE`
- Arguments : aucun documente

### `QUEST_DATA_LOAD_RESULT`
- Arguments : questID: number; success: bool

### `QUEST_DETAIL`
- Arguments : questStartItemID: number?

### `QUEST_LOG_CRITERIA_UPDATE`
- Arguments : questID: number; specificTreeID: number; description: cstring; numFulfilled: number; numRequired: number

### `QUEST_LOG_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_POI_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_REMOVED`
- Arguments : questID: number; wasReplayQuest: bool

### `QUEST_TURNED_IN`
- Arguments : questID: number; xpReward: number; moneyReward: number

### `QUEST_WATCH_LIST_CHANGED`
- Arguments : questID: number?; added: bool?
- Restrictions : UniqueEvent

### `QUEST_WATCH_UPDATE`
- Arguments : questID: number

### `QUESTLINE_UPDATE`
- Arguments : requestRequired: bool

### `TASK_PROGRESS_UPDATE`
- Arguments : aucun documente

### `TREASURE_PICKER_CACHE_FLUSH`
- Arguments : aucun documente

### `WAYPOINT_UPDATE`
- Arguments : aucun documente

### `WORLD_QUEST_COMPLETED_BY_SPELL`
- Arguments : questID: number

## Types

### `MapOverlayDisplayLocation` (Enumeration)
- Valeurs : Default=0, BottomLeft=1, TopLeft=2, BottomRight=3, TopRight=4, Hidden=5

### `QuestFrequency` (Enumeration)
- Valeurs : Default=0, Daily=1, Weekly=2, ResetByScheduler=3

### `QuestTag` (Enumeration)
- Valeurs : Group=1, PvP=41, Raid=62, Dungeon=81, Legendary=83, Heroic=85, Raid10=88, Raid25=89, Scenario=98, Account=102, CombatAlly=266, Delve=288

### `QuestWatchType` (Enumeration)
- Valeurs : Automatic=0, Manual=1

### `WorldQuestQuality` (Enumeration)
- Valeurs : Common=0, Rare=1, Epic=2

### `QuestInfo` (Structure)
- Champs : title: string; questLogIndex: luaIndex; questID: number; campaignID: number?; level: number; difficultyLevel: number; suggestedGroup: number; frequency: QuestFrequency?; isHeader: bool; useMinimalHeader: bool; sortAsNormalQuest: bool; isCollapsed: bool; startEvent: bool; isTask: bool; isBounty: bool; isStory: bool; isScaling: bool; isOnMap: bool; hasLocalPOI: bool; isHidden: bool; isAutoComplete: bool; overridesSortOrder: bool; readyForTranslation: bool = True; isInternalOnly: bool; isAbandonOnDisable: bool; headerSortKey: number?; questClassification: QuestClassification

### `QuestObjectiveInfo` (Structure)
- Champs : text: string; type: string; finished: bool; numFulfilled: number; numRequired: number; objectiveType: QuestObjectiveType?

### `QuestTagInfo` (Structure)
- Champs : tagName: cstring; tagID: number; worldQuestType: number?; quality: WorldQuestQuality?; tradeskillLineID: number?; isElite: bool?; displayExpiration: bool?

### `QuestTheme` (Structure)
- Champs : background: textureAtlas; seal: textureAtlas; signature: cstring; poiIcon: textureAtlas; mapPinInfo: UIMapPinInfo?

### `QuestTimerInfo` (Structure)
- Champs : questID: number; questTimer: number

