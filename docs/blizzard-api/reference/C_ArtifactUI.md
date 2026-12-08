---
title: Ref API - C_ArtifactUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ArtifactUI` (namespace `C_ArtifactUI`) : 62 fonctions, 10 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ArtifactUI.AddPower(powerID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : powerID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.ApplyCursorRelicToSlot(relicSlotIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.CanApplyArtifactRelic(relicItemID, onlyUnlocked) -> canApply`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : relicItemID: number; onlyUnlocked: bool
- Retours : canApply: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.CanApplyCursorRelicToSlot(relicSlotIndex) -> canApply`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Retours : canApply: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.CanApplyRelicItemIDToEquippedArtifactSlot(relicItemID, relicSlotIndex) -> canApply`
- Statut : **verifie en jeu : present**
- Arguments : relicItemID: number; relicSlotIndex: luaIndex
- Retours : canApply: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.CanApplyRelicItemIDToSlot(relicItemID, relicSlotIndex) -> canApply`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : relicItemID: number; relicSlotIndex: luaIndex
- Retours : canApply: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.CheckRespecNPC() -> canRespec`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Retours : canRespec: bool

### `C_ArtifactUI.Clear()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)

### `C_ArtifactUI.ClearForgeCamera()`
- Statut : **verifie en jeu : present**

### `C_ArtifactUI.ConfirmRespec()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)

### `C_ArtifactUI.DoesEquippedArtifactHaveAnyRelicsSlotted() -> hasAnyRelicsSlotted`
- Statut : **verifie en jeu : present**
- Retours : hasAnyRelicsSlotted: bool

### `C_ArtifactUI.GetAppearanceInfo(appearanceSetIndex, appearanceIndex) -> artifactAppearanceID, appearanceName, displayIndex, unlocked, failureDescription, uiCameraID, altHandCameraID, swatchColorR, swatchColorG, swatchColorB, modelOpacity, modelSaturation, obtainable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : appearanceSetIndex: number; appearanceIndex: number
- Retours : artifactAppearanceID: number; appearanceName: string; displayIndex: number; unlocked: bool; failureDescription: string?; uiCameraID: number; altHandCameraID: number?; swatchColorR: number; swatchColorG: number; swatchColorB: number; modelOpacity: number; modelSaturation: number; obtainable: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetAppearanceInfoByID(artifactAppearanceID) -> artifactAppearanceSetID, artifactAppearanceID, appearanceName, displayIndex, unlocked, failureDescription, uiCameraID, altHandCameraID, swatchColorR, swatchColorG, swatchColorB, modelOpacity, modelSaturation, obtainable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ArtifactUI)
- Arguments : artifactAppearanceID: number
- Retours : artifactAppearanceSetID: number; artifactAppearanceID: number; appearanceName: string; displayIndex: number; unlocked: bool; failureDescription: string?; uiCameraID: number; altHandCameraID: number?; swatchColorR: number; swatchColorG: number; swatchColorB: number; modelOpacity: number; modelSaturation: number; obtainable: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetAppearanceSetInfo(appearanceSetIndex) -> artifactAppearanceSetID, appearanceSetName, appearanceSetDescription, numAppearances`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : appearanceSetIndex: number
- Retours : artifactAppearanceSetID: number; appearanceSetName: string; appearanceSetDescription: string; numAppearances: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetArtifactArtInfo() -> artifactArtInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ArtifactUI)
- Retours : artifactArtInfo: ArtifactArtInfo
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetArtifactInfo() -> itemID, altItemID, name, icon, xp, pointsSpent, quality, artifactAppearanceID, appearanceModID, itemAppearanceID, altItemAppearanceID, altOnTop, tier`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ArtifactUI)
- Retours : itemID: number; altItemID: number?; name: string; icon: fileID; xp: number; pointsSpent: number; quality: number; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool; tier: ArtifactTiers
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetArtifactItemID() -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Retours : itemID: number
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetArtifactTier() -> tier`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ArtifactUI)
- Retours : tier: ArtifactTiers?

### `C_ArtifactUI.GetArtifactXPRewardTargetInfo(artifactCategoryID) -> name, icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ObjectiveTracker, UIPanels_Game, AdventureMap)
- Arguments : artifactCategoryID: number
- Retours : name: string; icon: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetCostForPointAtRank(rank, tier) -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StatusTrackingBar)
- Arguments : rank: number; tier: ArtifactTiers
- Retours : cost: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetEquippedArtifactArtInfo() -> artifactArtInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : artifactArtInfo: ArtifactArtInfo
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetEquippedArtifactInfo() -> itemID, altItemID, name, icon, xp, pointsSpent, quality, artifactAppearanceID, appearanceModID, itemAppearanceID, altItemAppearanceID, altOnTop, tier`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, StatusTrackingBar, UIPanels_Game)
- Retours : itemID: number; altItemID: number?; name: string; icon: fileID; xp: number; pointsSpent: number; quality: number; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool; tier: ArtifactTiers
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetEquippedArtifactItemID() -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Retours : itemID: number
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetEquippedArtifactNumRelicSlots(onlyUnlocked) -> numRelicSlots`
- Statut : **verifie en jeu : present**
- Arguments : onlyUnlocked: bool = False
- Retours : numRelicSlots: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetEquippedArtifactRelicInfo(relicSlotIndex) -> name, icon, slotTypeName, link`
- Statut : **verifie en jeu : present**
- Arguments : relicSlotIndex: luaIndex
- Retours : name: string; icon: fileID; slotTypeName: cstring; link: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetEquippedRelicLockedReason(relicSlotIndex) -> lockedReason`
- Statut : **verifie en jeu : present**
- Arguments : relicSlotIndex: luaIndex
- Retours : lockedReason: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetForgeRotation() -> forgeRotationX, forgeRotationY, forgeRotationZ`
- Statut : **verifie en jeu : present**
- Retours : forgeRotationX: number; forgeRotationY: number; forgeRotationZ: number

### `C_ArtifactUI.GetItemLevelIncreaseProvidedByRelic(itemLinkOrID) -> itemIevelIncrease`
- Statut : **verifie en jeu : present**
- Arguments : itemLinkOrID: ItemInfo
- Retours : itemIevelIncrease: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetMetaPowerInfo() -> spellID, powerCost, currentRank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Retours : spellID: number; powerCost: number; currentRank: number

### `C_ArtifactUI.GetNumAppearanceSets() -> numAppearanceSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Retours : numAppearanceSets: number

