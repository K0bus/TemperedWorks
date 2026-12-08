---
title: Ref API - C_Reputation
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ReputationInfo` (namespace `C_Reputation`) : 27 fonctions, 1 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Reputation.AreLegacyReputationsShown() -> areLegacyReputationsShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : areLegacyReputationsShown: bool

### `C_Reputation.CollapseAllFactionHeaders()`
- Statut : **verifie en jeu : present**

### `C_Reputation.CollapseFactionHeader(factionSortIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.ExpandAllFactionHeaders()`
- Statut : **verifie en jeu : present**

### `C_Reputation.ExpandFactionHeader(factionSortIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.GetFactionDataByID(factionID) -> factionData`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game, EncounterJournal, PlayerChoice)
- Arguments : factionID: number
- Retours : factionData: FactionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.GetFactionDataByIndex(factionSortIndex) -> factionData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Retours : factionData: FactionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.GetFactionParagonInfo(factionID) -> currentValue, threshold, rewardQuestID, hasRewardPending, tooLowLevelForParagon, paragonStorageLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, EncounterJournal, FrameXMLUtil)
- Arguments : factionID: number
- Retours : currentValue: number; threshold: number; rewardQuestID: number; hasRewardPending: bool; tooLowLevelForParagon: bool; paragonStorageLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Reputation.GetGuildFactionData() -> guildFactionData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Communities, UIPanels_Game, FrameXML)
- Retours : guildFactionData: FactionData?

### `C_Reputation.GetGuildRepExpirationTime() -> expirationTime`
- Statut : **verifie en jeu : present**
- Retours : expirationTime: number?

### `C_Reputation.GetNumFactions() -> numFactions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game)
- Retours : numFactions: number

### `C_Reputation.GetReputationSortType() -> sortType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : sortType: ReputationSortType

### `C_Reputation.GetSelectedFaction() -> selectedFactionSortIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (UIPanels_Game)
- Retours : selectedFactionSortIndex: luaIndex

### `C_Reputation.GetWatchedFactionData() -> watchedFactionData`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (StatusTrackingBar, MajorFactions)
- Retours : watchedFactionData: FactionData?

### `C_Reputation.IsAccountWideReputation(factionID) -> isAccountWide`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game, EncounterJournal, FrameXMLUtil)
- Arguments : factionID: number
- Retours : isAccountWide: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.IsFactionActive(factionSortIndex) -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Retours : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.IsFactionParagon(factionID) -> factionIsParagon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : factionID: number
- Retours : factionIsParagon: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.IsFactionParagonForCurrentPlayer(factionID) -> currentPlayerHasParagon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (UIPanels_Game, EncounterJournal, StatusTrackingBar)
- Arguments : factionID: number
- Retours : currentPlayerHasParagon: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.IsMajorFaction(factionID) -> isMajorFaction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game, StatusTrackingBar, FrameXMLUtil)
- Arguments : factionID: number
- Retours : isMajorFaction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.RequestFactionParagonPreloadRewardData(factionID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, MajorFactions)
- Arguments : factionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetFactionActive(factionSortIndex, setActive)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex; setActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetLegacyReputationsShown(showLegacyReputations)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : showLegacyReputations: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetReputationSortType(sortType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : sortType: ReputationSortType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetSelectedFaction(factionSortIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetWatchedFactionByID(factionID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MajorFactions, EncounterJournal)
- Arguments : factionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.SetWatchedFactionByIndex(factionSortIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, PVPUI)
- Arguments : factionSortIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Reputation.ToggleFactionAtWar(factionSortIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : factionSortIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `FACTION_STANDING_CHANGED`
- Arguments : factionID: number; updatedStanding: number

## Types

### `ReputationSortType` (Enumeration)
- Valeurs : None=0, Account=1, Character=2

### `FactionData` (Structure)
- Champs : factionID: number; name: cstring; description: cstring; reaction: luaIndex; currentReactionThreshold: number; nextReactionThreshold: number; currentStanding: number; atWarWith: bool; canToggleAtWar: bool; isChild: bool; isHeader: bool; isHeaderWithRep: bool; isCollapsed: bool; isWatched: bool; hasBonusRepGain: bool; canSetInactive: bool; isAccountWide: bool

