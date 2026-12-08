---
title: Ref API - C_ChatInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ChatInfo` (namespace `C_ChatInfo`) : 45 fonctions, 102 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ChatInfo.AreOutgoingAddonChatMessagesRestricted() -> isRestricted`
- Statut : **verifie en jeu : present**
- Role : Returns false if addons are allowed to send outgoing chat messages. This is controlled on a realm-by-realm basis (tournament realms allow it), and the ability for addons to receive comms is controlled separately.
- Usage dans l'UI Blizzard : 1 appels (Game)
- Retours : isRestricted: bool

### `C_ChatInfo.CanPlayerSpeakLanguage(languageId) -> canSpeakLanguage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : languageId: number
- Retours : canSpeakLanguage: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.CancelEmote()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (DeprecatedChatInfo, WorldMap, MailFrame)

### `C_ChatInfo.DropCautionaryChatMessage(confirmNumber)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : confirmNumber: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelInfoFromIdentifier(channelIdentifier) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ChatFrame, ChatFrameBase)
- Arguments : channelIdentifier: cstring
- Retours : info: ChatChannelInfo?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelRosterInfo(channelIndex, rosterIndex) -> name, owner, moderator, guid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : channelIndex: luaIndex; rosterIndex: luaIndex
- Retours : name: string; owner: bool; moderator: bool; guid: WOWGUID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelRuleset(channelIndex) -> ruleset`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Channels, ChatFrameBase, ChatFrame)
- Arguments : channelIndex: luaIndex
- Retours : ruleset: ChatChannelRuleset
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelRulesetForChannelID(channelID) -> ruleset`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase)
- Arguments : channelID: number
- Retours : ruleset: ChatChannelRuleset
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelShortcut(channelIndex) -> shortcut`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : channelIndex: luaIndex
- Retours : shortcut: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChannelShortcutForChannelID(channelID) -> shortcut`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Arguments : channelID: number
- Retours : shortcut: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetChatLineSenderGUID(chatLine) -> guid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : chatLine: number
- Retours : guid: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_ChatInfo.GetChatLineSenderName(chatLine) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : chatLine: number
- Retours : name: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_ChatInfo.GetChatLineText(chatLine) -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, ChatFrameBase)
- Arguments : chatLine: number
- Retours : text: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_ChatInfo.GetChatTypeName(typeID) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : typeID: number
- Retours : name: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetClubStreamIDs(clubID) -> ids`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : clubID: ClubId
- Retours : ids: table<ClubStreamId>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetColorForChatType(chatType) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PrivateAurasUI, ChatFrameBase)
- Arguments : chatType: cstring
- Retours : color: colorRGB?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.GetGeneralChannelID() -> channelID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Retours : channelID: number

### `C_ChatInfo.GetGeneralChannelLocalID() -> localID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Retours : localID: number?

### `C_ChatInfo.GetMentorChannelID() -> channelID`
- Statut : **verifie en jeu : present**
- Retours : channelID: number

### `C_ChatInfo.GetNumActiveChannels() -> numChannels`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Retours : numChannels: number

### `C_ChatInfo.GetNumReservedChatWindows() -> numReserved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Retours : numReserved: number

### `C_ChatInfo.GetRegisteredAddonMessagePrefixes() -> registeredPrefixes`
- Statut : **verifie en jeu : present**
- Retours : registeredPrefixes: table<cstring>

### `C_ChatInfo.InChatMessagingLockdown() -> isRestricted`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns true if API security restrictions regarding chat messaging are in effect.
- Retours : isRestricted: bool