### `C_ArtifactUI.GetNumObtainedArtifacts() -> numObtainedArtifacts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Retours : numObtainedArtifacts: number

### `C_ArtifactUI.GetNumRelicSlots(onlyUnlocked) -> numRelicSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ArtifactUI)
- Arguments : onlyUnlocked: bool = False
- Retours : numRelicSlots: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPointsRemaining() -> pointsRemaining`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ArtifactUI, Game)
- Retours : pointsRemaining: number

### `C_ArtifactUI.GetPowerHyperlink(powerID) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : powerID: number
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPowerInfo(powerID) -> powerInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : powerID: number
- Retours : powerInfo: ArtifactPowerInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPowerLinks(powerID) -> linkingPowerID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : powerID: number
- Retours : linkingPowerID: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPowers() -> powerID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Retours : powerID: table<number>
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetPowersAffectedByRelic(relicSlotIndex) -> powerIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Retours : powerIDs: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPowersAffectedByRelicItemLink(relicItemInfo) -> powerIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : relicItemInfo: ItemInfo
- Retours : powerIDs: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetPreviewAppearance() -> artifactAppearanceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Retours : artifactAppearanceID: number?

### `C_ArtifactUI.GetRelicInfo(relicSlotIndex) -> name, icon, slotTypeName, link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Retours : name: string; icon: fileID; slotTypeName: cstring; link: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetRelicInfoByItemID(itemID) -> name, icon, slotTypeName, link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : itemID: number
- Retours : name: string; icon: fileID; slotTypeName: cstring; link: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetRelicLockedReason(relicSlotIndex) -> lockedReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Retours : lockedReason: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetRelicSlotType(relicSlotIndex) -> slotTypeName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : relicSlotIndex: luaIndex
- Retours : slotTypeName: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetRespecArtifactArtInfo() -> artifactArtInfo`
- Statut : **verifie en jeu : present**
- Retours : artifactArtInfo: ArtifactArtInfo
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetRespecArtifactInfo() -> itemID, altItemID, name, icon, xp, pointsSpent, quality, artifactAppearanceID, appearanceModID, itemAppearanceID, altItemAppearanceID, altOnTop, tier`
- Statut : **verifie en jeu : present**
- Retours : itemID: number; altItemID: number?; name: string; icon: fileID; xp: number; pointsSpent: number; quality: number; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool; tier: ArtifactTiers
- Restrictions : MayReturnNothing

### `C_ArtifactUI.GetRespecCost() -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Game)
- Retours : cost: number

### `C_ArtifactUI.GetTotalPowerCost(startingTrait, numTraits, artifactTier) -> totalArtifactPowerCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : startingTrait: luaIndex; numTraits: number; artifactTier: ArtifactTiers
- Retours : totalArtifactPowerCost: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.GetTotalPurchasedRanks() -> totalPurchasedRanks`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (ArtifactUI)
- Retours : totalPurchasedRanks: number

### `C_ArtifactUI.IsArtifactDisabled() -> artifactDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (ArtifactUI)
- Retours : artifactDisabled: bool

