---
title: Ref API - C_LFGList
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LFGList` (namespace `C_LFGList`) : 52 fonctions, 17 evenements, 11 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LFGList.CanActiveEntryUseAutoAccept() -> canUseAutoAccept`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : canUseAutoAccept: bool

### `C_LFGList.CanCreateQuestGroup(questID) -> canCreate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : questID: number
- Retours : canCreate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.CanCreateScenarioGroup(scenarioID) -> canCreate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : scenarioID: number
- Retours : canCreate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.ClearApplicationTextFields()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)

### `C_LFGList.ClearCreationTextFields()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder, GroupFinder_VanillaStyle)

### `C_LFGList.ClearSearchTextFields()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)

### `C_LFGList.ConfirmCensoredActiveEntry()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)

### `C_LFGList.CopyActiveEntryInfoToCreationFields()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder, GroupFinder_VanillaStyle)

### `C_LFGList.CreateListing(createData) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder, GroupFinder_VanillaStyle)
- Arguments : createData: LfgListingCreateData
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_LFGList.CreateScenarioListing(activityID, itemLevel, autoAccept, privateGroup, scenarioID) -> canCreate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : activityID: number; itemLevel: number; autoAccept: bool; privateGroup: bool; scenarioID: number
- Retours : canCreate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.DoesCensoredTextMatch(name, comment) -> isMatch`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : name: cstring; comment: cstring
- Retours : isMatch: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.DoesEntryTitleMatchPrebuiltTitle(activityID, groupID, playstyle, generalPlaystyle) -> matches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : activityID: number; groupID: number; playstyle: LFGEntryPlaystyle?; generalPlaystyle: LFGEntryGeneralPlaystyle?
- Retours : matches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetActiveEntryInfo() -> entryData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 26 appels (GroupFinder, GroupFinder_VanillaStyle, QueueStatusFrame)
- Retours : entryData: LfgEntryData
- Restrictions : MayReturnNothing, SecretInChatMessagingLockdown

### `C_LFGList.GetActivityFullName(activityID, questID, showWarmode) -> fullName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GroupFinder, QueueStatusFrame, UIPanels_Game)
- Arguments : activityID: number; questID: number?; showWarmode: bool?
- Retours : fullName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetActivityGroupInfo(groupID) -> name, orderIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (GroupFinder_VanillaStyle, GroupFinder)
- Arguments : groupID: number
- Retours : name: string; orderIndex: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetActivityInfoTable(activityID, questID, showWarmode) -> activityInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 49 appels (GroupFinder_VanillaStyle, GroupFinder, QuickJoin)
- Arguments : activityID: number; questID: number?; showWarmode: bool?
- Retours : activityInfo: GroupFinderActivityInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetAdvancedFilter() -> options`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GroupFinder)
- Retours : options: AdvancedFilterOptions

### `C_LFGList.GetApplicantBestDungeonScore(localID, applicantIndex) -> bestDungeonScoreForListing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : localID: number; applicantIndex: luaIndex
- Retours : bestDungeonScoreForListing: BestDungeonScoreMapInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetApplicantDungeonScoreForListing(localID, applicantIndex, activityID) -> bestDungeonScoreForListing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : localID: number; applicantIndex: luaIndex; activityID: number
- Retours : bestDungeonScoreForListing: BestDungeonScoreMapInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetApplicantInfo(applicantID) -> applicantData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GroupFinder)
- Arguments : applicantID: number
- Retours : applicantData: LfgApplicantData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_LFGList.GetApplicantPvpRatingInfoForListing(localID, applicantIndex, activityID) -> pvpRatingInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)
- Arguments : localID: number; applicantIndex: luaIndex; activityID: number
- Retours : pvpRatingInfo: PvpRatingInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetAvailableActivityGroups(categoryID, filter) -> activityIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (GroupFinder, GroupFinder_VanillaStyle)
- Arguments : categoryID: number; filter: number = 0
- Retours : activityIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetFilteredSearchResults() -> totalResultsFound, filteredResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle, GroupFinder)
- Retours : totalResultsFound: number; filteredResults: table<number>

