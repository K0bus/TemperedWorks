---
title: Ref API - C_Traits
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SharedTraits` (namespace `C_Traits`) : 53 fonctions, 15 evenements, 16 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Traits.CanEditConfig(configID) -> canEdit, errorMessage`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player can make changes to the specified talent config.
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, RemixArtifactUI)
- Arguments : configID: number
- Retours : canEdit: bool; errorMessage: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.CanPurchaseRank(configID, nodeID, nodeEntryID) -> canPurchase`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Professions, FrameXMLUtil, ExpansionLandingPage)
- Arguments : configID: number; nodeID: number; nodeEntryID: number
- Retours : canPurchase: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.CanRefundRank(configID, nodeID) -> canRefund`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number
- Retours : canRefund: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.CascadeRepurchaseRanks(configID, nodeID, entryID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number; entryID: number?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.ClearCascadeRepurchaseHistory(configID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedTalentUI)
- Arguments : configID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.CloseTraitSystemInteraction()`
- Statut : **verifie en jeu : present**

### `C_Traits.CommitConfig(configID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, DelvesCompanionConfiguration)
- Arguments : configID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.ConfigHasStagedChanges(configID) -> hasChanges`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Professions, RemixArtifactUI, LegacySystem)
- Arguments : configID: number
- Retours : hasChanges: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GenerateImportString(configID) -> importString`
- Statut : **verifie en jeu : present**
- Arguments : configID: number
- Retours : importString: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GenerateInspectImportString(target) -> importString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : target: cstring
- Retours : importString: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConditionInfo(configID, condID) -> condInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (DelvesCompanionConfiguration, SharedTalentUI)
- Arguments : configID: number; condID: number
- Retours : condInfo: TraitCondInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConfigIDBySystemID(systemID) -> configID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXMLUtil, SharedTalentUI, ExpansionLandingPage)
- Arguments : systemID: number
- Retours : configID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConfigIDByTreeID(treeID) -> configID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 13 appels (DelvesCompanionConfiguration, LegacySystem, GenericTraitUI)
- Arguments : treeID: number
- Retours : configID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConfigInfo(configID) -> configInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (PlayerSpells, SharedTalentUI)
- Arguments : configID: number
- Retours : configInfo: TraitConfigInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConfigVariationID(systemID) -> variationID`
- Statut : **verifie en jeu : present**
- Arguments : systemID: number
- Retours : variationID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetConfigsByType(configType) -> configIDs`
- Statut : **verifie en jeu : present**
- Arguments : configType: TraitConfigType
- Retours : configIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetDefinitionInfo(definitionID) -> definitionInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, DelvesCompanionConfiguration)
- Arguments : definitionID: number
- Retours : definitionInfo: TraitDefinitionInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetEntryInfo(configID, entryID) -> entryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (DelvesCompanionConfiguration, SharedTalentUI, Professions)
- Arguments : configID: number; entryID: number
- Retours : entryInfo: TraitEntryInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetGroupCurrencyInfo(configID, groupIDs) -> groupCurrencyInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number; groupIDs: table<number>
- Retours : groupCurrencyInfos: table<GroupCurrencyInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetGroupDisplayInfoByTreeID(treeID) -> displayInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : treeID: number
- Retours : displayInfos: table<TraitGroupDisplayInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetIncreasedTraitData(nodeID, entryID) -> itemName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI)
- Arguments : nodeID: number; entryID: number
- Retours : itemName: table<IncreasedTraitData>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetLoadoutSerializationVersion() -> serializationVersion`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells)
- Retours : serializationVersion: number

### `C_Traits.GetMaxAvailableTraitCurrency(traitCurrencyID, limitBySourcedMax) -> maxAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LegacySystem)
- Arguments : traitCurrencyID: number; limitBySourcedMax: bool
- Retours : maxAvailable: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetNodeCost(configID, nodeID) -> costs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedTalentUI, FrameXMLUtil, ExpansionLandingPage)
- Arguments : configID: number; nodeID: number
- Retours : costs: table<TraitCurrencyCost>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetNodeInfo(configID, nodeID) -> nodeInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 11 appels (DelvesCompanionConfiguration, SharedTalentUI, PlayerSpells)
- Arguments : configID: number; nodeID: number
- Retours : nodeInfo: TraitNodeInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetStagedChanges(configID) -> nodeIDsWithPurchases, nodeIDsWithRefunds, nodeIDsWithSelectionSwaps`
- Statut : **verifie en jeu : present**
- Role : Returns IDs of Trait Nodes with pending changes, grouped by the type of change; Returns nothing if there are no pending changes
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : configID: number
- Retours : nodeIDsWithPurchases: table<number>; nodeIDsWithRefunds: table<number>; nodeIDsWithSelectionSwaps: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetStagedChangesCost(configID) -> costs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number
- Retours : costs: table<TraitCurrencyCost>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetSubTreeInfo(configID, subTreeID) -> subTreeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, DelvesCompanionConfiguration)
- Arguments : configID: number; subTreeID: number
- Retours : subTreeInfo: TraitSubTreeInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetSystemIDByTreeID(treeID) -> systemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TieredEntranceTraits, DelvesDifficultyPicker)
- Arguments : treeID: number
- Retours : systemID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTraitCurrencyForAchievement(traitCurrencyID, achievementID) -> amount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LegacySystem)
- Arguments : traitCurrencyID: number; achievementID: number
- Retours : amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTraitCurrencyInfo(traitCurrencyID) -> flags, type, currencyTypesID, icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedTalentUI, RemixArtifactUI, ProfessionsTemplates)
- Arguments : traitCurrencyID: number
- Retours : flags: number; type: number; currencyTypesID: number?; icon: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTraitDescription(entryID, rank) -> description`
- Statut : **verifie en jeu : present**
- Arguments : entryID: number; rank: number
- Retours : description: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTraitSystemFlags(configID) -> flags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, RemixArtifactUI)
- Arguments : configID: number
- Retours : flags: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTraitSystemWidgetSetID(configID) -> uiWidgetSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, GenericTraitUI)
- Arguments : configID: number
- Retours : uiWidgetSetID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTreeCurrencyInfo(configID, treeID, excludeStagedChanges) -> treeCurrencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedTalentUI, LegacySystem, FrameXMLUtil)
- Arguments : configID: number; treeID: number; excludeStagedChanges: bool
- Retours : treeCurrencyInfo: table<TreeCurrencyInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTreeHash(treeID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : treeID: number
- Retours : result: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTreeInfo(configID, treeID) -> treeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedTalentUI, GenericTraitUI)
- Arguments : configID: number; treeID: number
- Retours : treeInfo: TraitTreeInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.GetTreeNodes(treeID) -> nodeIDs`
- Statut : **verifie en jeu : present**
- Role : Returns a list of nodeIDs, sorted ascending, for a given treeID. Contains nodes for all class specializations.
- Usage dans l'UI Blizzard : 10 appels (PlayerSpells, TieredEntranceTraits, SharedTalentUI)
- Arguments : treeID: number
- Retours : nodeIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Traits.HasValidInspectData() -> hasValidInspectData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (InspectUI)
- Retours : hasValidInspectData: bool

### `C_Traits.IsReadyForCommit() -> isReadyForCommit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedTalentUI, RemixArtifactUI, DelvesDifficultyPicker)
- Retours : isReadyForCommit: bool

