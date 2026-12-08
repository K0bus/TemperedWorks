---
title: Ref API - C_Club
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Club` (namespace `C_Club`) : 84 fonctions, 30 evenements, 24 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Club.AcceptInvitation(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.AddClubStreamChatChannel(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.AdvanceStreamViewMarker(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.AreMembersReady(clubId) -> membersReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities, Channels)
- Arguments : clubId: ClubId
- Retours : membersReady: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.AssignMemberRole(clubId, memberId, roleId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId; roleId: ClubRoleIdentifier
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.CanResolvePlayerLocationFromClubMessageData(clubId, streamId, epoch, position) -> canResolve`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : clubId: ClubId; streamId: ClubStreamId; epoch: BigUInteger; position: BigUInteger
- Retours : canResolve: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.ClearAutoAdvanceStreamViewMarker()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Restrictions : RequiresClubsInitialized

### `C_Club.ClearClubPresenceSubscription()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels, Communities)
- Restrictions : RequiresClubsInitialized

### `C_Club.CompareBattleNetDisplayName(clubId, lhsMemberId, rhsMemberId) -> comparison`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : clubId: ClubId; lhsMemberId: number; rhsMemberId: number
- Retours : comparison: number
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.CreateClub(name, shortName, description, clubType, avatarId, isCrossFaction)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CommunitiesSecure)
- Arguments : name: string; shortName: string?; description: string; clubType: ClubType; avatarId: number; isCrossFaction: bool?
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.CreateStream(clubId, name, subject, leadersAndModeratorsOnly)`
- Statut : **verifie en jeu : present**
- Role : Check the canCreateStream privilege.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; name: string; subject: string; leadersAndModeratorsOnly: bool
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.CreateTicket(clubId, allowedRedeemCount, duration, defaultStreamId, isCrossFaction)`
- Statut : **verifie en jeu : present**
- Role : Check canCreateTicket privilege.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; allowedRedeemCount: number?; duration: number?; defaultStreamId: ClubStreamId?; isCrossFaction: bool?
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DeclineInvitation(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DestroyClub(clubId)`
- Statut : **verifie en jeu : present**
- Role : Check the canDestroy privilege.
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : clubId: ClubId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DestroyMessage(clubId, streamId, messageId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DestroyStream(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Role : Check canDestroyStream privilege.
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DestroyTicket(clubId, ticketId)`
- Statut : **verifie en jeu : present**
- Role : Check canDestroyTicket privilege.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; ticketId: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.DoesAnyCommunityHaveUnreadMessages() -> hasUnreadMessages`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : hasUnreadMessages: bool
- Restrictions : RequiresClubsInitialized

### `C_Club.DoesCommunityHaveMembersOfTheOppositeFaction(clubId) -> hasMembersOfOppositeFaction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Retours : hasMembersOfOppositeFaction: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.EditClub(clubId, name, shortName, description, avatarId, broadcast, crossFaction)`
- Statut : **verifie en jeu : present**
- Role : nil arguments will not change existing club data
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; name: string?; shortName: string?; description: string?; avatarId: number?; broadcast: string?; crossFaction: bool?
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.EditMessage(clubId, streamId, messageId, message)`
- Statut : **verifie en jeu : present**
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier; message: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.EditStream(clubId, streamId, name, subject, leadersAndModeratorsOnly)`
- Statut : **verifie en jeu : present**
- Role : Check the canSetStreamName, canSetStreamSubject, canSetStreamAccess privileges. nil arguments will not change existing stream data.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId; name: string?; subject: string?; leadersAndModeratorsOnly: bool?
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.Flush()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Restrictions : RequiresClubsInitialized

### `C_Club.FocusCommunityStreams()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Restrictions : RequiresClubsInitialized

### `C_Club.FocusMembers(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels, Communities)
- Arguments : clubId: ClubId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.FocusStream(clubId, streamId) -> focused`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : focused: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetAssignableRoles(clubId, memberId) -> assignableRoles`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId
- Retours : assignableRoles: table<ClubRoleIdentifier>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetAvatarIdList(clubType) -> avatarIds`
- Statut : **verifie en jeu : present**
- Role : listen for AVATAR_LIST_UPDATED event. This can happen if we haven't downloaded the battle.net avatar list yet
- Usage dans l'UI Blizzard : 3 appels (Communities, CommunitiesSecure)
- Arguments : clubType: ClubType
- Retours : avatarIds: table<number>?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetClubCapacity() -> capacity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities, StaticPopup_Game)
- Retours : capacity: number
- Restrictions : RequiresClubsInitialized

### `C_Club.GetClubInfo(clubId) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 59 appels (Communities, Calendar, ChatFrameBase)
- Arguments : clubId: ClubId
- Retours : info: ClubInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetClubLimits(clubType) -> clubLimits`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubType: ClubType
- Retours : clubLimits: ClubLimits
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetClubMembers(clubId, streamId) -> members`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, FrameXMLUtil)
- Arguments : clubId: ClubId; streamId: ClubStreamId?
- Retours : members: table<ClubMemberOpaqueId>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetClubPrivileges(clubId) -> privilegeInfo`
- Statut : **verifie en jeu : present**
- Role : The privileges for the logged in user for this club
- Usage dans l'UI Blizzard : 7 appels (UnitPopupShared, Communities, FrameXMLUtil)
- Arguments : clubId: ClubId
- Retours : privilegeInfo: ClubPrivilegeInfo
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetClubStreamNotificationSettings(clubId) -> settings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Communities)
- Arguments : clubId: ClubId
- Retours : settings: table<ClubStreamNotificationSetting>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetCommunityNameResultText(result) -> errorCode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Communities, CommunitiesSecure)
- Arguments : result: ValidateNameResult
- Retours : errorCode: cstring?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetGuildClubId() -> guildClubId`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities, FrameXMLUtil)
- Retours : guildClubId: ClubId?
- Restrictions : RequiresClubsInitialized