### `C_LFGList.GetGroupLeaverCountsByRole() -> tankLeavers, healerLeavers, damageLeavers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : tankLeavers: number; healerLeavers: number; damageLeavers: number

### `C_LFGList.GetKeystoneForActivity(activityID) -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : activityID: number
- Retours : level: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetLfgCategoryInfo(categoryID) -> categoryData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (GroupFinder, GroupFinder_VanillaStyle)
- Arguments : categoryID: number
- Retours : categoryData: LfgCategoryData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel(getTimewalking) -> activityID, groupID, keystoneLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)
- Arguments : getTimewalking: bool = False
- Retours : activityID: number; groupID: number; keystoneLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetPlaystyleString(playstyle, generalPlaystyle, activityInfo) -> playstyleString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : playstyle: LFGEntryPlaystyle; generalPlaystyle: LFGEntryGeneralPlaystyle; activityInfo: GroupFinderActivityInfo
- Retours : playstyleString: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.GetPremadeGroupFinderStyle() -> style`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GroupFinder_VanillaStyle, Game, LFGUtil)
- Retours : style: PremadeGroupFinderStyle

### `C_LFGList.GetSearchResultInfo(searchResultID) -> searchResultData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 25 appels (GroupFinder, GroupFinder_VanillaStyle, QueueStatusFrame)
- Arguments : searchResultID: number
- Retours : searchResultData: LfgSearchResultData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_LFGList.GetSearchResultLeaderInfo(searchResultID) -> leaderInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle)
- Arguments : searchResultID: number
- Retours : leaderInfo: LfgSearchResultPlayerInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_LFGList.GetSearchResultPlayerInfo(searchResultID, memberIndex) -> playerInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder_VanillaStyle, GroupFinder)
- Arguments : searchResultID: number; memberIndex: luaIndex
- Retours : playerInfo: LfgSearchResultPlayerInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_LFGList.GetSearchResults() -> totalResultsFound, results`
- Statut : **verifie en jeu : present**
- Retours : totalResultsFound: number; results: table<number>

### `C_LFGList.HasActiveEntryInfo() -> hasActiveEntryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 46 appels (GroupFinder_VanillaStyle, GroupFinder, PVPUI)
- Retours : hasActiveEntryInfo: bool

### `C_LFGList.HasSearchResultInfo(searchResultID) -> hasSearchResultInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder, UIPanels_Game)
- Arguments : searchResultID: number
- Retours : hasSearchResultInfo: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.IsCensoredActiveEntryUnresolved() -> isUnresolved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GroupFinder)
- Retours : isUnresolved: bool

### `C_LFGList.IsPlayerAuthenticatedForLFG(activityCategoryID) -> isAuthenticated`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GroupFinder, GroupFinder_VanillaStyle)
- Arguments : activityCategoryID: number?
- Retours : isAuthenticated: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.IsPlayerValidForEndgameFieldEdits() -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder)
- Retours : isValid: bool

### `C_LFGList.IsPremadeGroupFinderEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `C_LFGList.ListingUsesEndgameEditRestrictions(activityID) -> isEndgameListing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder)
- Arguments : activityID: number
- Retours : isEndgameListing: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.ReportGroupAsAdvertisement(searchResultID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : searchResultID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_LFGList.RevealCensoredActiveEntry()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)

