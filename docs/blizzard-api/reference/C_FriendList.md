---
title: Ref API - C_FriendList
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FriendList` (namespace `C_FriendList`) : 32 fonctions, 27 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_FriendList.AddFriend(name, notes)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (AddFriend, UnitPopupShared, StaticPopup_Game)
- Arguments : name: cstring; notes: cstring?
- Restrictions : HasRestrictions, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.AddIgnore(name) -> added`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (StaticPopup_Game, FriendsFrame, ProfessionsCustomerOrders)
- Arguments : name: cstring
- Retours : added: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.AddOrDelIgnore(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, UnitPopupShared)
- Arguments : name: cstring
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.AddOrRemoveFriend(name, notes)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : name: cstring; notes: cstring
- Restrictions : HasRestrictions, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.DelIgnore(name) -> removed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, FriendsFrame)
- Arguments : name: cstring
- Retours : removed: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.DelIgnoreByIndex(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, SocialUI)
- Arguments : index: luaIndex
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.GetFriendInfo(name) -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (UnitPopupShared, AddFriend, StaticPopup_Game)
- Arguments : name: cstring
- Retours : info: FriendInfo
- Restrictions : MayReturnNothing, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.GetFriendInfoByIndex(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (FriendsFrame)
- Arguments : index: luaIndex
- Retours : info: FriendInfo
- Restrictions : MayReturnNothing, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.GetIgnoreName(index) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, SocialUIShared)
- Arguments : index: luaIndex
- Retours : name: string?
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.GetNumFriends() -> numFriends`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Retours : numFriends: number
- Restrictions : RequiresFriendList

### `C_FriendList.GetNumIgnores() -> numIgnores`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, SocialUI)
- Retours : numIgnores: number
- Restrictions : RequiresFriendList

### `C_FriendList.GetNumOnlineFriends() -> numOnline`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, QuickJoin)
- Retours : numOnline: number
- Restrictions : RequiresFriendList

### `C_FriendList.GetNumWhoResults() -> numWhos, totalNumWhos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame, GroupFinder_VanillaStyle)
- Retours : numWhos: number; totalNumWhos: number
- Restrictions : RequiresFriendList

### `C_FriendList.GetSelectedFriend() -> index`
- Statut : **verifie en jeu : present**
- Retours : index: luaIndex?
- Restrictions : RequiresFriendList

### `C_FriendList.GetSelectedIgnore() -> index`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FriendsFrame, SocialUI)
- Retours : index: luaIndex?
- Restrictions : RequiresFriendList

### `C_FriendList.GetWhoInfo(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame, GroupFinder_VanillaStyle)
- Arguments : index: luaIndex
- Retours : info: WhoInfo
- Restrictions : MayReturnNothing, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.GetWhoRaceFilters() -> filters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle)
- Retours : filters: table<WhoFilter>
- Restrictions : RequiresFriendList

### `C_FriendList.IsFriend(guid) -> isFriend`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (QuickJoin, ProfessionsCustomerOrders, Professions)
- Arguments : guid: WOWGUID
- Retours : isFriend: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.IsIgnored(token) -> isIgnored`
- Statut : **verifie en jeu : present**
- Arguments : token: cstring
- Retours : isIgnored: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.IsIgnoredByGuid(guid) -> isIgnored`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions, ProfessionsCustomerOrders)
- Arguments : guid: WOWGUID
- Retours : isIgnored: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.IsLegacyFriendSystemEnabled() -> isLegacyFriendSystemEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 22 appels (FriendsFrame, AddFriend, UnitPopupShared)
- Retours : isLegacyFriendSystemEnabled: bool
- Restrictions : RequiresFriendList

