---
title: Ref API - C_BattleNet
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `BattleNet` (namespace `C_BattleNet`) : 37 fonctions, 0 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_BattleNet.AreFriendTagsEnabled() -> areFriendTagsEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Retours : areFriendTagsEnabled: bool

### `C_BattleNet.AreHighResTexturesInstalled() -> installed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Settings_Shared)
- Retours : installed: bool

### `C_BattleNet.AreRealIDFriendsEnabled() -> areRealIDFriendsEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AddFriend)
- Retours : areRealIDFriendsEnabled: bool

### `C_BattleNet.AreTitleFriendCustomNamesEnabled() -> areTitleFriendCustomNamesEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Retours : areTitleFriendCustomNamesEnabled: bool

### `C_BattleNet.AreTitleFriendsEnabled() -> areTitleFriendsEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UnitPopupShared, AddFriend, UnitPopup)
- Retours : areTitleFriendsEnabled: bool

### `C_BattleNet.BNCheckBattleTagInviteToRecentAlly(recentAllyGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : recentAllyGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.BNCheckTitleFriendInviteToUnit(unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unit: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.CanToggleHighResTexturesWithoutClientReload() -> canToggle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Retours : canToggle: bool

### `C_BattleNet.GetAccountInfoByGUID(guid) -> accountInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game, UnitPopup)
- Arguments : guid: WOWGUID
- Retours : accountInfo: BNetAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetAccountInfoByID(id, wowAccountGUID) -> accountInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (BNet, RecruitAFriend, ChatFrameBase)
- Arguments : id: number; wowAccountGUID: WOWGUID?
- Retours : accountInfo: BNetAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetCustomTitleFriendName(id) -> customName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : id: number
- Retours : customName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetDefaultTitleWhisperTarget(id) -> whisperTarget`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Arguments : id: number
- Retours : whisperTarget: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetFriendAccountInfo(friendIndex, wowAccountGUID) -> accountInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (FriendsFrame, SharedXML)
- Arguments : friendIndex: luaIndex; wowAccountGUID: WOWGUID?
- Retours : accountInfo: BNetAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetFriendGameAccountInfo(friendIndex, accountIndex) -> gameAccountInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (FriendsFrame)
- Arguments : friendIndex: luaIndex; accountIndex: luaIndex
- Retours : gameAccountInfo: BNetGameAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetFriendInviteInfo(inviteIndex) -> inviteInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (FriendsFrame, DeprecatedBattleNet)
- Arguments : inviteIndex: luaIndex
- Retours : inviteInfo: BNetFriendInviteInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetFriendLevelFromInviteText(inviteText) -> friendLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AddFriend)
- Arguments : inviteText: cstring
- Retours : friendLevel: BattleNetFriendLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetFriendNumGameAccounts(friendIndex) -> numGameAccounts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (FriendsFrame)
- Arguments : friendIndex: luaIndex
- Retours : numGameAccounts: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetGameAccountInfoByGUID(guid) -> gameAccountInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuickJoin)
- Arguments : guid: WOWGUID
- Retours : gameAccountInfo: BNetGameAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.GetGameAccountInfoByID(id) -> gameAccountInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame)
- Arguments : id: number
- Retours : gameAccountInfo: BNetGameAccountInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.InstallHighResTextures()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Restrictions : HasRestrictions

### `C_BattleNet.InviteFriend(gameAccountID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FriendsFrame, DeprecatedBattleNet)
- Arguments : gameAccountID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.IsBattleNetFriendsListEnabled() -> isBattleNetFriendsListEnabled`
- Statut : **verifie en jeu : present**
- Retours : isBattleNetFriendsListEnabled: bool

### `C_BattleNet.IsBattleNetFriendsListSupported() -> isBattleNetFriendsListSupported`
- Statut : **verifie en jeu : present**
- Retours : isBattleNetFriendsListSupported: bool

### `C_BattleNet.IsFriendTagSupportedForCurrentGameType(friendTag) -> isFriendTagSupportedForCurrentGameType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SocialUIShared)
- Arguments : friendTag: BattleNetFriendTag
- Retours : isFriendTagSupportedForCurrentGameType: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.IsGameAccountOnSameRealm(id) -> isOnSameRealm`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, FriendsFrame)
- Arguments : id: number
- Retours : isOnSameRealm: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SearchFriends(searchInfo) -> friendsData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FriendsFrame)
- Arguments : searchInfo: AuroraFriendsSearchInfo
- Retours : friendsData: table<luaIndex>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SendGameData(gameAccountID, prefix, data) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedBattleNet)
- Arguments : gameAccountID: number; prefix: stringView; data: stringView
- Retours : result: SendAddonMessageResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SendTitleFriendInviteByName(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AddFriend)
- Arguments : name: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SendVerifiedBattleNetFriendInvite()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedBattleNet)

### `C_BattleNet.SendWhisper(bnetAccountID, text) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedBattleNet, ChatFrameBase)
- Arguments : bnetAccountID: number; text: stringView
- Retours : success: bool
- Restrictions : HasRestrictions, RestrictedForMacroChatMessages, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetAFK(isAFK)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FriendsFrame, SocialUIShared)
- Arguments : isAFK: bool = True
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetAppearOffline(isAppearOffline)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SocialUIShared)
- Arguments : isAppearOffline: bool = True
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetBlocked(bnetAccountID, block)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (FriendsFrame, StaticPopup_Game, UnitPopupShared)
- Arguments : bnetAccountID: number; block: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetCustomMessage(text) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FriendsFrame, DeprecatedBattleNet, SocialUI)
- Arguments : text: cstring
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetCustomTitleFriendName(id, customName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : id: number; customName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetDND(isDND)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FriendsFrame, SocialUIShared)
- Arguments : isDND: bool = True
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_BattleNet.SetFriendTags(id, friendTags)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Arguments : id: number; friendTags: table<BattleNetFriendTag>
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `AuroraFriendsSearchInfo` (Structure)
- Champs : searchText: string; isOnline: bool; isOffline: bool; isDND: bool; isAFK: bool; isInQueue: bool; isAvailableForQueue: bool; tags: table<BattleNetFriendTag>

### `BNetAccountInfo` (Structure)
- Champs : bnetAccountID: number; accountName: string; battleTag: string; isFriend: bool; isBattleTagFriend: bool; friendLevel: BattleNetFriendLevel?; lastOnlineTime: number; isAFK: bool; isDND: bool; isFavorite: bool; friendTags: table<BattleNetFriendTag>; appearOffline: bool; customMessage: string; customMessageTime: number; note: string; rafLinkType: RafLinkType; gameAccountInfo: BNetGameAccountInfo

### `BNetFriendInviteInfo` (Structure)
- Champs : inviteID: number; accountName: kstringAuroraName; creationTimestamp: number; friendLevel: BattleNetFriendLevel?

### `BNetGameAccountInfo` (Structure)
- Champs : gameAccountID: number; clientProgram: string; isOnline: bool; isGameBusy: bool; isGameAFK: bool; isAppearOffline: bool; wowProjectID: number?; characterName: string?; realmName: string?; realmDisplayName: string?; realmID: number?; hasRealmInfo: bool; factionName: string?; raceName: string?; classID: number?; className: string?; classFilename: cstring?; areaName: string?; characterLevel: number?; richPresence: string?; playerGuid: WOWGUID?; canSummon: bool; hasFocus: bool; regionID: number; isInCurrentRegion: bool; timerunningSeasonID: number?; subIcon: string?