### `C_LFGList.RevealCensoredSearchResult(searchResultID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : searchResultID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.SaveAdvancedFilter(options)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GroupFinder)
- Arguments : options: AdvancedFilterOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.Search(categoryID, filter, preferredFilters, languageFilter, searchCrossFactionListings, advancedFilter, activityIDsFilter)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle, GroupFinder)
- Arguments : categoryID: number; filter: number = 0; preferredFilters: number = 0; languageFilter: WowLocale?; searchCrossFactionListings: bool? = False; advancedFilter: AdvancedFilterOptions?; activityIDsFilter: table<number>?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_LFGList.SetEntryTitle(activityID, groupID, playstyle, generalPlaystyle)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : activityID: number; groupID: number; playstyle: LFGEntryPlaystyle?; generalPlaystyle: LFGEntryGeneralPlaystyle?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_LFGList.SetSearchToActivity(activityID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)
- Arguments : activityID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.SetSearchToQuestID(questID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.SetSearchToScenarioID(scenarioID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : scenarioID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.UpdateListing(createData) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GroupFinder, GroupFinder_VanillaStyle)
- Arguments : createData: LfgListingCreateData
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_LFGList.ValidateRequiredDungeonScore(dungeonScore) -> passes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : dungeonScore: number
- Retours : passes: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGList.ValidateRequiredPvpRatingForActivity(activityID, rating) -> passes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : activityID: number; rating: number
- Retours : passes: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LFG_GROUP_DELISTED_LEADERSHIP_CHANGE`
- Arguments : listingName: string; automaticDelistTimeRemaining: number

### `LFG_LIST_ACTIVE_ENTRY_UPDATE`
- Arguments : created: bool?

### `LFG_LIST_APPLICANT_LIST_UPDATED`
- Arguments : newPendingEntry: bool?; newPendingEntryWithData: bool?

### `LFG_LIST_APPLICANT_UPDATED`
- Arguments : applicantID: number

### `LFG_LIST_APPLICATION_STATUS_UPDATED`
- Arguments : searchResultID: number; newStatus: cstring; oldStatus: cstring; groupName: kstringLfgListChat

### `LFG_LIST_AVAILABILITY_UPDATE`
- Arguments : aucun documente

### `LFG_LIST_CENSORED_ACTIVE_ENTRY_UPDATE`
- Arguments : isCensored: bool

### `LFG_LIST_ENTRY_CREATION_FAILED`
- Arguments : aucun documente

### `LFG_LIST_ENTRY_EXPIRED_TIMEOUT`
- Arguments : aucun documente

### `LFG_LIST_ENTRY_EXPIRED_TOO_MANY_PLAYERS`
- Arguments : aucun documente

### `LFG_LIST_JOINED_GROUP`
- Arguments : searchResultID: number; groupName: kstringLfgListChat

### `LFG_LIST_REVEALED_CENSORED_ACTIVE_ENTRY`
- Arguments : aucun documente

### `LFG_LIST_SEARCH_FAILED`
- Arguments : reason: cstring?

### `LFG_LIST_SEARCH_RESULT_UPDATED`
- Arguments : searchResultID: number

### `LFG_LIST_SEARCH_RESULTS_RECEIVED`
- Arguments : aucun documente

### `LFG_LIST_SHOW_SEARCH`
- Arguments : activityIDsFilter: table<number>?; showAllLevelRanges: bool

### `LFG_LIST_UPDATE_SEARCH_RESULTS`
- Arguments : aucun documente

## Types

### `AdvancedFilterOptions` (Structure)
- Champs : needsTank: bool = False; needsHealer: bool = False; needsDamage: bool = False; needsMyClass: bool = False; hasTank: bool = False; hasHealer: bool = False; activities: table<number>; minimumRating: number = 0; difficultyNormal: bool = False; difficultyHeroic: bool = False; difficultyMythic: bool = False; difficultyMythicPlus: bool = False; generalPlaystyle1: bool = False; generalPlaystyle2: bool = False; generalPlaystyle3: bool = False; generalPlaystyle4: bool = False

### `BestDungeonScoreMapInfo` (Structure)
- Champs : mapScore: number; mapName: string; bestRunLevel: number; finishedSuccess: bool; bestRunDurationMs: number; bestLevelIncrement: number

### `GroupFinderActivityInfo` (Structure)
- Champs : fullName: string; shortName: string; categoryID: number; groupFinderActivityGroupID: number; ilvlSuggestion: number; filters: number; minLevel: number; minLevelSuggestion: number; maxLevelSuggestion: number; maxNumPlayers: number; displayType: LFGListDisplayType; orderIndex: number; useHonorLevel: bool; showQuickJoinToast: bool; isMythicPlusActivity: bool; isRatedPvpActivity: bool; isCurrentRaidActivity: bool; isPvpActivity: bool; isMythicActivity: bool; allowCrossFaction: bool; isHeroicActivity: bool; isNormalActivity: bool; mapID: number; difficultyID: number; redirectedDifficultyID: number; useDungeonRoleExpectations: bool

### `LfgApplicantData` (Structure)
- Champs : applicantID: number; applicationStatus: cstring; pendingApplicationStatus: cstring?; numMembers: number; isNew: bool; comment: kstringLfgListApplicant; displayOrderID: number

### `LfgCategoryData` (Structure)
- Champs : name: cstring; searchPromptOverride: cstring?; separateRecommended: bool; autoChooseActivity: bool; preferCurrentArea: bool; showPlaystyleDropdown: bool; allowCrossFaction: bool

### `LfgEntryData` (Structure)
- Champs : activityIDs: table<number>; requiredItemLevel: number; requiredHonorLevel: number; name: kstringLfgListApplicant; comment: kstringLfgListApplicant; voiceChat: kstringLfgListApplicant; voiceMode: LFGEntryVoiceMode; censored: bool; duration: time_t; autoAccept: bool; privateGroup: bool; questID: number?; requiredDungeonScore: number?; requiredPvpRating: number?; playstyle: LFGEntryPlaystyle?; generalPlaystyle: LFGEntryGeneralPlaystyle?; isCrossFactionListing: bool; newPlayerFriendly: bool

### `LfgListingCreateData` (Structure)
- Champs : activityIDs: table<number>; questID: number?; isAutoAccept: bool = False; isCrossFactionListing: bool = False; isPrivateGroup: bool = False; newPlayerFriendly: bool = False; playstyle: LFGEntryPlaystyle = None; generalPlaystyle: LFGEntryGeneralPlaystyle = None; requiredDungeonScore: number = 0; requiredItemLevel: number = 0; requiredPvpRating: number = 0; voiceMode: LFGEntryVoiceMode = None

### `LfgSearchResultData` (Structure)
- Champs : searchResultID: number; activityIDs: table<number>; leaderName: string?; name: kstringLfgListSearch; comment: kstringLfgListSearch; voiceChat: kstringLfgListSearch; voiceMode: LFGEntryVoiceMode; censored: bool; requiredItemLevel: number; requiredHonorLevel: number; hasSelf: bool; numMembers: number; numBNetFriends: number; numCharFriends: number; numGuildMates: number; isDelisted: bool; autoAccept: bool; isWarMode: bool; age: time_t; questID: number?; leaderOverallDungeonScore: number?; leaderDungeonScoreInfo: table<BestDungeonScoreMapInfo>; leaderBestDungeonScoreInfo: BestDungeonScoreMapInfo?; leaderPvpRatingInfo: table<PvpRatingInfo>; requiredDungeonScore: number?; requiredPvpRating: number?; playstyle: LFGEntryPlaystyle?; generalPlaystyle: LFGEntryGeneralPlaystyle?; crossFactionListing: bool?; leaderFactionGroup: number; newPlayerFriendly: bool?; partyGUID: WOWGUID

### `LfgSearchResultPlayerInfo` (Structure)
- Champs : name: string?; level: number?; areaName: cstring?; className: cstring; classFilename: cstring; specName: cstring?; assignedRole: cstring; lfgRoles: LFGRoles; isLeader: bool; isLeaver: bool = False

### `PvpRatingInfo` (Structure)
- Champs : bracket: number; rating: number; activityName: string; tier: number

### `WowLocale` (Structure)
- Champs : enUS: bool = False; koKR: bool = False; frFR: bool = False; deDE: bool = False; zhCN: bool = False; zhTW: bool = False; esES: bool = False; esMX: bool = False; ruRU: bool = False; ptBR: bool = False; itIT: bool = False