### `C_ChatInfo.IsAddonMessagePrefixRegistered(prefix) -> isRegistered`
- Statut : **verifie en jeu : present**
- Arguments : prefix: cstring
- Retours : isRegistered: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsChannelRegional(channelIndex) -> isRegional`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame, Channels)
- Arguments : channelIndex: luaIndex
- Retours : isRegional: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsChannelRegionalForChannelID(channelID) -> isRegional`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : channelID: number
- Retours : isRegional: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsChatLineCensored(chatLine) -> isCensored`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame, ChatFrameBase)
- Arguments : chatLine: number
- Retours : isCensored: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsLoggingChat() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `C_ChatInfo.IsLoggingCombat() -> enabled, advanced`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool; advanced: bool

### `C_ChatInfo.IsPartyChannelType(channelType) -> isPartyChannelType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Channels, ChatFrame)
- Arguments : channelType: ChatChannelType
- Retours : isPartyChannelType: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsRegionalServiceAvailable() -> available`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame, Channels)
- Retours : available: bool

### `C_ChatInfo.IsTimerunningPlayer(playerGUID) -> isTimerunning`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : playerGUID: WOWGUID
- Retours : isTimerunning: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ChatInfo.IsValidChatLine(chatLine) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Arguments : chatLine: number?
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.IsValidCombatFilterName(name) -> isApproved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : name: cstring
- Retours : isApproved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.PerformEmote(emoteName, targetName, suppressMoveError) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Gamepad, ChatFrameBase, WorldMap)
- Arguments : emoteName: cstring; targetName: cstring?; suppressMoveError: bool = False
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.RegisterAddonMessagePrefix(prefix) -> result`
- Statut : **verifie en jeu : present**
- Role : Registers interest in addon messages with this prefix, cannot be an empty string.
- Arguments : prefix: cstring
- Retours : result: RegisterAddonMessagePrefixResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.ReplaceIconAndGroupExpressions(input, noIconReplacement, noGroupReplacement) -> output`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RaidWarning, ChatFrame, ChatFrameBase)
- Arguments : input: string; noIconReplacement: bool?; noGroupReplacement: bool?
- Retours : output: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ChatInfo.RequestCanLocalWhisperTarget(whisperTarget)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders, Professions)
- Arguments : whisperTarget: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.ResetDefaultZoneChannels()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)

### `C_ChatInfo.SendAddonMessage(prefix, message, chatType, target) -> result`
- Statut : **verifie en jeu : present**
- Role : Sends a text payload to other clients specified by chatChannel and target which are registered to listen for prefix.
- Arguments : prefix: cstring; message: cstring; chatType: cstring?; target: cstring?
- Retours : result: SendAddonMessageResult
- Restrictions : SecretArguments=NotAllowed

### `C_ChatInfo.SendAddonMessageLogged(prefix, message, chatType, target) -> result`
- Statut : **verifie en jeu : present**
- Role : Sends a text payload to other clients specified by chatChannel and target which are registered to listen for prefix. Intended for plain text payloads; logged and throttled.
- Arguments : prefix: cstring; message: cstring; chatType: cstring?; target: cstring?
- Retours : result: SendAddonMessageResult?
- Restrictions : SecretArguments=NotAllowed

### `C_ChatInfo.SendCautionaryChatMessage(confirmNumber)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : confirmNumber: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.SendChatMessage(message, chatType, languageID, target)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (ChatFrameBase, DeprecatedChatInfo, Gamepad)
- Arguments : message: cstring; chatType: SendChatMessageType?; languageID: number?; target: cstring?
- Restrictions : HasRestrictions, RestrictedForMacroChatMessages, SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.SwapChatChannelsByChannelIndex(firstChannelIndex, secondChannelIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : firstChannelIndex: luaIndex; secondChannelIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChatInfo.UncensorChatLine(chatLine)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : chatLine: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ALTERNATIVE_DEFAULT_LANGUAGE_CHANGED`
- Arguments : aucun documente

### `BN_CHAT_MSG_ADDON`
- Arguments : prefix: cstring; text: cstring; channel: cstring; senderID: number

### `CAN_LOCAL_WHISPER_TARGET_RESPONSE`
- Arguments : whisperTarget: WOWGUID; status: ChatWhisperTargetStatus
- Restrictions : UniqueEvent

### `CAN_PLAYER_SPEAK_LANGUAGE_CHANGED`
- Arguments : languageId: number; canSpeakLanguage: bool
- Restrictions : UniqueEvent

### `CAUTIONARY_CHANNEL_MESSAGE`
- Arguments : confirmNumber: number

### `CAUTIONARY_CHAT_MESSAGE`
- Arguments : chatLineID: number; confirmNumber: number

### `CHANNEL_COUNT_UPDATE`
- Arguments : displayIndex: number; count: number

### `CHANNEL_FLAGS_UPDATED`
- Arguments : displayIndex: number

### `CHANNEL_INVITE_REQUEST`
- Arguments : channelID: cstring; name: cstring

### `CHANNEL_LEFT`
- Arguments : chatChannelID: number; name: cstring

### `CHANNEL_PASSWORD_REQUEST`
- Arguments : channelID: cstring

### `CHANNEL_ROSTER_UPDATE`
- Arguments : displayIndex: number; count: number

### `CHANNEL_UI_UPDATE`
- Arguments : aucun documente

### `CHAT_COMBAT_MSG_ARENA_POINTS_GAIN`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_LOGGING_CHANGED`
- Arguments : whichLog: number; isEnabled: bool

### `CHAT_MSG_ACHIEVEMENT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_ADDON`
- Arguments : prefix: cstring; text: cstring; channel: cstring; sender: cstring; target: cstring; zoneChannelID: number; localID: number; name: cstring; instanceID: number

### `CHAT_MSG_ADDON_LOGGED`
- Arguments : prefix: cstring; text: cstring; channel: cstring; sender: cstring; target: cstring; zoneChannelID: number; localID: number; name: cstring; instanceID: number

### `CHAT_MSG_AFK`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BG_SYSTEM_ALLIANCE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_BG_SYSTEM_HORDE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_BG_SYSTEM_NEUTRAL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_BN`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_INLINE_TOAST_ALERT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_INLINE_TOAST_BROADCAST`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_INLINE_TOAST_BROADCAST_INFORM`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_INLINE_TOAST_CONVERSATION`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_WHISPER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_WHISPER_INFORM`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_BN_WHISPER_PLAYER_OFFLINE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL_JOIN`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL_LEAVE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL_LEAVE_PREVENTED`
- Arguments : channelName: cstring

### `CHAT_MSG_CHANNEL_LIST`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL_NOTICE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CHANNEL_NOTICE_USER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_COLLECTED_APPEARANCE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_COMBAT_FACTION_CHANGE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_COMBAT_HONOR_GAIN`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_COMBAT_MISC_INFO`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_COMBAT_XP_GAIN`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_COMMUNITIES_CHANNEL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_CURRENCY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_DND`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_EMOTE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_FILTERED`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_GUILD`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_GUILD_ACHIEVEMENT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_GUILD_DISCORD`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_GUILD_ITEM_LOOTED`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_IGNORED`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_INSTANCE_CHAT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_INSTANCE_CHAT_LEADER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_LOOT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_MONEY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_MONSTER_EMOTE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_MONSTER_PARTY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_MONSTER_SAY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_MONSTER_WHISPER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_MONSTER_YELL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_OFFICER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_OPENING`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_PARTY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_PARTY_LEADER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_PET_BATTLE_COMBAT_LOG`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_PET_BATTLE_INFO`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_PET_INFO`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_PING`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RAID`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RAID_BOSS_EMOTE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RAID_BOSS_WHISPER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RAID_LEADER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RAID_WARNING`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_RESTRICTED`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `CHAT_MSG_SAY`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_SKILL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_SYSTEM`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_TARGETICONS`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_TEXT_EMOTE`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_TRADESKILLS`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_VOICE_TEXT`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_WHISPER`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_WHISPER_INFORM`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_MSG_YELL`
- Arguments : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo
- Restrictions : SecretInChatMessagingLockdown

### `CHAT_REGIONAL_SEND_FAILED`
- Arguments : aucun documente

### `CHAT_REGIONAL_STATUS_CHANGED`
- Arguments : isServiceAvailable: bool

### `CHAT_SERVER_DISCONNECTED`
- Arguments : isInitialMessage: bool?

### `CHAT_SERVER_RECONNECTED`
- Arguments : aucun documente

### `CLEAR_BOSS_EMOTES`
- Arguments : aucun documente

### `DAILY_RESET_INSTANCE_WELCOME`
- Arguments : mapname: cstring; timeLeft: number

### `INSTANCE_RESET_WARNING`
- Arguments : warningMessage: cstring; timeLeft: number

### `LANGUAGE_LIST_CHANGED`
- Arguments : aucun documente

### `NOTIFY_CHAT_SUPPRESSED`
- Arguments : aucun documente

### `QUEST_BOSS_EMOTE`
- Arguments : text: cstring; playerName: cstring; displayTime: number; enableBossEmoteWarningSound: bool

### `RAID_BOSS_EMOTE`
- Arguments : text: cstring; playerName: cstring; displayTime: number; enableBossEmoteWarningSound: bool

### `RAID_BOSS_WHISPER`
- Arguments : text: cstring; playerName: cstring; displayTime: number; enableBossEmoteWarningSound: bool

### `RAID_INSTANCE_WELCOME`
- Arguments : mapname: cstring; timeLeft: number; locked: number; extended: number

### `UPDATE_CHAT_COLOR`
- Arguments : name: cstring; r: number; g: number; b: number

### `UPDATE_CHAT_COLOR_NAME_BY_CLASS`
- Arguments : name: cstring; colorNameByClass: bool

### `UPDATE_CHAT_WINDOWS`
- Arguments : aucun documente

### `UPDATE_FLOATING_CHAT_WINDOWS`
- Arguments : aucun documente

## Types

### `ChatMessageEventParams` (Structure)
- Champs : text: cstring; playerName: cstring; languageName: cstring; channelName: cstring; playerName2: cstring; specialFlags: cstring; zoneChannelID: number; channelIndex: number; channelBaseName: cstring; languageID: number; lineID: number; guid: WOWGUID; bnSenderID: number; isMobile: bool; isSubtitle: bool; hideSenderInLetterbox: bool; suppressRaidIcons: bool; discordInfo: DiscordChatInfo

### `SendChatMessageParams` (Structure)
- Champs : message: cstring; chatType: SendChatMessageType?; languageID: number?; target: cstring?

