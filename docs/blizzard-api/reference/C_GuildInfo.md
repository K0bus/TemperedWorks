---
title: Ref API - C_GuildInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GuildInfo` (namespace `C_GuildInfo`) : 39 fonctions, 33 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GuildInfo.AreGuildEventsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : enabled: bool

### `C_GuildInfo.CanEditOfficerNote() -> canEditOfficerNote`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : canEditOfficerNote: bool

### `C_GuildInfo.CanSpeakInGuildChat() -> canSpeakInGuildChat`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : canSpeakInGuildChat: bool

### `C_GuildInfo.CanViewOfficerNote() -> canViewOfficerNote`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : canViewOfficerNote: bool

### `C_GuildInfo.Demote(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, ChatFrameBase)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.Disband()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_GuildInfo.GetGuildNewsInfo(index) -> newsInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : index: luaIndex
- Retours : newsInfo: GuildNewsInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.GetGuildRankOrder(guid) -> rankOrder`
- Statut : **verifie en jeu : present**
- Arguments : guid: WOWGUID
- Retours : rankOrder: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.GetGuildTabardInfo(unit) -> tabardInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HousingHouseFinder, GuildRename, FrameXML)
- Arguments : unit: UnitToken?
- Retours : tabardInfo: GuildTabardInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.GetInfoText() -> infoText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : infoText: string
- Restrictions : HasRestrictions

### `C_GuildInfo.GetMOTD() -> motd`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Communities, ChatFrameBase)
- Retours : motd: string
- Restrictions : HasRestrictions

### `C_GuildInfo.GetPreferredPlaySettings() -> loaded, preferredLocaleID, preferredDatacenterLocalityID, lastPreferredLocaleChangeDate, lastPreferredDatacenterLocalityChangeDate, changeCooldownDays`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : loaded: bool; preferredLocaleID: number; preferredDatacenterLocalityID: number; lastPreferredLocaleChangeDate: time_t; lastPreferredDatacenterLocalityChangeDate: time_t; changeCooldownDays: number

### `C_GuildInfo.GetPreferredPlaySettingsFeatures() -> canChangeLocale, canChangeDatacenterLocality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : canChangeLocale: bool; canChangeDatacenterLocality: bool

### `C_GuildInfo.GuildControlGetRankFlags(rankOrder) -> permissions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GuildControlUI)
- Arguments : rankOrder: luaIndex
- Retours : permissions: table<bool>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.GuildRoster()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 20 appels (Communities, FriendsFrame, Calendar)

### `C_GuildInfo.Invite(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game, ChatFrameBase)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.IsDiscordStreamSeparate() -> separateStream`
- Statut : **verifie en jeu : present**
- Retours : separateStream: bool

### `C_GuildInfo.IsEncounterGuildNewsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : enabled: bool

### `C_GuildInfo.IsGuildOfficer() -> isOfficer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (Communities, UnitPopup)
- Retours : isOfficer: bool

### `C_GuildInfo.IsGuildRankAssignmentAllowed(guid, rankOrder) -> isGuildRankAssignmentAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : guid: WOWGUID; rankOrder: luaIndex
- Retours : isGuildRankAssignmentAllowed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.IsGuildReputationEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Retours : enabled: bool

### `C_GuildInfo.Leave()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, ChatFrameBase)

### `C_GuildInfo.MemberExistsByName(name) -> exists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HardcoreUI)
- Arguments : name: cstring
- Retours : exists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.Promote(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, ChatFrameBase)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.QueryGuildMemberRecipes(guildMemberGUID, skillLineID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : guildMemberGUID: WOWGUID; skillLineID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.QueryGuildMembersForRecipe(skillLineID, recipeSpellID, recipeLevel) -> updatedRecipeSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineID: number; recipeSpellID: number; recipeLevel: luaIndex?
- Retours : updatedRecipeSpellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.RemoveFromGuild(guid)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : guid: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.RequestGuildRename(desiredName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildRename)
- Arguments : desiredName: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.RequestGuildRenameRefund()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildRename)
- Restrictions : HasRestrictions

### `C_GuildInfo.RequestPreferredPlaySettings() -> startedSuccessfully`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : startedSuccessfully: bool

