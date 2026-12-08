---
title: Ref API - C_ClubFinder
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ClubFinderInfo` (namespace `C_ClubFinder`) : 55 fonctions, 15 evenements, 10 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ClubFinder.ApplicantAcceptClubInvite(clubFinderGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.ApplicantDeclineClubInvite(clubFinderGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.CancelMembershipRequest(clubFinderGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.CheckAllPlayerApplicantSettings()`
- Statut : **verifie en jeu : present**

### `C_ClubFinder.ClearAllFinderCache()`
- Statut : **verifie en jeu : present**

### `C_ClubFinder.ClearClubApplicantsCache()`
- Statut : **verifie en jeu : present**

### `C_ClubFinder.ClearClubFinderPostingsCache()`
- Statut : **verifie en jeu : present**

### `C_ClubFinder.DoesPlayerBelongToClubFromClubGUID(clubFinderGUID) -> belongsToClub`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Communities, BNet)
- Arguments : clubFinderGUID: WOWGUID
- Retours : belongsToClub: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetClubFinderDisableReason() -> disableReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Communities, UnitPopup)
- Retours : disableReason: ClubFinderDisableReason?

### `C_ClubFinder.GetClubRecruitmentSettings() -> settings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : settings: ClubSettingsInfo

### `C_ClubFinder.GetClubTypeFromFinderGUID(clubFinderGUID) -> clubType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ReportFrame, Communities, UIPanels_Game)
- Arguments : clubFinderGUID: WOWGUID
- Retours : clubType: ClubFinderRequestType
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetFocusIndexFromFlag(flags) -> index`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)
- Arguments : flags: number
- Retours : index: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetPlayerApplicantLocaleFlags() -> localeFlags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : localeFlags: number

### `C_ClubFinder.GetPlayerApplicantSettings() -> settings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : settings: ClubSettingsInfo

### `C_ClubFinder.GetPlayerClubApplicationStatus(clubFinderGUID) -> clubStatus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Communities, BNet)
- Arguments : clubFinderGUID: WOWGUID
- Retours : clubStatus: PlayerClubRequestStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetPlayerSettingsFocusFlagsSelectedCount() -> focusCount`
- Statut : **verifie en jeu : present**
- Retours : focusCount: number

### `C_ClubFinder.GetPostingIDFromClubFinderGUID(clubFinderGUID) -> postingID`
- Statut : **verifie en jeu : present**
- Arguments : clubFinderGUID: WOWGUID
- Retours : postingID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetRecruitingClubInfoFromClubID(clubId) -> clubInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Communities)
- Arguments : clubId: ClubId
- Retours : clubInfo: RecruitingClubInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetRecruitingClubInfoFromFinderGUID(clubFinderGUID) -> clubInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BNet)
- Arguments : clubFinderGUID: WOWGUID
- Retours : clubInfo: RecruitingClubInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetStatusOfPostingFromClubId(postingID) -> postingFlags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : postingID: ClubId
- Retours : postingFlags: table<ClubFinderClubPostingStatusFlags>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.GetTotalMatchingCommunityListSize() -> totalSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : totalSize: number

### `C_ClubFinder.GetTotalMatchingGuildListSize() -> totalSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : totalSize: number

### `C_ClubFinder.HasAlreadyAppliedToLinkedPosting(clubFinderGUID) -> hasAlreadyApplied`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID
- Retours : hasAlreadyApplied: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.HasPostingBeenDelisted(postingID) -> postingDelisted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : postingID: ClubId
- Retours : postingDelisted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.IsCommunityFinderEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : isEnabled: bool

### `C_ClubFinder.IsEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (Communities, UnitPopup, FrameXMLUtil)
- Retours : isEnabled: bool

### `C_ClubFinder.IsListingEnabledFromFlags(flags) -> isListed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : flags: number
- Retours : isListed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.IsPostingBanned(postingID) -> postingBanned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Communities, UnitPopup)
- Arguments : postingID: ClubId
- Retours : postingBanned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.IsValidSearchString(name) -> isApproved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : name: cstring
- Retours : isApproved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.LookupClubPostingFromClubFinderGUID(clubFinderGUID, isLinkedPosting)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID; isLinkedPosting: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.PlayerGetClubInvitationList() -> inviteList`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : inviteList: table<RecruitingClubInfo>
- Restrictions : MayReturnNothing

### `C_ClubFinder.PlayerRequestPendingClubsList(type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Communities, MicroMenu)
- Arguments : type: ClubFinderRequestType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.PlayerReturnPendingCommunitiesList() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : info: table<RecruitingClubInfo>