### `C_ArtifactUI.IsArtifactItem(itemLocation) -> isArtifact`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Tutorials)
- Arguments : itemLocation: ItemLocation
- Retours : isArtifact: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.IsAtForge() -> isAtForge`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ArtifactUI, FrameXML)
- Retours : isAtForge: bool

### `C_ArtifactUI.IsEquippedArtifactDisabled() -> artifactDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Retours : artifactDisabled: bool

### `C_ArtifactUI.IsEquippedArtifactMaxed() -> artifactMaxed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StatusTrackingBar)
- Retours : artifactMaxed: bool

### `C_ArtifactUI.IsMaxedByRulesOrEffect() -> isEffectivelyMaxed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ArtifactUI)
- Retours : isEffectivelyMaxed: bool

### `C_ArtifactUI.IsPowerKnown(powerID) -> known`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : powerID: number
- Retours : known: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.IsViewedArtifactEquipped() -> isViewedArtifactEquipped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ArtifactUI)
- Retours : isViewedArtifactEquipped: bool

### `C_ArtifactUI.SetAppearance(artifactAppearanceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Arguments : artifactAppearanceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.SetForgeCamera()`
- Statut : **verifie en jeu : present**

### `C_ArtifactUI.SetForgeRotation(forgeRotationX, forgeRotationY, forgeRotationZ)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI)
- Arguments : forgeRotationX: number; forgeRotationY: number; forgeRotationZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.SetPreviewAppearance(artifactAppearanceID)`
- Statut : **verifie en jeu : present**
- Role : Call without an argument to clear the preview.
- Usage dans l'UI Blizzard : 3 appels (ArtifactUI)
- Arguments : artifactAppearanceID: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ArtifactUI.ShouldSuppressForgeRotation() -> shouldSuppressForgeRotation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArtifactUI)
- Retours : shouldSuppressForgeRotation: bool

## Evenements

### `ARTIFACT_CLOSE`
- Arguments : aucun documente

### `ARTIFACT_ENDGAME_REFUND`
- Arguments : numRefundedPowers: number; refundedTier: ArtifactTiers; bagOrSlotIndex: luaIndex; slotIndex: luaIndex?

### `ARTIFACT_RELIC_FORGE_CLOSE`
- Arguments : aucun documente

### `ARTIFACT_RELIC_FORGE_PREVIEW_RELIC_CHANGED`
- Arguments : aucun documente

### `ARTIFACT_RELIC_FORGE_UPDATE`
- Arguments : aucun documente

### `ARTIFACT_RELIC_INFO_RECEIVED`
- Arguments : aucun documente

### `ARTIFACT_RESPEC_PROMPT`
- Arguments : aucun documente

### `ARTIFACT_TIER_CHANGED`
- Arguments : newTier: luaIndex; bagOrSlotIndex: luaIndex; slotIndex: luaIndex?

### `ARTIFACT_UPDATE`
- Arguments : newItem: bool

### `ARTIFACT_XP_UPDATE`
- Arguments : aucun documente

## Types

### `ArtifactAppearanceInfo` (Structure)
- Champs : artifactAppearanceID: number; appearanceName: string; displayIndex: number; unlocked: bool; failureDescription: string?; uiCameraID: number; altHandCameraID: number?; swatchColor: colorRGB; modelOpacity: number; modelSaturation: number; obtainable: bool

### `ArtifactAppearanceSetInfo` (Structure)
- Champs : artifactAppearanceSetID: number; appearanceSetName: string; appearanceSetDescription: string; numAppearances: number

### `ArtifactArtInfo` (Structure)
- Champs : textureKit: textureKit; titleName: string; titleColor: colorRGB; barConnectedColor: colorRGB; barDisconnectedColor: colorRGB; uiModelSceneID: number; spellVisualKitID: number

### `ArtifactInfo` (Structure)
- Champs : itemID: number; altItemID: number?; name: string; icon: fileID; xp: number; pointsSpent: number; quality: number; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool; tier: ArtifactTiers

### `ArtifactMetaPowerInfo` (Structure)
- Champs : spellID: number; powerCost: number; currentRank: number

### `ArtifactPowerInfo` (Structure)
- Champs : spellID: number; cost: number; currentRank: number; maxRank: number; bonusRanks: number; numMaxRankBonusFromTier: number; prereqsMet: bool; isStart: bool; isGoldMedal: bool; isFinal: bool; tier: luaIndex; position: vector2; offset: vector2?; linearIndex: luaIndex?

### `ArtifactRelicInfo` (Structure)
- Champs : name: string; icon: fileID; slotTypeName: cstring; link: string

