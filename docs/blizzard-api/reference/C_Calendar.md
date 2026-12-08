---
title: Ref API - C_Calendar
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Calendar` (namespace `C_Calendar`) : 90 fonctions, 13 evenements, 12 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Calendar.AddEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Restrictions : HasRestrictions

### `C_Calendar.AreNamesReady() -> ready`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Retours : ready: bool

### `C_Calendar.CanAddEvent() -> canAddEvent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : canAddEvent: bool

### `C_Calendar.CanSendInvite() -> canSendInvite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Retours : canSendInvite: bool

### `C_Calendar.CloseEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)

### `C_Calendar.ContextMenuEventCanComplain(offsetMonths, monthDay, eventIndex) -> canComplain`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex
- Retours : canComplain: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.ContextMenuEventCanEdit(offsetMonths, monthDay, eventIndex) -> canEdit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex
- Retours : canEdit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.ContextMenuEventCanRemove(offsetMonths, monthDay, eventIndex) -> canRemove`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex
- Retours : canRemove: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.ContextMenuEventClipboard() -> exists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : exists: bool

### `C_Calendar.ContextMenuEventCopy()`
- Statut : **verifie en jeu : present**

### `C_Calendar.ContextMenuEventGetCalendarType() -> calendarType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : calendarType: string?

### `C_Calendar.ContextMenuEventPaste(offsetMonths, monthDay)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.ContextMenuEventRemove()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuEventSignUp()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuGetEventIndex() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : info: CalendarEventIndexInfo
- Restrictions : MayReturnNothing

### `C_Calendar.ContextMenuInviteAvailable()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuInviteDecline()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuInviteRemove()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuInviteTentative()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.ContextMenuSelectEvent(offsetMonths, monthDay, eventIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.CreateCommunitySignUpEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.CreateGuildAnnouncementEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.CreateGuildSignUpEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.CreatePlayerEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventAvailable()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventCanEdit() -> canEdit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Calendar)
- Retours : canEdit: bool

### `C_Calendar.EventClearAutoApprove()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventClearLocked()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventClearModerator(inviteIndex)`
- Statut : **verifie en jeu : present**
- Arguments : inviteIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventDecline()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventGetCalendarType() -> calendarType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Retours : calendarType: string?

### `C_Calendar.EventGetClubId() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Retours : info: ClubId?

### `C_Calendar.EventGetInvite(eventIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Calendar)
- Arguments : eventIndex: luaIndex
- Retours : info: CalendarEventInviteInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Calendar.EventGetInviteResponseTime(eventIndex) -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : eventIndex: luaIndex
- Retours : time: CalendarTime
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Calendar.EventGetInviteSortCriterion() -> criterion, reverse`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Retours : criterion: string; reverse: bool

### `C_Calendar.EventGetSelectedInvite() -> inviteIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : inviteIndex: luaIndex?

### `C_Calendar.EventGetStatusOptions(eventIndex) -> options`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : eventIndex: luaIndex
- Retours : options: table<CalendarEventStatusOption>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventGetTextures(eventType) -> textures`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : eventType: CalendarEventType
- Retours : textures: table<CalendarEventTextureInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventGetTypes() -> types`
- Statut : **verifie en jeu : present**
- Retours : types: table<string>

### `C_Calendar.EventGetTypesDisplayOrdered() -> infos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : infos: table<CalendarEventTypeDisplayInfo>

### `C_Calendar.EventHasPendingInvite() -> hasPendingInvite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : hasPendingInvite: bool

### `C_Calendar.EventHaveSettingsChanged() -> haveSettingsChanged`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : haveSettingsChanged: bool