### `C_Club.GetInfoFromLastCommunityChatLine() -> messageInfo, clubId, streamId, clubType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Retours : messageInfo: ClubMessageInfo; clubId: ClubId; streamId: ClubStreamId; clubType: ClubType
- Restrictions : MayReturnNothing, RequiresClubsInitialized, SecretInChatMessagingLockdown

### `C_Club.GetInvitationCandidates(filter, maxResults, cursorPosition, allowFullMatch, clubId) -> candidates`
- Statut : **verifie en jeu : present**
- Role : Returns a list of players that you can send a request to a Battle.net club. Returns an empty list for Character based clubs
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : filter: string?; maxResults: number?; cursorPosition: number?; allowFullMatch: bool?; clubId: ClubId
- Retours : candidates: table<ClubInvitationCandidateInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetInvitationInfo(clubId) -> invitation`
- Statut : **verifie en jeu : present**
- Role : Get info about a specific club the active player has been invited to.
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId
- Retours : invitation: ClubSelfInvitationInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetInvitationsForClub(clubId) -> invitations`
- Statut : **verifie en jeu : present**
- Role : Get the pending invitations for this club. Call RequestInvitationsForClub() to retrieve invitations from server.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Retours : invitations: table<ClubInvitationInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetInvitationsForSelf() -> invitations`
- Statut : **verifie en jeu : present**
- Role : These are the clubs the active player has been invited to.
- Usage dans l'UI Blizzard : 3 appels (MicroMenu, Communities)
- Retours : invitations: table<ClubSelfInvitationInfo>
- Restrictions : RequiresClubsInitialized

### `C_Club.GetLastTicketResponse(ticket) -> error, info, showError`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : ticket: string
- Retours : error: ClubErrorType; info: ClubInfo?; showError: bool
- Restrictions : HasRestrictions, MayReturnNothing, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetMemberInfo(clubId, memberId) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Communities, StaticPopup_Game, FrameXMLUtil)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId
- Retours : info: ClubMemberInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetMemberInfoForSelf(clubId) -> info`
- Statut : **verifie en jeu : present**
- Role : Info for the logged in user for this club
- Usage dans l'UI Blizzard : 11 appels (Communities)
- Arguments : clubId: ClubId
- Retours : info: ClubMemberInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetMessageInfo(clubId, streamId, messageId) -> message`
- Statut : **verifie en jeu : present**
- Role : Get info about a particular message.
- Usage dans l'UI Blizzard : 3 appels (Communities, UnitPopupShared)
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier
- Retours : message: ClubMessageInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetMessageRanges(clubId, streamId) -> ranges`
- Statut : **verifie en jeu : present**
- Role : Get the ranges of the messages currently downloaded.
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : ranges: table<ClubMessageRange>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetMessagesBefore(clubId, streamId, newest, count) -> messages`
- Statut : **verifie en jeu : present**
- Role : Get downloaded messages before (and including) the specified messageId limited by count. These are filtered by ignored players
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId; newest: ClubMessageIdentifier; count: number
- Retours : messages: table<ClubMessageInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetMessagesInRange(clubId, streamId, oldest, newest) -> messages`
- Statut : **verifie en jeu : present**
- Role : Get downloaded messages in the given range. These are filtered by ignored players
- Arguments : clubId: ClubId; streamId: ClubStreamId; oldest: ClubMessageIdentifier; newest: ClubMessageIdentifier
- Retours : messages: table<ClubMessageInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetStreamInfo(clubId, streamId) -> streamInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Communities, ChatFrameBase, StaticPopup_Game)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : streamInfo: ClubStreamInfo?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetStreamViewMarker(clubId, streamId) -> lastReadTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : lastReadTime: BigUInteger?
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.GetStreams(clubId) -> streams`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (Communities, FrameXMLUtil, UnitPopup)
- Arguments : clubId: ClubId
- Retours : streams: table<ClubStreamInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.GetSubscribedClubs() -> clubs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (Calendar, Communities, FrameXMLUtil)
- Retours : clubs: table<ClubInfo>
- Restrictions : RequiresClubsInitialized, SecretInChatMessagingLockdown

### `C_Club.GetTickets(clubId) -> tickets`
- Statut : **verifie en jeu : present**
- Role : Get the existing tickets for this club. Call RequestTickets() to retrieve tickets from server.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Retours : tickets: table<ClubTicketInfo>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.IsAccountMuted(clubId) -> accountMuted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId
- Retours : accountMuted: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.IsBeginningOfStream(clubId, streamId, messageId) -> isBeginningOfStream`
- Statut : **verifie en jeu : present**
- Role : Returns whether the given message is the first message in the stream, taking into account ignored messages
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier
- Retours : isBeginningOfStream: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.IsEnabled() -> clubsEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (MicroMenu, Game, UIPanels_Game)
- Retours : clubsEnabled: bool
- Restrictions : RequiresClubsInitialized

