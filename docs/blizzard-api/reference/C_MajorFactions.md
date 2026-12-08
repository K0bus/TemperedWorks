---
title: Ref API - C_MajorFactions
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MajorFactionsUI` (namespace `C_MajorFactions`) : 14 fonctions, 4 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MajorFactions.GetCurrentRenownLevel(majorFactionID) -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (LegacySystem, FrameXMLUtil, AchievementUI)
- Arguments : majorFactionID: number
- Retours : level: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetMajorFactionData(majorFactionID) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (MajorFactions, UIPanels_Game, EncounterJournal)
- Arguments : majorFactionID: number
- Retours : data: MajorFactionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetMajorFactionIDs(expansionID) -> majorFactionIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MajorFactions, EncounterJournal)
- Arguments : expansionID: number?
- Retours : majorFactionIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetMajorFactionProgressionInfo(majorFactionID) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : majorFactionID: number
- Retours : data: MajorFactionProgressionInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetMajorFactionRenownInfo(majorFactionID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : majorFactionID: number
- Retours : data: MajorFactionRenownInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetRenownLevels(majorFactionID) -> levels`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (LegacySystem, EncounterJournal, StatusTrackingBar)
- Arguments : majorFactionID: number
- Retours : levels: table<MajorFactionRenownLevelInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetRenownNPCFactionID() -> renownNPCFactionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Retours : renownNPCFactionID: number

### `C_MajorFactions.GetRenownRewardsForLevel(majorFactionID, renownLevel) -> rewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (MajorFactions, FrameXMLUtil, LegacySystem)
- Arguments : majorFactionID: number; renownLevel: number
- Retours : rewards: table<MajorFactionRenownRewardInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.GetTotalReputationForRenownLevel(majorFactionID, renownLevel) -> totalReputation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : majorFactionID: number; renownLevel: number
- Retours : totalReputation: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.HasMaximumRenown(majorFactionID) -> hasMaxRenown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, MajorFactions, FrameXMLUtil)
- Arguments : majorFactionID: number
- Retours : hasMaxRenown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.IsMajorFactionHiddenFromExpansionPage(majorFactionID) -> isHidden`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (EncounterJournal, MajorFactions, LegacySystem)
- Arguments : majorFactionID: number
- Retours : isHidden: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.IsWeeklyRenownCapped(majorFactionID) -> isWeeklyCapped`
- Statut : **verifie en jeu : present**
- Arguments : majorFactionID: number
- Retours : isWeeklyCapped: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.ShouldDisplayMajorFactionAsJourney(majorFactionID) -> shouldDisplayMajorFactionAsJourney`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : majorFactionID: number
- Retours : shouldDisplayMajorFactionAsJourney: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_MajorFactions.ShouldUseJourneyRewardTrack(majorFactionID) -> shouldUseJourneyRewardTrack`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (EncounterJournal)
- Arguments : majorFactionID: number
- Retours : shouldUseJourneyRewardTrack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `MAJOR_FACTION_INTERACTION_ENDED`
- Arguments : aucun documente

### `MAJOR_FACTION_INTERACTION_STARTED`
- Arguments : aucun documente

### `MAJOR_FACTION_RENOWN_LEVEL_CHANGED`
- Arguments : majorFactionID: number; newRenownLevel: number; oldRenownLevel: number

### `MAJOR_FACTION_UNLOCKED`
- Arguments : majorFactionID: number

## Types

### `MajorFactionData` (Structure)
- Champs : name: cstring; description: cstring; highlights: table<RenownHighlightInfo>; factionID: number; expansionID: number; bountySetID: number; isUnlocked: bool; useJourneyUnlockToast: bool; hideRenownLevelUpToast: bool; unlockDescription: cstring?; uiPriority: number; renownLevel: number; maxLevel: number; renownReputationEarned: number; renownLevelThreshold: number; textureKit: textureKit; celebrationSoundKit: number; renownFanfareSoundKitID: number; factionFontColor: DBColorExport?; renownTrackLevelEffectID: number?; playerCompanionID: number?

### `MajorFactionProgressionInfo` (Structure)
- Champs : renownLevel: number; previousWeekProgressiveMaxLevel: number; currentWeekProgressiveMaxLevel: number; maxLevel: number; renownReputationEarned: number; renownLevelThreshold: number; weekNumber: number

### `MajorFactionRenownInfo` (Structure)
- Champs : renownLevel: number; renownReputationEarned: number; renownLevelThreshold: number

### `MajorFactionRenownLevelInfo` (Structure)
- Champs : factionID: number; level: number; locked: bool; isMilestone: bool; isCapstone: bool

### `MajorFactionRenownRewardInfo` (Structure)
- Champs : renownRewardID: number; uiOrder: number; isAccountUnlock: bool; itemID: number?; spellID: number?; mountID: number?; transmogID: number?; transmogSetID: number?; titleMaskID: number?; transmogIllusionSourceID: number?; icon: fileID?; name: cstring?; description: cstring?; toastDescription: cstring?; rewardType: number?; isCollected: bool?

### `RenownHighlightInfo` (Structure)
- Champs : title: cstring; description: cstring; level: number