### `C_Calendar.EventInvite(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventRemoveInvite(inviteIndex)`
- Statut : **verifie en jeu : present**
- Arguments : inviteIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventRemoveInviteByGuid(guid)`
- Statut : **verifie en jeu : present**
- Arguments : guid: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSelectInvite(inviteIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : inviteIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetAutoApprove()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventSetClubId(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Arguments : clubId: ClubId?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetDate(month, monthDay, year)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : month: luaIndex; monthDay: luaIndex; year: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetDescription(description)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : description: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetInviteStatus(eventIndex, status)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : eventIndex: luaIndex; status: CalendarStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetLocked()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventSetModerator(inviteIndex)`
- Statut : **verifie en jeu : present**
- Arguments : inviteIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetTextureID(textureIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : textureIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetTime(hour, minute)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : hour: number; minute: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetTitle(title)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Arguments : title: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSetType(typeIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Arguments : typeIndex: CalendarEventType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventSignUp()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.EventSortInvites(criterion, reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : criterion: cstring; reverse: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.EventTentative()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.GetClubCalendarEvents(clubId, startTime, endTime) -> events`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities)
- Arguments : clubId: ClubId; startTime: CalendarTime; endTime: CalendarTime
- Retours : events: table<CalendarDayEvent>
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Calendar.GetDayEvent(monthOffset, monthDay, index) -> event`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Calendar, UIPanels_Game)
- Arguments : monthOffset: number; monthDay: luaIndex; index: luaIndex
- Retours : event: CalendarDayEvent
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_Calendar.GetDefaultGuildFilter() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Retours : info: CalendarGuildFilterInfo

### `C_Calendar.GetEventIndex() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Calendar)
- Retours : info: CalendarEventIndexInfo
- Restrictions : MayReturnNothing

### `C_Calendar.GetEventIndexInfo(eventID, monthOffset, monthDay) -> eventIndexInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : eventID: CalendarEventID; monthOffset: number?; monthDay: number?
- Retours : eventIndexInfo: CalendarEventIndexInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetEventInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Retours : info: CalendarEventInfo
- Restrictions : MayReturnNothing

### `C_Calendar.GetFirstPendingInvite(offsetMonths, monthDay) -> firstPendingInvite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex
- Retours : firstPendingInvite: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetGuildEventInfo(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : index: luaIndex
- Retours : info: CalendarGuildEventInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetGuildEventSelectionInfo(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : index: luaIndex
- Retours : info: CalendarEventIndexInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetHolidayInfo(monthOffset, monthDay, index) -> event`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : monthOffset: number; monthDay: luaIndex; index: luaIndex
- Retours : event: CalendarHolidayInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetMaxCreateDate() -> maxCreateDate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Retours : maxCreateDate: CalendarTime

### `C_Calendar.GetMinDate() -> minDate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : minDate: CalendarTime

### `C_Calendar.GetMonthInfo(offsetMonths) -> monthInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Calendar)
- Arguments : offsetMonths: number = 0
- Retours : monthInfo: CalendarMonthInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetNextClubId() -> clubId`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : clubId: ClubId?

### `C_Calendar.GetNumDayEvents(offsetMonths, monthDay) -> numDayEvents`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex
- Retours : numDayEvents: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.GetNumGuildEvents() -> numGuildEvents`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : numGuildEvents: number

### `C_Calendar.GetNumInvites() -> num`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Calendar)
- Retours : num: number

### `C_Calendar.GetNumPendingInvites() -> num`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)
- Retours : num: number

### `C_Calendar.GetRaidInfo(offsetMonths, monthDay, eventIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex
- Retours : info: CalendarRaidInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Calendar.IsActionPending() -> actionPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Retours : actionPending: bool

### `C_Calendar.IsEventOpen() -> isOpen`
- Statut : **verifie en jeu : present**
- Retours : isOpen: bool

### `C_Calendar.MassInviteCommunity(clubId, minLevel, maxLevel, maxRankOrder)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : clubId: ClubId; minLevel: number; maxLevel: number; maxRankOrder: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.MassInviteGuild(minLevel, maxLevel, maxRankOrder)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Arguments : minLevel: number; maxLevel: number; maxRankOrder: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.OpenCalendar()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities, Calendar)

### `C_Calendar.OpenEvent(offsetMonths, monthDay, index) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Calendar, UIPanels_Game)
- Arguments : offsetMonths: number; monthDay: luaIndex; index: luaIndex
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.RemoveEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)

### `C_Calendar.SetAbsMonth(month, year)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : month: luaIndex; year: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.SetMonth(offsetMonths)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Calendar)
- Arguments : offsetMonths: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.SetNextClubId(clubId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Communities, Calendar)
- Arguments : clubId: ClubId?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Calendar.UpdateEvent()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Calendar)
- Restrictions : HasRestrictions

## Evenements

### `CALENDAR_ACTION_PENDING`
- Arguments : pending: bool

### `CALENDAR_CLOSE_EVENT`
- Arguments : aucun documente

### `CALENDAR_EVENT_ALARM`
- Arguments : title: cstring; hour: number; minute: number

### `CALENDAR_NEW_EVENT`
- Arguments : isCopy: bool

### `CALENDAR_OPEN_EVENT`
- Arguments : calendarType: cstring

### `CALENDAR_UPDATE_ERROR`
- Arguments : errorReason: cstring

### `CALENDAR_UPDATE_ERROR_WITH_COUNT`
- Arguments : errorReason: cstring; count: number

### `CALENDAR_UPDATE_ERROR_WITH_PLAYER_NAME`
- Arguments : errorReason: cstring; playerName: cstring

### `CALENDAR_UPDATE_EVENT`
- Arguments : aucun documente

### `CALENDAR_UPDATE_EVENT_LIST`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `CALENDAR_UPDATE_GUILD_EVENTS`
- Arguments : aucun documente

### `CALENDAR_UPDATE_INVITE_LIST`
- Arguments : hasCompleteList: bool?

### `CALENDAR_UPDATE_PENDING_INVITES`
- Arguments : aucun documente

## Types

### `CalendarDayEvent` (Structure)
- Champs : eventID: CalendarEventID; title: string; isCustomTitle: bool; startTime: CalendarTime; endTime: CalendarTime; calendarType: cstring; sequenceType: cstring; eventType: CalendarEventType; iconTexture: fileID?; modStatus: cstring; inviteStatus: CalendarStatus; invitedBy: string; difficulty: number; inviteType: CalendarInviteType; sequenceIndex: luaIndex; numSequenceDays: number; difficultyName: cstring; dontDisplayBanner: bool; dontDisplayEnd: bool; clubID: ClubId; isLocked: bool

### `CalendarEventIndexInfo` (Structure)
- Champs : offsetMonths: number; monthDay: luaIndex; eventIndex: luaIndex

### `CalendarEventInfo` (Structure)
- Champs : title: string; description: string; creator: string?; eventType: CalendarEventType; repeatOption: CalendarEventRepeatOptions; maxSize: number; textureIndex: luaIndex?; time: CalendarTime; lockoutTime: CalendarTime; isLocked: bool; isAutoApprove: bool; hasPendingInvite: bool; inviteStatus: CalendarStatus?; inviteType: CalendarInviteType?; calendarType: string; communityName: string?

### `CalendarEventInviteInfo` (Structure)
- Champs : name: string?; level: number; className: string?; classFilename: string?; inviteStatus: CalendarStatus?; modStatus: string?; inviteIsMine: bool; type: CalendarInviteType; notes: string; classID: number?; guid: WOWGUID

### `CalendarEventStatusOption` (Structure)
- Champs : status: CalendarStatus; statusString: string

### `CalendarEventTextureInfo` (Structure)
- Champs : title: string; iconTexture: fileID; expansionLevel: number; difficultyId: number?; mapId: number?; isLfr: bool?

### `CalendarEventTypeDisplayInfo` (Structure)
- Champs : displayString: string; eventType: CalendarEventType

### `CalendarGuildEventInfo` (Structure)
- Champs : eventID: CalendarEventID; year: number; month: luaIndex; monthDay: luaIndex; weekday: luaIndex; hour: number; minute: number; eventType: CalendarEventType; title: string; calendarType: string; texture: fileID; inviteStatus: CalendarStatus; clubID: ClubId

### `CalendarGuildFilterInfo` (Structure)
- Champs : minLevel: number; maxLevel: number; rank: number

### `CalendarHolidayInfo` (Structure)
- Champs : name: cstring; description: cstring; texture: fileID; startTime: CalendarTime?; endTime: CalendarTime?

### `CalendarMonthInfo` (Structure)
- Champs : month: luaIndex; year: number; numDays: number; firstWeekday: luaIndex

### `CalendarRaidInfo` (Structure)
- Champs : name: string; calendarType: string; raidID: number; time: CalendarTime; difficulty: number; difficultyName: string?

