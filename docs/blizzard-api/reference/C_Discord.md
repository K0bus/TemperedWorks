---
title: Ref API - C_Discord
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Discord` (namespace `C_Discord`) : 21 fonctions, 6 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Discord.Authorize()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame, GuildControlUI)
- Restrictions : HasRestrictions

### `C_Discord.GetDiscordChannelName(serverIndex, channelIndex) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Arguments : serverIndex: luaIndex; channelIndex: luaIndex
- Retours : name: string
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GetDiscordUserID() -> userID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : userID: DiscordMemberOpaqueID
- Restrictions : HasRestrictions

### `C_Discord.GetDiscordUserName(userID) -> userName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : userID: DiscordMemberOpaqueID
- Retours : userName: KStringDiscordUserName
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GetDisplayNameType() -> type`
- Statut : **verifie en jeu : present**
- Retours : type: DiscordDisplayNameType
- Restrictions : HasRestrictions

### `C_Discord.GetGuildLinkStatus() -> isFullyLinked, linkedChannelName, linkedServerName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Retours : isFullyLinked: bool; linkedChannelName: string; linkedServerName: string
- Restrictions : HasRestrictions

### `C_Discord.GetNumDiscordChannels(serverIndex) -> count, valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GuildControlUI)
- Arguments : serverIndex: luaIndex
- Retours : count: number; valid: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GetNumDiscordServers() -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Retours : count: number
- Restrictions : HasRestrictions

### `C_Discord.GetServerLinkableChannels(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Arguments : index: luaIndex
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GetServerName(index) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GuildControlUI)
- Arguments : index: luaIndex
- Retours : name: string
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GuildLink(serverIndex, channelIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Arguments : serverIndex: luaIndex; channelIndex: luaIndex
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.GuildUnlink()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Restrictions : HasRestrictions

### `C_Discord.IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame, GuildControlUI, Communities)
- Retours : enabled: bool

### `C_Discord.IsGuildChannelLinked() -> isLinked`
- Statut : **verifie en jeu : present**
- Retours : isLinked: bool
- Restrictions : HasRestrictions

### `C_Discord.IsGuildSettingSet(setting) -> isSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Arguments : setting: DiscordGuildSettings
- Retours : isSet: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.IsUserOAuthed() -> hasOAuth`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (SettingsDefinitions_Frame, SettingsDefinitions_Shared, GuildControlUI)
- Retours : hasOAuth: bool
- Restrictions : HasRestrictions

### `C_Discord.IsVoiceEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared, GroupFinder_VanillaStyle)
- Retours : enabled: bool

### `C_Discord.RefreshAuth()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `C_Discord.SetGuildSetting(setting, set)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Arguments : setting: DiscordGuildSettings; set: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Discord.UpdateDiscordServers()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Restrictions : HasRestrictions

### `C_Discord.UpdateGuildLobby()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildControlUI)
- Restrictions : HasRestrictions

## Evenements

### `DISCORD_GUILD_ACHIEVEMENT`
- Arguments : achievementID: number

### `DISCORD_GUILD_LOBBY_UPDATE`
- Arguments : aucun documente

### `DISCORD_GUILD_SETTINGS_UPDATE`
- Arguments : aucun documente

### `DISCORD_LINK_UPDATE`
- Arguments : aucun documente

### `DISCORD_SERVER_LIST_UPDATE`
- Arguments : aucun documente

### `DISCORD_STATUS_UPDATE`
- Arguments : aucun documente