### `C_FriendList.IsOnIgnoredList(token) -> isIgnored`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : token: cstring
- Retours : isIgnored: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.RemoveFriend(name) -> removed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, ChatFrameBase)
- Arguments : name: cstring
- Retours : removed: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.RemoveFriendByIndex(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Arguments : index: luaIndex
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SendWho(filter, origin, filters)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (GroupFinder_VanillaStyle, ChatFrameBase, FriendsFrame)
- Arguments : filter: cstring; origin: number?; filters: SendWhoFilters?
- Restrictions : HasRestrictions, RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SetFriendNotes(name, notes) -> found`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : name: cstring; notes: cstring
- Retours : found: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SetFriendNotesByIndex(index, notes)`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex; notes: cstring
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SetSelectedFriend(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Arguments : index: luaIndex
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SetSelectedIgnore(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, SocialUI)
- Arguments : index: luaIndex
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.SetWhoToUi(whoToUi)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle)
- Arguments : whoToUi: bool
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

### `C_FriendList.ShowFriends()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Restrictions : RequiresFriendList

### `C_FriendList.SortWho(sorting, ascending)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FriendsFrame, GroupFinder_VanillaStyle)
- Arguments : sorting: cstring; ascending: bool?
- Restrictions : RequiresFriendList, SecretArguments=AllowedWhenUntainted

## Evenements

### `BATTLE_NET_FRIEND_TAG_ENABLED_STATUS_UPDATED`
- Arguments : aucun documente

### `BATTLE_NET_TITLE_FRIEND_CUSTOM_NAME_ENABLED_STATUS_UPDATED`
- Arguments : aucun documente

### `BN_BLOCK_FAILED_TOO_MANY`
- Arguments : blockType: cstring

### `BN_BLOCK_LIST_UPDATED`
- Arguments : aucun documente

### `BN_CHAT_WHISPER_UNDELIVERABLE`
- Arguments : senderID: number

### `BN_CONNECTED`
- Arguments : suppressNotification: bool = False

### `BN_CUSTOM_MESSAGE_CHANGED`
- Arguments : id: number?

### `BN_CUSTOM_MESSAGE_LOADED`
- Arguments : aucun documente

### `BN_DISCONNECTED`
- Arguments : result: bool; suppressNotification: bool = False

### `BN_FRIEND_ACCOUNT_OFFLINE`
- Arguments : friendId: number; isCompanionApp: bool = False

### `BN_FRIEND_ACCOUNT_ONLINE`
- Arguments : friendId: number; isCompanionApp: bool = False

### `BN_FRIEND_INFO_CHANGED`
- Arguments : friendIndex: luaIndex?

### `BN_FRIEND_INVITE_ADDED`
- Arguments : accountID: number

### `BN_FRIEND_INVITE_LIST_INITIALIZED`
- Arguments : listSize: number

### `BN_FRIEND_INVITE_REMOVED`
- Arguments : aucun documente

### `BN_FRIEND_LIST_SIZE_CHANGED`
- Arguments : accountID: number?

### `BN_INFO_CHANGED`
- Arguments : aucun documente

### `BN_REQUEST_FOF_SUCCEEDED`
- Arguments : aucun documente

### `CONFIRM_BATTLE_NET_FRIEND_INVITE_SHOW`
- Arguments : name: cstring; friendLevel: BattleNetFriendLevel

### `FRIENDLIST_UPDATE`
- Arguments : aucun documente

### `IGNORELIST_UPDATE`
- Arguments : aucun documente

### `LEGACY_FRIEND_SYSTEM_STATUS_UPDATED`
- Arguments : aucun documente

### `MUTELIST_UPDATE`
- Arguments : aucun documente

### `NEW_MATCHMAKING_PARTY_INVITE`
- Arguments : aucun documente

### `REJECTED_MATCHMAKING_PARTY_INVITE`
- Arguments : name: cstring

### `SOCIAL_UI_FRIENDS_LIST_SYSTEM_STATUS_UPDATED`
- Arguments : aucun documente

### `WHO_LIST_UPDATE`
- Arguments : aucun documente

## Types

### `FriendInfo` (Structure)
- Champs : connected: bool; name: string; className: string?; area: string?; notes: string?; guid: WOWGUID; level: number; dnd: bool; afk: bool; rafLinkType: RafLinkType

### `SendWhoFilters` (Structure)
- Champs : classIDs: table<number>; raceIDs: table<number>; uiMapIDs: table<number>

### `WhoFilter` (Structure)
- Champs : name: string; ID: number

### `WhoInfo` (Structure)
- Champs : fullName: string; fullGuildName: string; level: number; raceStr: string; classStr: string; area: string; filename: string?; gender: number; timerunningSeasonID: number?

