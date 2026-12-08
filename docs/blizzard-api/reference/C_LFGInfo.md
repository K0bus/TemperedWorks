---
title: Ref API - C_LFGInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LFGInfo` (namespace `C_LFGInfo`) : 23 fonctions, 31 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LFGInfo.AreCrossFactionGroupQueuesAllowed(lfgDungeonID) -> areCrossFactionGroupQueuesAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : lfgDungeonID: number
- Retours : areCrossFactionGroupQueuesAllowed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.CanPlayerUseGroupFinder() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GroupFinder, MicroMenu, UIPanels_Game)
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.CanPlayerUseLFD() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (GroupFinder, UIPanels_Game)
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.CanPlayerUseLFR() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.CanPlayerUsePVP() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.CanPlayerUsePremadeGroup() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GroupFinder_VanillaStyle, GroupFinder, PVPUI)
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.CanPlayerUseScenarioFinder() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : canUse: bool; failureReason: string

### `C_LFGInfo.ConfirmLfgExpandSearch()`
- Statut : **verifie en jeu : present**

### `C_LFGInfo.DoesActivePartyMeetPremadeLaunchCount(lfgDungeonID) -> doesActivePartyMeetPremadeLaunchCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : lfgDungeonID: number
- Retours : doesActivePartyMeetPremadeLaunchCount: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.DoesCrossFactionQueueRequireFullPremade(lfgDungeonID) -> doesCrossFactionQueueRequireFullPremade`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Arguments : lfgDungeonID: number
- Retours : doesCrossFactionQueueRequireFullPremade: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.GetActiveLFGDungeonName() -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Retours : name: string

### `C_LFGInfo.GetAllEntriesForCategory(category) -> lfgDungeonIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Arguments : category: luaIndex
- Retours : lfgDungeonIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.GetDungeonInfo(lfgDungeonID) -> dungeonInfo`
- Statut : **verifie en jeu : present**
- Arguments : lfgDungeonID: number
- Retours : dungeonInfo: LFGDungeonInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.GetLFDLockStates() -> lockInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : lockInfo: table<LFGLockInfo>

### `C_LFGInfo.GetLevelUpInstances(currPlayerLevel, isRaid) -> instances`
- Statut : **verifie en jeu : present**
- Arguments : currPlayerLevel: number; isRaid: bool
- Retours : instances: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.GetRoleCheckDifficultyDetails() -> maxLevel, isLevelReduced`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : maxLevel: number?; isLevelReduced: bool

### `C_LFGInfo.HideNameFromUI(dungeonID) -> shouldHide`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Arguments : dungeonID: number
- Retours : shouldHide: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.IsGroupFinderEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Game)
- Retours : enabled: bool

### `C_LFGInfo.IsInLFGFollowerDungeon() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Retours : result: bool

### `C_LFGInfo.IsInMatchmadeRaidWithoutRoleRequirements() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CompactRaidFrames)
- Retours : result: bool

### `C_LFGInfo.IsLFDEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `C_LFGInfo.IsLFGFollowerDungeon(dungeonID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)
- Arguments : dungeonID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LFGInfo.IsLFREnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Retours : enabled: bool

## Evenements

### `ISLAND_COMPLETED`
- Arguments : mapID: number; winner: number

### `LFG_BOOT_PROPOSAL_UPDATE`
- Arguments : aucun documente

### `LFG_COMPLETION_REWARD`
- Arguments : aucun documente

### `LFG_COOLDOWNS_UPDATED`
- Arguments : aucun documente

### `LFG_ENABLED_STATE_CHANGED`
- Arguments : aucun documente

### `LFG_INVALID_ERROR_MESSAGE`
- Arguments : reason: number; subReason1: number; subReason2: number

### `LFG_LOCK_INFO_RECEIVED`
- Arguments : aucun documente

### `LFG_OFFER_CONTINUE`
- Arguments : name: cstring; lfgDungeonsID: number; typeID: number

### `LFG_OPEN_FROM_GOSSIP`
- Arguments : dungeonID: number

### `LFG_PROPOSAL_DONE`
- Arguments : aucun documente

### `LFG_PROPOSAL_FAILED`
- Arguments : aucun documente

### `LFG_PROPOSAL_SHOW`
- Arguments : aucun documente

### `LFG_PROPOSAL_SUCCEEDED`
- Arguments : aucun documente

### `LFG_PROPOSAL_UPDATE`
- Arguments : aucun documente

### `LFG_QUEUE_STATUS_UPDATE`
- Arguments : aucun documente

### `LFG_READY_CHECK_DECLINED`
- Arguments : name: cstring

### `LFG_READY_CHECK_HIDE`
- Arguments : aucun documente

### `LFG_READY_CHECK_PLAYER_IS_READY`
- Arguments : name: cstring

### `LFG_READY_CHECK_SHOW`
- Arguments : isRequeue: bool

### `LFG_READY_CHECK_UPDATE`
- Arguments : aucun documente

### `LFG_ROLE_CHECK_DECLINED`
- Arguments : aucun documente

### `LFG_ROLE_CHECK_HIDE`
- Arguments : aucun documente

### `LFG_ROLE_CHECK_ROLE_CHOSEN`
- Arguments : name: cstring; isTank: bool; isHealer: bool; isDamage: bool

### `LFG_ROLE_CHECK_SHOW`
- Arguments : isRequeue: bool

### `LFG_ROLE_CHECK_UPDATE`
- Arguments : aucun documente

### `LFG_ROLE_UPDATE`
- Arguments : aucun documente

### `LFG_UPDATE`
- Arguments : aucun documente

### `LFG_UPDATE_RANDOM_INFO`
- Arguments : aucun documente

### `SHOW_LFG_EXPAND_SEARCH_PROMPT`
- Arguments : aucun documente

### `UPDATE_LFG_LIST`
- Arguments : aucun documente

### `WARFRONT_COMPLETED`
- Arguments : mapID: number; winner: number

## Types

### `LFGDungeonInfo` (Structure)
- Champs : name: string; iconID: fileID; link: string?

### `LFGLockInfo` (Structure)
- Champs : lfgID: number; reason: number; hideEntry: bool