### `C_Club.IsRestricted() -> restrictionReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Game, MicroMenu)
- Retours : restrictionReason: ClubRestrictionReason
- Restrictions : RequiresClubsInitialized

### `C_Club.IsSubscribedToStream(clubId, streamId) -> subscribed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : subscribed: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.KickMember(clubId, memberId)`
- Statut : **verifie en jeu : present**
- Role : Check kickableRoleIds privilege.
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.LeaveClub(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : clubId: ClubId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.RedeemTicket(ticketId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CommunitiesSecure, Communities)
- Arguments : ticketId: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.RequestInvitationsForClub(clubId)`
- Statut : **verifie en jeu : present**
- Role : Request invitations for this club from server. Check canGetInvitation privilege.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.RequestMoreMessagesBefore(clubId, streamId, messageId, count) -> alreadyHasMessages`
- Statut : **verifie en jeu : present**
- Role : Call this when the user scrolls near the top of the message view, and more need to be displayed. The history will be downloaded backwards (newest to oldest).
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier?; count: number?
- Retours : alreadyHasMessages: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Club.RequestTicket(ticketId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : ticketId: string
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.RequestTickets(clubId)`
- Statut : **verifie en jeu : present**
- Role : Request tickets from server. Check canGetTicket privilege.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.RevokeInvitation(clubId, memberId)`
- Statut : **verifie en jeu : present**
- Role : Check canRevokeOwnInvitation or canRevokeOtherInvitation
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SendBattleTagFriendRequest(guildClubId, memberId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Arguments : guildClubId: ClubId; memberId: ClubMemberOpaqueId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SendCharacterInvitation(clubId, character)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : clubId: ClubId; character: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SendInvitation(clubId, memberId)`
- Statut : **verifie en jeu : present**
- Role : Check the canSendInvitation privilege.
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SendMessage(clubId, streamId, message)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId; message: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SendTitleFriendRequest(guildClubId, memberId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : guildClubId: ClubId; memberId: ClubMemberOpaqueId
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetAutoAdvanceStreamViewMarker(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Role : Only one stream can be set for auto-advance at a time. Focused streams will have their view times advanced automatically.
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetAvatarTexture(texture, avatarId, clubType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (Communities, CommunitiesSecure)
- Arguments : texture: SimpleTexture; avatarId: number; clubType: ClubType
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetClubMemberNote(clubId, memberId, note)`
- Statut : **verifie en jeu : present**
- Role : Check the canSetOwnMemberNote and canSetOtherMemberNote privileges.
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId; note: string
- Restrictions : HasRestrictions, RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetClubPresenceSubscription(clubId)`
- Statut : **verifie en jeu : present**
- Role : You can only be subscribed to 0 or 1 clubs for presence.  Subscribing to a new club automatically unsuscribes you to existing subscription.
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : clubId: ClubId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetClubStreamNotificationSettings(clubId, settings)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; settings: table<ClubStreamNotificationSetting>
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetCommunityID(communityID)`
- Statut : **verifie en jeu : present**
- Arguments : communityID: BigUInteger
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetFavorite(clubId, isFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; isFavorite: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.SetSocialQueueingEnabled(clubId, enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; enabled: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.ShouldAllowClubType(clubType) -> clubTypeIsAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CommunitiesSecure, Communities)
- Arguments : clubType: ClubType
- Retours : clubTypeIsAllowed: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.UnfocusAllStreams(unsubscribe)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : unsubscribe: bool
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.UnfocusMembers(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : clubId: ClubId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.UnfocusStream(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

### `C_Club.ValidateText(clubType, text, clubFieldType) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Communities, CommunitiesSecure)
- Arguments : clubType: ClubType; text: string; clubFieldType: ClubFieldType
- Retours : result: ValidateNameResult
- Restrictions : RequiresClubsInitialized, SecretArguments=AllowedWhenUntainted

## Evenements

### `AVATAR_LIST_UPDATED`
- Arguments : clubType: ClubType

### `CLUB_ADDED`
- Arguments : clubId: ClubId

### `CLUB_ERROR`
- Arguments : action: ClubActionType; error: ClubErrorType; clubType: ClubType

### `CLUB_INVITATION_ADDED_FOR_SELF`
- Arguments : invitation: ClubSelfInvitationInfo

### `CLUB_INVITATION_REMOVED_FOR_SELF`
- Arguments : invitationId: ClubInvitationId

### `CLUB_INVITATIONS_RECEIVED_FOR_CLUB`
- Arguments : clubId: ClubId

### `CLUB_MEMBER_ADDED`
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId

### `CLUB_MEMBER_PRESENCE_UPDATED`
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId; presence: ClubMemberPresence

### `CLUB_MEMBER_REMOVED`
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId

### `CLUB_MEMBER_ROLE_UPDATED`
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId; roleId: number

### `CLUB_MEMBER_UPDATED`
- Arguments : clubId: ClubId; memberId: ClubMemberOpaqueId

### `CLUB_MEMBERS_UPDATED`
- Arguments : clubId: ClubId
- Restrictions : UniqueEvent

### `CLUB_MESSAGE_ADDED`
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier

### `CLUB_MESSAGE_HISTORY_RECEIVED`
- Arguments : clubId: ClubId; streamId: ClubStreamId; downloadedRange: ClubMessageRange; contiguousRange: ClubMessageRange

### `CLUB_MESSAGE_UPDATED`
- Arguments : clubId: ClubId; streamId: ClubStreamId; messageId: ClubMessageIdentifier

### `CLUB_REMOVED`
- Arguments : clubId: ClubId

### `CLUB_REMOVED_MESSAGE`
- Arguments : clubName: string; clubRemovedReason: ClubRemovedReason

### `CLUB_SELF_MEMBER_ROLE_UPDATED`
- Arguments : clubId: ClubId; roleId: number

### `CLUB_STREAM_ADDED`
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : UniqueEvent

### `CLUB_STREAM_REMOVED`
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : UniqueEvent

### `CLUB_STREAM_SUBSCRIBED`
- Arguments : clubId: ClubId; streamId: ClubStreamId

### `CLUB_STREAM_UNSUBSCRIBED`
- Arguments : clubId: ClubId; streamId: ClubStreamId

### `CLUB_STREAM_UPDATED`
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : UniqueEvent

### `CLUB_STREAMS_LOADED`
- Arguments : clubId: ClubId

### `CLUB_TICKET_CREATED`
- Arguments : clubId: ClubId; ticketInfo: ClubTicketInfo

### `CLUB_TICKET_RECEIVED`
- Arguments : ticket: string

### `CLUB_TICKETS_RECEIVED`
- Arguments : clubId: ClubId

### `CLUB_UPDATED`
- Arguments : clubId: ClubId

### `INITIAL_CLUBS_LOADED`
- Arguments : aucun documente

### `STREAM_VIEW_MARKER_UPDATED`
- Arguments : clubId: ClubId; streamId: ClubStreamId; lastReadTime: BigUInteger?
- Restrictions : UniqueEvent

## Types

### `ClubActionType` (Enumeration)
- Valeurs : ErrorClubActionSubscribe=0, ErrorClubActionCreate=1, ErrorClubActionEdit=2, ErrorClubActionDestroy=3, ErrorClubActionLeave=4, ErrorClubActionCreateTicket=5, ErrorClubActionDestroyTicket=6, ErrorClubActionRedeemTicket=7, ErrorClubActionGetTicket=8, ErrorClubActionGetTickets=9, ErrorClubActionGetBans=10, ErrorClubActionGetInvitations=11, ErrorClubActionRevokeInvitation=12, ErrorClubActionAcceptInvitation=13, ErrorClubActionDeclineInvitation=14, ErrorClubActionCreateStream=15, ErrorClubActionEditStream=16, ErrorClubActionDestroyStream=17, ErrorClubActionInviteMember=18, ErrorClubActionEditMember=19, ErrorClubActionEditMemberNote=20, ErrorClubActionKickMember=21, ErrorClubActionAddBan=22, ErrorClubActionRemoveBan=23, ErrorClubActionCreateMessage=24, ErrorClubActionEditMessage=25, ErrorClubActionDestroyMessage=26

### `ClubErrorType` (Enumeration)
- Valeurs : ErrorCommunitiesNone=0, ErrorCommunitiesUnknown=1, ErrorCommunitiesNeutralFaction=2, ErrorCommunitiesUnknownRealm=3, ErrorCommunitiesBadTarget=4, ErrorCommunitiesWrongFaction=5, ErrorCommunitiesRestricted=6, ErrorCommunitiesIgnored=7, ErrorCommunitiesGuild=8, ErrorCommunitiesWrongRegion=9, ErrorCommunitiesUnknownTicket=10, ErrorCommunitiesMissingShortName=11, ErrorCommunitiesProfanity=12, ErrorCommunitiesTrial=13, ErrorCommunitiesVeteranTrial=14, ErrorCommunitiesChatMute=15, ErrorClubFull=16, ErrorClubNoClub=17, ErrorClubNotMember=18, ErrorClubAlreadyMember=19, ErrorClubNoSuchMember=20, ErrorClubNoSuchInvitation=21, ErrorClubInvitationAlreadyExists=22, ErrorClubInvalidRoleID=23, ErrorClubInsufficientPrivileges=24, ErrorClubTooManyClubsJoined=25, ErrorClubVoiceFull=26, ErrorClubStreamNoStream=27, ErrorClubStreamInvalidName=28, ErrorClubStreamCountAtMin=29, ErrorClubStreamCountAtMax=30, ErrorClubMemberHasRequiredRole=31, ErrorClubSentInvitationCountAtMax=32, ErrorClubReceivedInvitationCountAtMax=33, ErrorClubTargetIsBanned=34, ErrorClubBanAlreadyExists=35, ErrorClubBanCountAtMax=36, ErrorClubTicketCountAtMax=37, ErrorClubTicketNoSuchTicket=38, ErrorClubTicketHasConsumedAllowedRedeemCount=39, ErrorClubDoesntAllowCrossFaction=40, ErrorClubEditHasCrossFactionMembers=41

### `ClubFieldType` (Enumeration)
- Valeurs : ClubName=0, ClubShortName=1, ClubDescription=2, ClubBroadcast=3, ClubStreamName=4, ClubStreamSubject=5, NumTypes=6

### `ClubInvitationCandidateStatus` (Enumeration)
- Valeurs : Available=0, InvitePending=1, AlreadyMember=2

### `ClubMemberPresence` (Enumeration)
- Valeurs : Unknown=0, Online=1, OnlineMobile=2, Offline=3, Away=4, Busy=5

### `ClubRemovedReason` (Enumeration)
- Valeurs : None=0, Banned=1, Removed=2, ClubDestroyed=3

### `ClubRestrictionReason` (Enumeration)
- Valeurs : None=0, Unavailable=1

### `ClubStreamNotificationFilter` (Enumeration)
- Valeurs : None=0, Mention=1, All=2

### `ClubStreamType` (Enumeration)
- Valeurs : General=0, Guild=1, Officer=2, Discord=3, Other=4

### `ClubType` (Enumeration)
- Valeurs : BattleNet=0, Character=1, Guild=2, Other=3

### `ClubInfo` (Structure)
- Champs : clubId: ClubId; name: string; shortName: string?; description: string; broadcast: string; clubType: ClubType; avatarId: number; memberCount: number?; favoriteTimeStamp: BigUInteger?; joinTime: BigUInteger?; socialQueueingEnabled: bool?; crossFaction: bool?

### `ClubInvitationCandidateInfo` (Structure)
- Champs : memberId: ClubMemberOpaqueId; name: string; priority: luaIndex; status: ClubInvitationCandidateStatus

### `ClubInvitationInfo` (Structure)
- Champs : invitationId: ClubInvitationId; isMyInvitation: bool; invitee: ClubMemberInfo

### `ClubLimits` (Structure)
- Champs : maximumNumberOfStreams: number

### `ClubMemberInfo` (Structure)
- Champs : isSelf: bool; memberId: ClubMemberOpaqueId; name: string?; role: ClubRoleIdentifier?; presence: ClubMemberPresence; clubType: ClubType?; guid: WOWGUID?; bnetAccountId: number?; memberNote: string?; officerNote: string?; classID: number?; race: number?; level: number?; zone: string?; achievementPoints: number?; profession1ID: number?; profession1Rank: number?; profession1Name: string?; profession2ID: number?; profession2Rank: number?; profession2Name: string?; lastOnlineYear: number?; lastOnlineMonth: number?; lastOnlineDay: number?; lastOnlineHour: number?; guildRank: string?; guildRankOrder: luaIndex?; isRemoteChat: bool?; overallDungeonScore: number?; faction: PvPFaction?; timerunningSeasonID: number?; discordInfo: DiscordChatInfo?

### `ClubMessageIdentifier` (Structure)
- Champs : epoch: BigUInteger; position: BigUInteger

### `ClubMessageInfo` (Structure)
- Champs : messageId: ClubMessageIdentifier; content: kstringClubMessage; author: ClubMemberInfo; destroyer: ClubMemberInfo?; destroyed: bool; edited: bool

### `ClubMessageRange` (Structure)
- Champs : oldestMessageId: ClubMessageIdentifier; newestMessageId: ClubMessageIdentifier

### `ClubPrivilegeInfo` (Structure)
- Champs : canDestroy: bool; canSetAttribute: bool; canSetName: bool; canSetDescription: bool; canSetAvatar: bool; canSetBroadcast: bool; canSetPrivacyLevel: bool; canSetOwnMemberAttribute: bool; canSetOtherMemberAttribute: bool; canSetOwnMemberNote: bool; canSetOtherMemberNote: bool; canSetOwnVoiceState: bool; canSetOwnPresenceLevel: bool; canUseVoice: bool; canVoiceMuteMemberForAll: bool; canGetInvitation: bool; canSendInvitation: bool; canSendGuestInvitation: bool; canRevokeOwnInvitation: bool; canRevokeOtherInvitation: bool; canGetBan: bool; canGetSuggestion: bool; canSuggestMember: bool; canGetTicket: bool; canCreateTicket: bool; canDestroyTicket: bool; canAddBan: bool; canRemoveBan: bool; canCreateStream: bool; canDestroyStream: bool; canSetStreamPosition: bool; canSetStreamAttribute: bool; canSetStreamName: bool; canSetStreamSubject: bool; canSetStreamAccess: bool; canSetStreamVoiceLevel: bool; canCreateMessage: bool; canDestroyOwnMessage: bool; canDestroyOtherMessage: bool; canEditOwnMessage: bool; canPinMessage: bool; kickableRoleIds: table<number>

### `ClubRoleInfo` (Structure)
- Champs : roleId: number; name: string; required: bool; unique: bool

### `ClubSelfInvitationInfo` (Structure)
- Champs : invitationId: ClubInvitationId; club: ClubInfo; inviter: ClubMemberInfo; leaders: table<ClubMemberInfo>

### `ClubStreamInfo` (Structure)
- Champs : streamId: ClubStreamId; name: string; subject: string; leadersAndModeratorsOnly: bool; streamType: ClubStreamType; creationTime: BigUInteger

### `ClubStreamNotificationSetting` (Structure)
- Champs : streamId: ClubStreamId; filter: ClubStreamNotificationFilter

### `ClubTicketInfo` (Structure)
- Champs : ticketId: string; allowedRedeemCount: number; currentRedeemCount: number; creationTime: BigUInteger; expirationTime: BigUInteger; defaultStreamId: ClubStreamId?; creator: ClubMemberInfo