### `C_ClubFinder.PlayerReturnPendingGuildsList() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : info: table<RecruitingClubInfo>

### `C_ClubFinder.PostClub(clubId, itemLevelRequirement, name, description, avatarId, specs, type, crossFaction) -> succesful`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)
- Arguments : clubId: ClubId; itemLevelRequirement: number; name: string; description: string; avatarId: number; specs: table<number>; type: ClubFinderRequestType; crossFaction: bool = False
- Retours : succesful: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestApplicantList(type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Communities)
- Arguments : type: ClubFinderRequestType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestClubsList(guildListRequested, searchString, specIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : guildListRequested: bool; searchString: string; specIDs: table<number>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestMembershipToClub(clubFinderGUID, comment, specIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID; comment: string; specIDs: table<number>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestNextCommunityPage(startingIndex, pageSize)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : startingIndex: number; pageSize: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestNextGuildPage(startingIndex, pageSize)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : startingIndex: number; pageSize: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestPostingInformationFromClubId(clubId) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities)
- Arguments : clubId: ClubId
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.RequestSubscribedClubPostingIDs()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)

### `C_ClubFinder.ResetClubPostingMapCache()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)

### `C_ClubFinder.RespondToApplicant(clubFinderGUID, playerGUID, shouldAccept, requestType, playerName, forceAccept, reported)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID; playerGUID: WOWGUID; shouldAccept: bool; requestType: ClubFinderRequestType; playerName: string; forceAccept: bool; reported: bool?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.ReturnClubApplicantList(clubId) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities)
- Arguments : clubId: ClubId
- Retours : info: table<ClubFinderApplicantInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.ReturnMatchingCommunityList() -> recruitingClubs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : recruitingClubs: table<RecruitingClubInfo>

### `C_ClubFinder.ReturnMatchingGuildList() -> recruitingClubs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : recruitingClubs: table<RecruitingClubInfo>