### `C_GuildInfo.RequestRenameNameCheck(desiredName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildRename)
- Arguments : desiredName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.RequestRenameStatus() -> ableToRequest`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildRename)
- Retours : ableToRequest: bool

### `C_GuildInfo.SetGuildRankOrder(guid, rankOrder)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : guid: WOWGUID; rankOrder: luaIndex
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.SetInfoText(infoText)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Arguments : infoText: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.SetLeader(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HardcoreUI, StaticPopup_Game, ChatFrameBase)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.SetMOTD(motd)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities, ChatFrameBase)
- Arguments : motd: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.SetNote(guid, note, isPublic)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (StaticPopup_Game)
- Arguments : guid: WOWGUID; note: cstring; isPublic: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.SetPreferredPlaySettings(preferredLocaleID, preferredDatacenterLocalityID) -> startedSuccessfully`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities)
- Arguments : preferredLocaleID: number = 0; preferredDatacenterLocalityID: number = 0
- Retours : startedSuccessfully: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GuildInfo.Uninvite(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase, StaticPopup_Game)
- Arguments : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CLOSE_TABARD_FRAME`
- Arguments : aucun documente

### `DISABLE_DECLINE_GUILD_INVITE`
- Arguments : aucun documente

### `ENABLE_DECLINE_GUILD_INVITE`
- Arguments : aucun documente

### `GUILD_CHALLENGE_COMPLETED`
- Arguments : challengeType: number; currentCount: number; maxCount: number; goldAwarded: number

### `GUILD_CHALLENGE_UPDATED`
- Arguments : aucun documente

### `GUILD_EVENT_LOG_UPDATE`
- Arguments : aucun documente

### `GUILD_INVITE_CANCEL`
- Arguments : aucun documente

### `GUILD_INVITE_REQUEST`
- Arguments : inviter: cstring; guildName: cstring; guildAchievementPoints: number; oldGuildName: cstring; isNewGuild: bool?; tabardInfo: GuildTabardInfo?

### `GUILD_MOTD`
- Arguments : motdText: cstring
- Restrictions : SecretInChatMessagingLockdown

### `GUILD_NEWS_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GUILD_PARTY_STATE_UPDATED`
- Arguments : inGuildParty: bool

### `GUILD_PREFERRED_PLAY_SETTINGS_UPDATED`
- Arguments : status: PreferredPlaySettingsStatus; preferredLocaleID: number; preferredDatacenterLocalityID: number; lastPreferredLocaleChangeDate: time_t; lastPreferredDatacenterLocalityChangeDate: time_t

### `GUILD_RANKS_UPDATE`
- Arguments : aucun documente

### `GUILD_RANKS_UPDATE_ACTIVE_PLAYER`
- Arguments : aucun documente

### `GUILD_RECIPE_KNOWN_BY_MEMBERS`
- Arguments : aucun documente

### `GUILD_REGISTRAR_CLOSED`
- Arguments : aucun documente

### `GUILD_REGISTRAR_SHOW`
- Arguments : aucun documente

### `GUILD_RENAME_NAME_CHECK`
- Arguments : desiredName: cstring; status: GuildErrorType; nameErrorToken: cstring?

### `GUILD_RENAME_REFUND_RESULT`
- Arguments : guildName: cstring; status: GuildErrorType

### `GUILD_RENAME_REQUIRED`
- Arguments : flagSet: bool

### `GUILD_RENAME_STATUS_UPDATE`
- Arguments : status: GuildRenameStatus

### `GUILD_REWARDS_LIST`
- Arguments : aucun documente

### `GUILD_REWARDS_LIST_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GUILD_ROSTER_UPDATE`
- Arguments : canRequestRosterUpdate: bool

### `GUILD_TRADESKILL_UPDATE`
- Arguments : aucun documente

### `GUILDTABARD_UPDATE`
- Arguments : aucun documente

### `OPEN_TABARD_FRAME`
- Arguments : aucun documente

### `PLAYER_GUILD_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `REQUESTED_GUILD_RENAME_RESULT`
- Arguments : newName: cstring; status: GuildErrorType

### `REQUIRED_GUILD_RENAME_RESULT`
- Arguments : success: bool

### `TABARD_CANSAVE_CHANGED`
- Arguments : aucun documente

### `TABARD_SAVE_PENDING`
- Arguments : aucun documente

### `UNIT_GUILD_LEVEL`
- Arguments : newLevel: number

## Types

### `GuildNewsInfo` (Structure)
- Champs : isSticky: bool; isHeader: bool; newsType: number; whoText: string?; whatText: string?; newsDataID: number; data: table<number>; weekday: number; day: number; month: number; year: number; guildMembersPresent: number

### `GuildRenameStatus` (Structure)
- Champs : isNameChangeEnabled: bool; isPlayerGuildMaster: bool; refundEligibleEndTime: time_t; nextRenameTime: time_t; renamePrice: WOWMONEY; refundAmount: WOWMONEY; currentGuildMoney: WOWMONEY; result: GuildErrorType; oldGuildName: cstring; reservedName: cstring; reservedNameExpirationTime: time_t

