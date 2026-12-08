---
title: Ref API - C_RecruitAFriend
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RecruitAFriend` (namespace `C_RecruitAFriend`) : 16 fonctions, 5 evenements, 17 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_RecruitAFriend.CanSummonFriend(guid) -> canSummon, reason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame)
- Arguments : guid: WOWGUID
- Retours : canSummon: bool; reason: RecruitAFriendFailure
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.ClaimActivityReward(activityID, acceptanceID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecruitAFriend)
- Arguments : activityID: number; acceptanceID: RecruitAcceptanceID
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.ClaimNextReward(rafVersion) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RecruitAFriend, WowTokenUI)
- Arguments : rafVersion: RecruitAFriendRewardsVersion?
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.GenerateRecruitmentLink() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecruitAFriend)
- Retours : success: bool
- Restrictions : HasRestrictions

### `C_RecruitAFriend.GetRAFInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RecruitAFriend)
- Retours : info: RafInfo

### `C_RecruitAFriend.GetRAFSystemInfo() -> systemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecruitAFriend)
- Retours : systemInfo: RafSystemInfo

### `C_RecruitAFriend.GetRecruitActivityRequirementsText(activityID, acceptanceID) -> requirementsText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecruitAFriend)
- Arguments : activityID: number; acceptanceID: RecruitAcceptanceID
- Retours : requirementsText: table<string>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.GetRecruitInfo() -> active, faction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CharacterCreate, FrameXML)
- Retours : active: bool; faction: number

### `C_RecruitAFriend.GetSummonFriendCooldown() -> startTimeSeconds, durationSeconds, enableCooldownTimer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FriendsFrame, UnitPopupShared)
- Retours : startTimeSeconds: number; durationSeconds: number; enableCooldownTimer: bool

### `C_RecruitAFriend.IsRecruitAFriendLinked(guid) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitPopup)
- Arguments : guid: WOWGUID
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.IsRecruitingEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RecruitAFriend)
- Retours : enabled: bool

### `C_RecruitAFriend.IsSystemEnabled() -> isSystemEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (FriendsFrame, RecruitAFriend, QuickJoin)
- Retours : isSystemEnabled: bool

### `C_RecruitAFriend.IsSystemSupported() -> isSystemSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FriendsFrame)
- Retours : isSystemSupported: bool

### `C_RecruitAFriend.RemoveRAFRecruit(wowAccountGUID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : wowAccountGUID: WOWGUID
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_RecruitAFriend.RequestUpdatedRecruitmentInfo() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RecruitAFriend)
- Retours : success: bool
- Restrictions : HasRestrictions

### `C_RecruitAFriend.SummonFriend(target, name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UnitPopup, FriendsFrame)
- Arguments : target: WOWGUID; name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `RAF_INFO_UPDATED`
- Arguments : info: RafInfo

### `RAF_RECRUITING_ENABLED_STATUS`
- Arguments : enabled: bool

### `RAF_REWARD_CLAIM_FAILED`
- Arguments : aucun documente

### `RAF_SYSTEM_ENABLED_STATUS`
- Arguments : enabled: bool

### `RAF_SYSTEM_INFO_UPDATED`
- Arguments : systemInfo: RafSystemInfo

## Types

### `RafRecruitActivityState` (Enumeration)
- Valeurs : Incomplete=0, Complete=1, RewardClaimed=2

### `RafRecruitSubStatus` (Enumeration)
- Valeurs : Trial=0, Active=1, Inactive=2

### `RafRewardType` (Enumeration)
- Valeurs : Pet=0, Mount=1, Appearance=2, Title=3, GameTime=4, AppearanceSet=5, Illusion=6, Invalid=7

### `RafAppearanceInfo` (Structure)
- Champs : appearanceID: number

### `RafAppearanceSetInfo` (Structure)
- Champs : setID: number; setName: string; appearanceIDs: table<number>

### `RafIllusionInfo` (Structure)
- Champs : spellItemEnchantmentID: number

### `RafInfo` (Structure)
- Champs : versions: table<RafVersionInfo>; recruitmentInfo: RafRecruitmentinfo?; recruits: table<RafRecruit>; claimInProgress: bool

### `RafMonthCount` (Structure)
- Champs : lifetimeMonths: number; spentMonths: number; availableMonths: number

### `RafMountInfo` (Structure)
- Champs : spellID: number; mountID: number

### `RafPetInfo` (Structure)
- Champs : creatureID: number; speciesID: number; displayID: number; speciesName: string; description: string

### `RafRecruit` (Structure)
- Champs : bnetAccountID: number; wowAccountGUID: WOWGUID; battleTag: string; monthsRemaining: number; subStatus: RafRecruitSubStatus; acceptanceID: RecruitAcceptanceID; versionRecruited: RecruitAFriendRewardsVersion; activities: table<RafRecruitActivity>

### `RafRecruitActivity` (Structure)
- Champs : activityID: number; rewardQuestID: number; state: RafRecruitActivityState

### `RafRecruitmentinfo` (Structure)
- Champs : recruitmentCode: string; recruitmentURL: string; expireTime: number; remainingTimeSeconds: number; totalUses: number; remainingUses: number; sourceRealm: string; sourceFaction: string

### `RafReward` (Structure)
- Champs : rewardID: number; rafVersion: RecruitAFriendRewardsVersion; itemID: number; rewardType: RafRewardType; petInfo: RafPetInfo?; mountInfo: RafMountInfo?; appearanceInfo: RafAppearanceInfo?; titleInfo: RafTitleInfo?; appearanceSetInfo: RafAppearanceSetInfo?; illusionInfo: RafIllusionInfo?; canClaim: bool; claimed: bool; canAfford: bool; repeatable: bool; repeatableClaimCount: number; monthsRequired: number; monthCost: number; availableInMonths: number; iconID: fileID

### `RafSystemInfo` (Structure)
- Champs : maxRecruits: number; maxRecruitMonths: number; maxRecruitmentUses: number; daysInCycle: number

### `RafTitleInfo` (Structure)
- Champs : titleMaskID: number

### `RafVersionInfo` (Structure)
- Champs : rafVersion: RecruitAFriendRewardsVersion; monthCount: RafMonthCount; rewards: table<RafReward>; nextReward: RafReward?; numAffordableRewards: number; numRecruits: number