### `C_ClubFinder.ReturnPendingClubApplicantList(clubId) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Retours : info: table<ClubFinderApplicantInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SendChatWhisper(clubFinderGUID, playerGUID, applicantType, name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubFinderGUID: WOWGUID; playerGUID: WOWGUID; applicantType: ClubFinderRequestType; name: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SetAllRecruitmentSettings(value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : value: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SetPlayerApplicantLocaleFlags(localeFlags)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : localeFlags: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SetPlayerApplicantSettings(index, checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Communities)
- Arguments : index: number; checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SetRecruitmentLocale(locale)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : locale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.SetRecruitmentSettings(index, checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Communities)
- Arguments : index: number; checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClubFinder.ShouldShowClubFinder() -> shouldShow`
- Statut : **verifie en jeu : present**
- Retours : shouldShow: bool

## Evenements

### `CLUB_FINDER_APPLICANT_INVITE_RECIEVED`
- Arguments : clubFinderGUIDs: table<WOWGUID>

### `CLUB_FINDER_APPLICATIONS_UPDATED`
- Arguments : type: ClubFinderRequestType; clubFinderGUIDs: table<WOWGUID>

### `CLUB_FINDER_CAN_WHISPER_APPLICANT`
- Arguments : applicant: WOWGUID

### `CLUB_FINDER_CLUB_LIST_RETURNED`
- Role : Signals when we recieve club data that can be used
- Arguments : type: ClubFinderRequestType

### `CLUB_FINDER_CLUB_REPORTED`
- Role : Sends an update to the UI about a reported guild or community.
- Arguments : type: ClubFinderRequestType; clubFinderGUID: WOWGUID

### `CLUB_FINDER_COMMUNITY_OFFLINE_JOIN`
- Role : Signals to the UI that you (the player) have joined a community offline.
- Arguments : clubId: ClubId

### `CLUB_FINDER_ENABLED_OR_DISABLED`
- Role : Sends an update to the UI that the club finder feature has been enabled or disabled.
- Arguments : aucun documente

### `CLUB_FINDER_GUILD_REALM_NAME_UPDATED`
- Role : Sends an update to the UI if the realm name of a guild was found asynchronously.
- Arguments : clubFinderGUID: WOWGUID; realmName: string

### `CLUB_FINDER_LINKED_CLUB_RETURNED`
- Role : When a player clicks a club link, this returns that information back about the club they clicked on
- Arguments : clubInfo: RecruitingClubInfo

### `CLUB_FINDER_MEMBERSHIP_LIST_CHANGED`
- Arguments : aucun documente

### `CLUB_FINDER_PLAYER_PENDING_LIST_RECIEVED`
- Arguments : type: ClubFinderRequestType

### `CLUB_FINDER_POST_UPDATED`
- Arguments : clubFinderGUIDs: table<WOWGUID>

### `CLUB_FINDER_RECRUIT_LIST_CHANGED`
- Arguments : aucun documente

### `CLUB_FINDER_RECRUITMENT_POST_RETURNED`
- Role : Signals when our recruitment post we just requested is returned back to us
- Arguments : type: ClubFinderRequestType

### `CLUB_FINDER_RECRUITS_UPDATED`
- Role : Signals when we recieve the recruits list
- Arguments : type: ClubFinderRequestType

## Types

### `ClubFinderApplicationUpdateType` (Enumeration)
- Valeurs : None=0, AcceptInvite=1, DeclineInvite=2, Cancel=3

### `ClubFinderClubPostingStatusFlags` (Enumeration)
- Valeurs : None=0, NeedsCacheUpdate=1, ForceDescriptionChange=2, ForceNameChange=3, UnderReview=4, Banned=5, FakePost=6, PendingDelete=7, PostDelisted=8

### `ClubFinderDisableReason` (Enumeration)
- Valeurs : Muted=0, Silenced=1, VeteranTrial=2

### `ClubFinderPostingReportType` (Enumeration)
- Valeurs : PostersName=0, ClubName=1, PostingDescription=2, ApplicantsName=3, JoinNote=4

### `ClubFinderRequestType` (Enumeration)
- Valeurs : None=0, Guild=1, Community=2, All=3

### `ClubFinderSettingFlags` (Enumeration)
- Valeurs : None=0, Dungeons=1, Raids=2, PvP=3, RP=4, Social=5, Small=6, Medium=7, Large=8, Tank=9, Healer=10, Damage=11, EnableListing=12, MaxLevelOnly=13, AutoAccept=14, FactionHorde=15, FactionAlliance=16, FactionNeutral=17, SortRelevance=18, SortMemberCount=19, SortNewest=20, LanguageReserved1=21, LanguageReserved2=22, LanguageReserved3=23, LanguageReserved4=24, LanguageReserved5=25

### `PlayerClubRequestStatus` (Enumeration)
- Valeurs : None=0, Pending=1, AutoApproved=2, Declined=3, Approved=4, Joined=5, JoinedAnother=6, Canceled=7

### `ClubFinderApplicantInfo` (Structure)
- Champs : clubFinderGUID: WOWGUID; playerGUID: WOWGUID; closed: number; name: string; message: string; level: number; classID: number; ilvl: number; specIds: table<number>; requestStatus: PlayerClubRequestStatus; lookupSuccess: bool; lastUpdatedTime: BigInteger; faction: number

### `ClubSettingsInfo` (Structure)
- Champs : playStyleDungeon: bool; playStyleRaids: bool; playStylePvp: bool; playStyleRP: bool; playStyleSocial: bool; roleTank: bool; roleHealer: bool; roleDps: bool; sizeSmall: bool; sizeMedium: bool; sizeLarge: bool; maxLevelOnly: bool; enableListing: bool; sortRelevance: bool; sortMembers: bool; sortNewest: bool; autoAccept: bool; crossFaction: bool

### `RecruitingClubInfo` (Structure)
- Champs : clubFinderGUID: WOWGUID; numActiveMembers: number; name: string; comment: string; guildLeader: string; isGuild: bool; emblemInfo: number; tabardInfo: GuildTabardInfo?; recruitingSpecIds: table<number>; recruitmentFlags: number; localeSet: bool; recruitmentLocale: number; minILvl: number; cached: number; cacheRequested: number; lastPosterGUID: WOWGUID; clubId: ClubId; lastUpdatedTime: BigInteger; isCrossFaction: bool; realmName: string?

