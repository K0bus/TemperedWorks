---
title: Ref API - C_Soulbinds
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Soulbinds` (namespace `C_Soulbinds`) : 39 fonctions, 13 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Soulbinds.ActivateSoulbind(soulbindID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.CanActivateSoulbind(soulbindID) -> result, errorDescription`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : soulbindID: number
- Retours : result: bool; errorDescription: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.CanModifySoulbind() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Soulbinds)
- Retours : result: bool

### `C_Soulbinds.CanResetConduitsInSoulbind(soulbindID) -> result, errorDescription`
- Statut : **verifie en jeu : present**
- Arguments : soulbindID: number
- Retours : result: bool; errorDescription: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.CanSwitchActiveSoulbindTreeBranch() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Retours : result: bool

### `C_Soulbinds.CloseUI()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)

### `C_Soulbinds.CommitPendingConduitsInSoulbind(soulbindID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.FindNodeIDActuallyInstalled(soulbindID, conduitID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number; conduitID: number
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.FindNodeIDAppearingInstalled(soulbindID, conduitID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : soulbindID: number; conduitID: number
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.FindNodeIDPendingInstall(soulbindID, conduitID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Soulbinds)
- Arguments : soulbindID: number; conduitID: number
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.FindNodeIDPendingUninstall(soulbindID, conduitID) -> nodeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Soulbinds)
- Arguments : soulbindID: number; conduitID: number
- Retours : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetActiveSoulbindID() -> soulbindID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Soulbinds, PTRFeedback, LandingSoulbinds)
- Retours : soulbindID: number

### `C_Soulbinds.GetConduitCollection(conduitType) -> collectionData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : conduitType: SoulbindConduitType
- Retours : collectionData: table<ConduitCollectionData>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitCollectionCount() -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Soulbinds)
- Retours : count: number

### `C_Soulbinds.GetConduitCollectionData(conduitID) -> collectionData`
- Statut : **verifie en jeu : present**
- Arguments : conduitID: number
- Retours : collectionData: ConduitCollectionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitCollectionDataAtCursor() -> collectionData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Soulbinds)
- Retours : collectionData: ConduitCollectionData?

### `C_Soulbinds.GetConduitCollectionDataByVirtualID(virtualID) -> collectionData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : virtualID: number
- Retours : collectionData: ConduitCollectionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitDisplayed(nodeID) -> conduitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Soulbinds)
- Arguments : nodeID: number
- Retours : conduitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitHyperlink(conduitID, rank) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : conduitID: number; rank: number
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitIDPendingInstall(nodeID) -> conduitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : nodeID: number
- Retours : conduitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitQuality(conduitID, rank) -> quality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : conduitID: number; rank: number
- Retours : quality: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitRank(conduitID) -> conduitRank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : conduitID: number
- Retours : conduitRank: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetConduitSpellID(conduitID, conduitRank) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : conduitID: number; conduitRank: number
- Retours : spellID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetInstalledConduitID(nodeID) -> conduitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Soulbinds)
- Arguments : nodeID: number
- Retours : conduitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetNode(nodeID) -> node`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : nodeID: number
- Retours : node: SoulbindNode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetSoulbindData(soulbindID) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Soulbinds, PTRFeedback, LandingSoulbinds)
- Arguments : soulbindID: number
- Retours : data: SoulbindData
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetSpecsAssignedToSoulbind(soulbindID) -> specIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number
- Retours : specIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.GetTree(treeID) -> tree`
- Statut : **verifie en jeu : present**
- Arguments : treeID: number
- Retours : tree: SoulbindTree
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.HasAnyInstalledConduitInSoulbind(soulbindID) -> result`
- Statut : **verifie en jeu : present**
- Arguments : soulbindID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.HasAnyPendingConduits() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Retours : result: bool

### `C_Soulbinds.HasPendingConduitsInSoulbind(soulbindID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.IsConduitInstalled(nodeID) -> result`
- Statut : **verifie en jeu : present**
- Arguments : nodeID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.IsConduitInstalledInSoulbind(soulbindID, conduitID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : soulbindID: number; conduitID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.IsItemConduitByItemInfo(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.IsNodePendingModify(nodeID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : nodeID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.IsUnselectedConduitPendingInSoulbind(soulbindID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : soulbindID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.ModifyNode(nodeID, conduitID, type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : nodeID: number; conduitID: number; type: SoulbindConduitTransactionType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.SelectNode(nodeID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Soulbinds.UnmodifyNode(nodeID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Soulbinds)
- Arguments : nodeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SOULBIND_ACTIVATED`
- Arguments : soulbindID: number

### `SOULBIND_CONDUIT_COLLECTION_CLEARED`
- Arguments : aucun documente

### `SOULBIND_CONDUIT_COLLECTION_REMOVED`
- Arguments : conduitID: number

### `SOULBIND_CONDUIT_COLLECTION_UPDATED`
- Arguments : collectionData: ConduitCollectionData

### `SOULBIND_CONDUIT_INSTALLED`
- Arguments : nodeID: number; data: SoulbindConduitData

### `SOULBIND_CONDUIT_UNINSTALLED`
- Arguments : nodeID: number; data: SoulbindConduitData

### `SOULBIND_FORGE_INTERACTION_ENDED`
- Arguments : aucun documente

### `SOULBIND_FORGE_INTERACTION_STARTED`
- Arguments : aucun documente

### `SOULBIND_NODE_LEARNED`
- Arguments : nodeID: number

### `SOULBIND_NODE_UNLEARNED`
- Arguments : nodeID: number

### `SOULBIND_NODE_UPDATED`
- Arguments : nodeID: number

### `SOULBIND_PATH_CHANGED`
- Arguments : aucun documente

### `SOULBIND_PENDING_CONDUIT_CHANGED`
- Arguments : nodeID: number; conduitID: number

## Types

### `ConduitCollectionData` (Structure)
- Champs : conduitID: number; conduitRank: number; conduitItemLevel: number; conduitType: SoulbindConduitType; conduitSpecSetID: number; conduitSpecIDs: table<number>; conduitSpecName: cstring?; covenantID: number?; conduitItemID: number

### `SoulbindConduitData` (Structure)
- Champs : conduitID: number; conduitRank: number

### `SoulbindData` (Structure)
- Champs : ID: number; covenantID: number; name: cstring; description: cstring; textureKit: textureKit; unlocked: bool; cvarIndex: luaIndex; tree: SoulbindTree; modelSceneData: SoulbindModelSceneData; activationSoundKitID: number; playerConditionReason: cstring?

### `SoulbindModelSceneData` (Structure)
- Champs : creatureDisplayInfoID: number; modelSceneActorID: number

### `SoulbindNode` (Structure)
- Champs : ID: number; row: number; column: number; icon: fileID; spellID: number; playerConditionReason: cstring?; conduitID: number; conduitRank: number; state: SoulbindNodeState; conduitType: SoulbindConduitType?; parentNodeIDs: table<number>; failureRenownRequirement: number?; socketEnhanced: bool?

### `SoulbindTree` (Structure)
- Champs : editable: bool; nodes: table<SoulbindNode>