### `C_Traits.PurchaseAllRanks(configID, nodeID, ignoreCost) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number; ignoreCost: bool
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.PurchaseRank(configID, nodeID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.RefundAllRanks(configID, nodeID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.RefundRank(configID, nodeID, clearEdges) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number; clearEdges: bool?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.ResetTree(configID, treeID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LegacySystem)
- Arguments : configID: number; treeID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.ResetTreeByCurrency(configID, treeID, traitCurrencyID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; treeID: number; traitCurrencyID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.RollbackConfig(configID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedTalentUI)
- Arguments : configID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.SetSelection(configID, nodeID, nodeEntryID, clearEdges) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesCompanionConfiguration)
- Arguments : configID: number; nodeID: number; nodeEntryID: number?; clearEdges: bool?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.StageConfig(configID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : configID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.TalentTestUnlearnSpells()`
- Statut : **verifie en jeu : present**

### `C_Traits.TryPurchaseAllRanks(configID, nodeID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.TryPurchaseToNode(configID, nodeID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Traits.TryRefundToNode(configID, nodeID, entryID) -> success`
- Statut : **verifie en jeu : present**
- Arguments : configID: number; nodeID: number; entryID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CONFIG_COMMIT_FAILED`
- Arguments : configID: number

### `TRAIT_COND_INFO_CHANGED`
- Arguments : condID: number

### `TRAIT_CONFIG_CREATED`
- Arguments : configInfo: TraitConfigInfo

### `TRAIT_CONFIG_DELETED`
- Arguments : configID: number

### `TRAIT_CONFIG_LIST_UPDATED`
- Arguments : aucun documente

### `TRAIT_CONFIG_UPDATED`
- Arguments : configID: number

### `TRAIT_NODE_CHANGED`
- Arguments : nodeID: number

### `TRAIT_NODE_CHANGED_PARTIAL`
- Arguments : ID: number; info: TraitNodeInfoPartial

### `TRAIT_NODE_ENTRY_UPDATED`
- Arguments : nodeEntryID: number

### `TRAIT_SUB_TREE_CHANGED`
- Arguments : subTreeID: number

### `TRAIT_SYSTEM_INTERACTION_STARTED`
- Arguments : treeID: number

### `TRAIT_SYSTEM_NPC_CLOSED`
- Arguments : aucun documente

### `TRAIT_TREE_CHANGED`
- Arguments : treeID: number

### `TRAIT_TREE_CURRENCY_INFO_UPDATED`
- Arguments : treeID: number

### `TRY_PURCHASE_TO_NODE_PARTIAL_SUCCESS`
- Arguments : nodeFinishedOn: number

## Types

### `GroupCurrencyInfo` (Structure)
- Champs : traitNodeGroupID: number; currencyInfos: table<TreeCurrencyInfo>

### `IncreasedTraitData` (Structure)
- Champs : itemNameIncreasing: string; itemQualityIncreasing: ItemQuality; numPointsIncreased: number

### `TraitCondInfo` (Structure)
- Champs : condID: number; ranksGranted: number?; isAlwaysMet: bool; isMet: bool; isGate: bool; isSufficient: bool; type: number; questID: number?; achievementID: number?; specSetID: number?; playerLevel: number?; traitCurrencyID: number?; spentAmountRequired: number?; tooltipFormat: string?; traitCondAccountElementID: number?

### `TraitConfigInfo` (Structure)
- Champs : ID: number; type: TraitConfigType; name: string; treeIDs: table<number>; usesSharedActionBars: bool

### `TraitCurrencyCost` (Structure)
- Champs : ID: number; amount: number

### `TraitDefinitionInfo` (Structure)
- Champs : spellID: number?; overrideName: string?; overrideSubtext: string?; overrideDescription: string?; overrideIcon: number?; overriddenSpellID: number?; subType: TraitDefinitionSubType?

### `TraitEntryInfo` (Structure)
- Champs : definitionID: number?; subTreeID: number?; type: TraitNodeEntryType; maxRanks: number; isAvailable: bool; isDisplayError: bool; conditionIDs: table<number>

### `TraitEntryRankInfo` (Structure)
- Champs : entryID: number; rank: number

### `TraitGateInfo` (Structure)
- Champs : topLeftNodeID: number; conditionID: number

### `TraitGroupDisplayInfo` (Structure)
- Champs : groupID: number; treeID: number; skillLineID: number; orderIndex: number; displayName: cstring; icon: number

### `TraitNodeInfo` (Structure)
- Champs : ID: number; posX: number; posY: number; flags: number; entryIDs: table<number>; entryIDsWithCommittedRanks: table<number>; canPurchaseRank: bool; canRefundRank: bool; isAvailable: bool; isVisible: bool; isDisplayError: bool; ranksPurchased: number; ranksIncreased: number; entryIDToRanksIncreased: LuaValueVariant; activeRank: number; currentRank: number; activeEntry: TraitEntryRankInfo?; nextEntry: TraitEntryRankInfo?; maxRanks: number; totalMaxRanks: number; type: TraitNodeType; visibleEdges: table<TraitOutEdgeInfo>; meetsEdgeRequirements: bool; groupIDs: table<number>; conditionIDs: table<number>; isCascadeRepurchasable: bool; cascadeRepurchaseEntryID: number?; subTreeID: number?; subTreeActive: bool?

### `TraitNodeInfoPartial` (Structure)
- Champs : canPurchaseRank: bool?; canRefundRank: bool?; isAvailable: bool?; isVisible: bool?; ranksPurchased: number?; activeRank: number?; currentRank: number?; meetsEdgeRequirements: bool?; isCascadeRepurchasable: bool?; activeEntryID: number?; subTreeActive: bool?

### `TraitOutEdgeInfo` (Structure)
- Champs : targetNode: number; type: number; visualStyle: number; isActive: bool

### `TraitSubTreeInfo` (Structure)
- Champs : ID: number; name: string?; description: string?; iconElementID: textureAtlas?; traitCurrencyID: number?; isActive: bool; subTreeSelectionNodeIDs: table<number>; posX: number; posY: number

### `TraitTreeInfo` (Structure)
- Champs : ID: number; gates: table<TraitGateInfo>; hideSingleRankNumbers: bool; cannotRefund: bool; rootNodeID: number?; uiTextureKit: textureKit; titleText: string?

### `TreeCurrencyInfo` (Structure)
- Champs : traitCurrencyID: number; quantity: number; maxQuantity: number?; spent: number; spentInTree: number?

