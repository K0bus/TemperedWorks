---
title: Ref API - C_DelvesUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DelvesUI` (namespace `C_DelvesUI`) : 40 fonctions, 6 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DelvesUI.GetActiveDelveTier() -> tierInfo`
- Statut : **verifie en jeu : present**
- Role : Returns the entrance tier information for the active Delve (via party data). Assumes only Delves use this type for now.
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : tierInfo: TieredEntranceTierInfo

### `C_DelvesUI.GetCompanionInfoForActivePlayer() -> playerCompanionInfoID`
- Statut : **verifie en jeu : present**
- Retours : playerCompanionInfoID: number

### `C_DelvesUI.GetCreatureDisplayInfoForCompanion(companionID) -> creatureDisplayInfoID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (DelvesCompanionConfiguration, EncounterJournal)
- Arguments : companionID: number?
- Retours : creatureDisplayInfoID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetCurioLink(spellID, rarity) -> curioLink`
- Statut : **verifie en jeu : present**
- Role : Given the spell ID for an owned curio and its rarity, return a spell link style hyperlink for the curio spell, since they aren't items when learned
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : spellID: SpellIdentifier; rarity: CurioRarity
- Retours : curioLink: cstring
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_DelvesUI.GetCurioNodeForCompanion(curioType, companionID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : curioType: CurioType; companionID: number?
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetCurioRarityByTraitCondAccountElementID(traitCondAccountElementID) -> rarity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (DelvesCompanionConfiguration)
- Arguments : traitCondAccountElementID: number
- Retours : rarity: CurioRarity
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetCurrentDelvesSeasonNumber() -> seasonNumber`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesCompanionConfiguration)
- Retours : seasonNumber: number

### `C_DelvesUI.GetDelveEntranceBackgroundWidgetSetID() -> backgroundWidgetSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : backgroundWidgetSetID: number

### `C_DelvesUI.GetDelveEntranceDescriptionString() -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : description: string?

### `C_DelvesUI.GetDelveEntranceHeaderString() -> header`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : header: string?

### `C_DelvesUI.GetDelveEntranceMapID() -> mapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesDifficultyPicker)
- Retours : mapID: number

### `C_DelvesUI.GetDelveEntranceTiers() -> levelInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : levelInfo: table<TieredEntranceTierInfo>

### `C_DelvesUI.GetDelveEntranceTitleString() -> title`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : title: cstring?

### `C_DelvesUI.GetDelvesAffixSpellsForSeason() -> affixSpellIDs`
- Statut : **verifie en jeu : present**
- Retours : affixSpellIDs: table<number>

### `C_DelvesUI.GetDelvesFactionForSeason() -> factionID`
- Statut : **verifie en jeu : present**
- Retours : factionID: number

### `C_DelvesUI.GetDelvesMinRequiredLevel() -> minRequiredLevel`
- Statut : **verifie en jeu : present**
- Role : Players must be at or above the min level + offset to enter Delves. This function returns that min level.
- Usage dans l'UI Blizzard : 2 appels (DelvesDifficultyPicker)
- Retours : minRequiredLevel: number?

### `C_DelvesUI.GetFactionForCompanion(companionID) -> factionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration, EncounterJournal)
- Arguments : companionID: number?
- Retours : factionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetFlavorNodeForCompanion(companionID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : companionID: number?
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetFlavorNodeNameForCompanion(companionID) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesCompanionConfiguration)
- Arguments : companionID: number?
- Retours : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetLockedTextForCompanion(companionID) -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : companionID: number?
- Retours : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetModelSceneForCompanion(companionID) -> modelSceneID`
- Statut : **verifie en jeu : present**
- Arguments : companionID: number?
- Retours : modelSceneID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetPlayerCompanionPDEID(companionID) -> pdeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : companionID: number?
- Retours : pdeID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetRoleNodeForCompanion(companionID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (DelvesCompanionConfiguration)
- Arguments : companionID: number?
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetRoleSubtreeForCompanion(roleType, companionID) -> subTreeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (DelvesCompanionConfiguration)
- Arguments : roleType: CompanionRoleType; companionID: number?
- Retours : subTreeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetTieredEntranceOptionalAffixTraitTreeID() -> treeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : treeID: number?

### `C_DelvesUI.GetTieredEntrancePDEID() -> pdeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (DelvesDifficultyPicker)
- Retours : pdeID: number

