---
title: Ref API - C_TooltipInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TooltipInfo` (namespace `C_TooltipInfo`) : 82 fonctions, 3 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TooltipInfo.GetAchievementByID(achievementID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : achievementID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetAction(actionID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : actionID: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetArtifactItem() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetArtifactPowerByID(powerID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : powerID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetAzeriteEssence(essenceID, rank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : essenceID: number; rank: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetAzeriteEssenceSlot(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: AzeriteEssenceSlot
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetAzeritePower(itemID, itemLevel, powerID, owningItemLink) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : itemID: number; itemLevel: number; powerID: number; owningItemLink: cstring?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetBackpackToken(index) -> data`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetBagItem(bagIndex, slotIndex) -> data`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : bagIndex: BagIndex; slotIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetBagItemChild(bagIndex, slotIndex, equipSlotIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : bagIndex: BagIndex; slotIndex: luaIndex; equipSlotIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetBuybackItem(index) -> data`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetCompanionPet(petGUID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : petGUID: WOWGUID
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetConduit(conduitID, conduitRank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : conduitID: number; conduitRank: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetCurrencyByID(currencyID, amount) -> data`
- Statut : **verifie en jeu : present**
- Arguments : currencyID: number; amount: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetCurrencyToken(tokenIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : tokenIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetEnhancedConduit(conduitID, rank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : conduitID: number; rank: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetEquipmentSet(setID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : setID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetExistingSocketGem(index, toDestroy) -> data`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex; toDestroy: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetGuildBankItem(tab, slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : tab: luaIndex; slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetHeirloomByItemID(itemID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetHyperlink(hyperlink, optionalArg1, optionalArg2, hideVendorPrice) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : hyperlink: cstring; optionalArg1: number?; optionalArg2: number?; hideVendorPrice: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetInboxItem(messageIndex, attachmentIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : messageIndex: luaIndex; attachmentIndex: luaIndex?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetInstanceLockEncountersComplete(index) -> data`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetInventoryItem(unit, slot, hideUselessStats) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken; slot: luaIndex; hideUselessStats: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetInventoryItemByID(itemID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetItemByGUID(guid) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : guid: WOWGUID
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetItemByID(itemID, quality, itemContext, treasureContextLevel) -> data`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemID: number; quality: number?; itemContext: number?; treasureContextLevel: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetItemByItemModifiedAppearanceID(itemModifiedAppearanceID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemModifiedAppearanceID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetItemInteractionItem() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetItemKey(itemID, itemLevel, itemSuffix, requiredLevel) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number; itemLevel: number; itemSuffix: number; requiredLevel: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetLFGDungeonReward(dungeonID, lootIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : dungeonID: number; lootIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetLFGDungeonShortageReward(dungeonID, shortageSeverity, lootIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : dungeonID: number; shortageSeverity: luaIndex; lootIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetLootCurrency(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetLootItem(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetLootRollItem(id) -> data`
- Statut : **verifie en jeu : present**
- Arguments : id: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetMerchantCostItem(slot, costIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex; costIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetMerchantItem(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetMinimapMouseover() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetMountBySpellID(spellID, checkIndoors) -> data`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier; checkIndoors: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_TooltipInfo.GetOutfit(outfitID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : outfitID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetOwnedItemByID(itemID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetPetAction(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetPossession(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetPvpBrawl(isSpecial) -> data`
- Statut : **verifie en jeu : present**
- Arguments : isSpecial: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetPvpTalent(talentID, isInspect, groupIndex, talentIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : talentID: number; isInspect: bool?; groupIndex: luaIndex?; talentIndex: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestCurrency(type, currencyIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : type: cstring; currencyIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestItem(type, itemIndex, allowCollectionText) -> data`
- Statut : **verifie en jeu : present**
- Arguments : type: cstring; itemIndex: luaIndex; allowCollectionText: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestLogCurrency(type, currencyIndex, questID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : type: cstring; currencyIndex: luaIndex; questID: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestLogItem(type, itemIndex, questID, allowCollectionText) -> data`
- Statut : **verifie en jeu : present**
- Arguments : type: cstring; itemIndex: luaIndex; questID: number?; allowCollectionText: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestLogSpecialItem(questIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : questIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetQuestPartyProgress(questID, omitTitle, ignoreActivePlayer) -> data`
- Statut : **verifie en jeu : present**
- Arguments : questID: number; omitTitle: bool?; ignoreActivePlayer: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetRecipeRankInfo(recipeID, rank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : recipeID: number; rank: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetRecipeReagentItem(recipeSpellID, dataSlotIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : recipeSpellID: number; dataSlotIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetRecipeResultItem(recipeID, reagentInfos, recraftItemGUID, recipeLevel, overrideQualityID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : recipeID: number; reagentInfos: table<CraftingReagentInfo>?; recraftItemGUID: WOWGUID?; recipeLevel: luaIndex?; overrideQualityID: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetRecipeResultItemForOrder(recipeID, reagentInfos, orderID, recipeLevel, overrideQualityID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : recipeID: number; reagentInfos: table<CraftingReagentInfo>?; orderID: BigUInteger?; recipeLevel: luaIndex?; overrideQualityID: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetRuneforgeResultItem(itemGUID, itemLevel, powerID, modifiers) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemGUID: WOWGUID; itemLevel: number; powerID: number?; modifiers: table<number>?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetSendMailItem(attachmentIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : attachmentIndex: luaIndex?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetShapeshift(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetSlottedKeystone() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetSocketGem(index) -> data`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetSocketedItem() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetSocketedRelic(slotIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slotIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetSpellByID(spellID, isPet, showSubtext, dontOverride, difficultyID, isLink) -> data`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier; isPet: bool?; showSubtext: bool?; dontOverride: bool?; difficultyID: number?; isLink: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_TooltipInfo.GetTalent(talentID, isInspect, groupIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : talentID: number; isInspect: bool?; groupIndex: luaIndex?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetTotem(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetToyByItemID(itemID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetTradePlayerItem(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetTradeTargetItem(slot) -> data`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetTrainerService(serviceIndex) -> data`
- Statut : **verifie en jeu : present**
- Arguments : serviceIndex: luaIndex
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetTraitEntry(entryID, rank) -> data`
- Statut : **verifie en jeu : present**
- Arguments : entryID: number; rank: number?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetUnit(unit, hideStatus) -> data`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; hideStatus: bool?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetUnitAura(unitToken, index, filter) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUnitAuraByAuraInstanceID(unitToken, auraInstanceID, filter) -> data`
- Statut : **verifie en jeu : present**
- Role : Obtains aura info like other functions with the caveat that the filters will always at least include the typically mutually exclusive HELPFUL|HARMFUL regardless of what the argument value is set to
- Arguments : unitToken: UnitTokenRestrictedForAddOns; auraInstanceID: number; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUnitBuff(unitToken, index, filter) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUnitBuffByAuraInstanceID(unitToken, auraInstanceID, filter) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenRestrictedForAddOns; auraInstanceID: number; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUnitDebuff(unitToken, index, filter) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUnitDebuffByAuraInstanceID(unitToken, auraInstanceID, filter) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenRestrictedForAddOns; auraInstanceID: number; filter: AuraFilters?
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_TooltipInfo.GetUpgradeItem() -> data`
- Statut : **verifie en jeu : present**
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetWeeklyReward(itemDBID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : itemDBID: WeeklyRewardItemDBID
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipInfo.GetWorldCursor() -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Retours : data: TooltipData
- Restrictions : MayReturnNothing

### `C_TooltipInfo.GetWorldLootObject(unitTokenString) -> data`
- Statut : **verifie en jeu : present**
- Arguments : unitTokenString: cstring
- Retours : data: TooltipData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `HIDE_HYPERLINK_TOOLTIP`
- Arguments : aucun documente

### `SHOW_HYPERLINK_TOOLTIP`
- Arguments : hyperlink: string

### `TOOLTIP_DATA_UPDATE`
- Role : Sends an update to the UI that a sparse or cache lookup has resolved
- Arguments : dataInstanceID: number?
- Restrictions : UniqueEvent