### `C_DelvesUI.GetTieredEntranceType() -> entranceType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Retours : entranceType: TieredEntranceType

### `C_DelvesUI.GetTraitTreeForCompanion(companionID) -> treeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (DelvesCompanionConfiguration, EncounterJournal)
- Arguments : companionID: number?
- Retours : treeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetUnseenCuriosBySlotType(slotType, ownedCurioNodeIDs) -> unseenCurioNodeIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : slotType: CompanionConfigSlotTypes; ownedCurioNodeIDs: table<number>
- Retours : unseenCurioNodeIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.GetWorldTierDifficultyForActivePlayer() -> difficulty`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, FrameXMLUtil)
- Retours : difficulty: WorldTierDifficulty

### `C_DelvesUI.HasActiveDelve() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, DelvesDifficultyPicker)
- Retours : result: bool

### `C_DelvesUI.HasActiveLFGLair() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesDifficultyPicker, LFGUtil)
- Retours : result: bool

### `C_DelvesUI.HasActiveLair() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (DelvesDifficultyPicker)
- Retours : result: bool

### `C_DelvesUI.IsDelveEntranceTierEnabled(tier) -> isEnabled, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Arguments : tier: number
- Retours : isEnabled: bool; failureReason: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.IsEligibleForActiveDelveRewards(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.IsInLair() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : result: bool

### `C_DelvesUI.IsTraitTreeForCompanion(traitTreeID) -> isForCompanion`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : traitTreeID: number
- Retours : isForCompanion: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.RequestPartyEligibilityForDelveTiers(mapID)`
- Statut : **verifie en jeu : present**
- Role : Queries private party members to see what level they have unlocked for the Delve. Ineligible members are added to the tooltip of dropdown entries.
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Arguments : mapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.SaveSeenCuriosBySlotType(slotType, ownedCurioNodeIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesCompanionConfiguration)
- Arguments : slotType: CompanionConfigSlotTypes; ownedCurioNodeIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DelvesUI.SelectDelveEntranceTier(tier)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Arguments : tier: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTIVE_DELVE_DATA_UPDATE`
- Role : Signaled when SpellScript calls change the data for players/parties owning a delve or when the delve is shut down.
- Arguments : aucun documente

### `DELVE_ASSIST_ACTION`
- Role : Signaled when an assist action occurs in a delve.
- Arguments : data: DelveAssistActionData

### `DELVES_ACCOUNT_DATA_ELEMENT_CHANGED`
- Role : Signaled when player account data element(s) have changed. This drives curio ranks, and the UI should update when this is sent.
- Arguments : aucun documente

### `PARTY_ELIGIBILITY_FOR_DELVE_TIERS_CHANGED`
- Role : Signaled when responses come in from RequestPartyEligibilityForDelveTiers.
- Arguments : playerName: string; maxEligibleLevel: number

### `SHOW_DELVES_COMPANION_CONFIGURATION_UI`
- Role : Signaled when SpellScript indicates that a curio has been learned or upgraded. Will show the companion config UI.
- Arguments : aucun documente

### `WALK_IN_DATA_UPDATE`
- Role : Signaled when the player or a private party member join a new walk-in instance or when the instance is shut down.
- Arguments : aucun documente

## Types

### `CompanionRoleType` (Enumeration)
- Valeurs : Dps=0, Heal=1, Tank=2

### `CurioType` (Enumeration)
- Valeurs : Combat=0, Utility=1

### `TieredEntranceRewardType` (Enumeration)
- Valeurs : Item=0, Currency=1

### `TieredEntranceRewardInfo` (Structure)
- Champs : id: number; quantity: number; rewardType: TieredEntranceRewardType; context: ItemCreationContext

### `TieredEntranceTierInfo` (Structure)
- Champs : tier: number; suggestedILvl: number; overrideTooltipSpellID: number; unlocked: bool; tierDescription: string; rewards: table<TieredEntranceRewardInfo>; modifierUIWidgetSetID: number; lockedReason: string?; queueAsLFG: bool; difficultyID: number

