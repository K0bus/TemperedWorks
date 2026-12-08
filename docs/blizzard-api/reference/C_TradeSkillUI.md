---
title: Ref API - C_TradeSkillUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TradeSkillUI` (namespace `C_TradeSkillUI`) : 90 fonctions, 20 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TradeSkillUI.CanStoreEnchantInItem(itemGUID) -> canStore`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : itemGUID: WOWGUID
- Retours : canStore: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.CanTradeSkillShowCraftingUI(tradeSkillSpellID) -> canShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsBook, Professions)
- Arguments : tradeSkillSpellID: number
- Retours : canShow: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.CancelProfessionRespec()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_TradeSkillUI.CheckRespecNPC() -> canInteract`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : canInteract: bool

### `C_TradeSkillUI.CloseTradeSkill()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (Professions)

### `C_TradeSkillUI.ConfirmProfessionRespec()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_TradeSkillUI.CraftEnchant(recipeSpellID, numCasts, craftingReagents, itemTarget, applyConcentration)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number; numCasts: number = 1; craftingReagents: table<CraftingReagentInfo>?; itemTarget: ItemLocation?; applyConcentration: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.CraftRecipe(recipeSpellID, numCasts, craftingReagents, recipeLevel, orderID, applyConcentration)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsTemplates, Professions)
- Arguments : recipeSpellID: number; numCasts: number = 1; craftingReagents: table<CraftingReagentInfo>?; recipeLevel: luaIndex?; orderID: BigUInteger?; applyConcentration: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.CraftSalvage(recipeSpellID, numCasts, itemTarget, craftingReagents, applyConcentration)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number; numCasts: number = 1; itemTarget: ItemLocation; craftingReagents: table<CraftingReagentInfo>?; applyConcentration: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.DoesRecraftingRecipeAcceptItem(itemLocation, recipeID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLocation: ItemLocation; recipeID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetAllProfessionTradeSkillLines() -> skillLineID`
- Statut : **verifie en jeu : present**
- Retours : skillLineID: table<number>

### `C_TradeSkillUI.GetBaseProfessionInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ProfessionsTemplates, Tutorials, Professions)
- Retours : info: ProfessionInfo

### `C_TradeSkillUI.GetChildProfessionInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Professions, ProfessionsTemplates, FrameXMLUtil)
- Retours : info: ProfessionInfo

### `C_TradeSkillUI.GetChildProfessionInfos() -> infos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Retours : infos: table<ProfessionInfo>

### `C_TradeSkillUI.GetConcentrationCurrencyID(skillLineID) -> currencyType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : skillLineID: number
- Retours : currencyType: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetCraftableCount(recipeSpellID, recipeLevel) -> numAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number; recipeLevel: luaIndex?
- Retours : numAvailable: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetCraftingOperationInfo(recipeID, craftingReagents, allocationItemGUID, applyConcentration) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; craftingReagents: table<CraftingReagentInfo>; allocationItemGUID: WOWGUID?; applyConcentration: bool
- Retours : info: CraftingOperationInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetCraftingOperationInfoForOrder(recipeID, craftingReagents, orderID, applyConcentration) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; craftingReagents: table<CraftingReagentInfo>; orderID: BigUInteger; applyConcentration: bool
- Retours : info: CraftingOperationInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetCraftingReagentBonusText(recipeSpellID, craftingReagentIndex, craftingReagents, allocationItemGUID) -> bonusText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number; craftingReagentIndex: luaIndex; craftingReagents: table<CraftingReagentInfo>; allocationItemGUID: WOWGUID?
- Retours : bonusText: table<string>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetCraftingTargetItems(itemIDs) -> items`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : itemIDs: table<number>
- Retours : items: table<CraftingTargetItem>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetDependentReagents(reagent) -> reagents`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Arguments : reagent: CraftingReagent
- Retours : reagents: table<CraftingReagent>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetEnchantItems(recipeID, craftingReagents) -> items`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; craftingReagents: table<CraftingReagentInfo>?
- Retours : items: table<WOWGUID>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetFactionSpecificOutputItem(recipeSpellID) -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number
- Retours : itemID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetGatheringOperationInfo(recipeID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number
- Retours : info: GatheringOperationInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetHideUnownedFlags(recipeID) -> cannotModifyHideUnowned, alwaysShowUnowned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number
- Retours : cannotModifyHideUnowned: bool; alwaysShowUnowned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemCraftedQualityByItemInfo(itemInfo) -> quality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders, Professions)
- Arguments : itemInfo: ItemInfo
- Retours : quality: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemCraftedQualityInfo(itemInfo) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : info: CraftingQualityInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemReagentQualityByItemInfo(itemInfo) -> quality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemInfo: ItemInfo
- Retours : quality: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemReagentQualityInfo(itemInfo) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ProfessionsTemplates, AuctionHouseUI, ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : info: CraftingQualityInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemSlotModifications(itemGUID) -> slotMods`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : itemGUID: WOWGUID
- Retours : slotMods: table<CraftingItemSlotModification>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetItemSlotModificationsForOrder(orderID) -> slotMods`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : orderID: BigUInteger
- Retours : slotMods: table<CraftingItemSlotModification>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetOriginalCraftRecipeID(itemGUID) -> recipeID, skillLineAbilityID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates, ProfessionsCustomerOrders)
- Arguments : itemGUID: WOWGUID
- Retours : recipeID: number?; skillLineAbilityID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionByInventorySlot(slot) -> profession`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : slot: luaIndex
- Retours : profession: Profession?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionChildSkillLineID() -> skillLineID`
- Statut : **verifie en jeu : present**
- Retours : skillLineID: number

### `C_TradeSkillUI.GetProfessionForCursorItem() -> profession`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : profession: Profession?

### `C_TradeSkillUI.GetProfessionInfoByRecipeID(recipeID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : recipeID: number
- Retours : info: ProfessionInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLineID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsBook)
- Arguments : skillLineID: number
- Retours : info: ProfessionInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionInventorySlots() -> invSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Tutorials)
- Retours : invSlots: table<InventorySlots>

### `C_TradeSkillUI.GetProfessionNameForSkillLineAbility(skillLineAbilityID) -> professionNmae`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders)
- Arguments : skillLineAbilityID: number
- Retours : professionNmae: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionSkillLineID(profession) -> skillLineID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 15 appels (FrameXMLBase)
- Arguments : profession: Profession
- Retours : skillLineID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionSlots(profession) -> slots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : profession: Profession
- Retours : slots: table<luaIndex>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetProfessionSpells(professionID, skillLineID) -> knownSpells`
- Statut : **verifie en jeu : present**
- Arguments : professionID: number; skillLineID: number?
- Retours : knownSpells: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetQualitiesForRecipe(recipeID) -> qualityIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsCustomerOrders, Professions)
- Arguments : recipeID: number
- Retours : qualityIDs: table<number>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetReagentDifficultyText(craftingReagentIndex, craftingReagents) -> bonusText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : craftingReagentIndex: luaIndex; craftingReagents: table<CraftingReagentInfo>
- Retours : bonusText: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetReagentSlotStatus(mcrSlotID, recipeSpellID, skillLineAbilityID) -> locked, lockedReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : mcrSlotID: number; recipeSpellID: number; skillLineAbilityID: number
- Retours : locked: bool; lockedReason: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeDescription(recipeID, craftingReagents, allocationItemGUID) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; craftingReagents: table<CraftingReagentInfo>; allocationItemGUID: WOWGUID?
- Retours : description: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeInfo(recipeSpellID, recipeLevel) -> recipeInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 13 appels (Professions, ProfessionsTemplates, FrameXMLUtil)
- Arguments : recipeSpellID: number; recipeLevel: luaIndex?
- Retours : recipeInfo: TradeSkillRecipeInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(skillLineAbilityID, recipeLevel) -> recipeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineAbilityID: number; recipeLevel: luaIndex?
- Retours : recipeInfo: TradeSkillRecipeInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeItemQualityInfo(recipeID, quality) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 21 appels (ProfessionsTemplates, ProfessionsCustomerOrders, Professions)
- Arguments : recipeID: number; quality: number
- Retours : info: CraftingQualityInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeOutputItemData(recipeSpellID, reagents, allocationItemGUID, overrideQualityID, recraftOrderID) -> outputInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (ProfessionsTemplates, ProfessionsCustomerOrders)
- Arguments : recipeSpellID: number; reagents: table<CraftingReagentInfo>?; allocationItemGUID: WOWGUID?; overrideQualityID: number?; recraftOrderID: BigUInteger?
- Retours : outputInfo: CraftingRecipeOutputInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeQualityItemIDs(recipeSpellID) -> qualityItemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeSpellID: number
- Retours : qualityItemIDs: table<number>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeQualityReagentLink(recipeID, dataSlotIndex, qualityIndex) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; dataSlotIndex: luaIndex; qualityIndex: luaIndex
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeRequirements(recipeID) -> requirements`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsTemplates, Professions)
- Arguments : recipeID: number
- Retours : requirements: table<CraftingRecipeRequirement>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipeSchematic(recipeSpellID, isRecraft, recipeLevel) -> schematic`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : recipeSpellID: number; isRecraft: bool; recipeLevel: luaIndex?
- Retours : schematic: CraftingRecipeSchematic
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecipesTracked(isRecraft) -> recipeIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker)
- Arguments : isRecraft: bool
- Retours : recipeIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecraftItems(recipeID) -> items`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Arguments : recipeID: number?
- Retours : items: table<WOWGUID>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRecraftRemovalWarnings(itemGUID, replacedReagents) -> warnings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders, Professions)
- Arguments : itemGUID: WOWGUID; replacedReagents: table<CraftingReagent>
- Retours : warnings: table<cstring>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetRemainingRecasts() -> remaining`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : remaining: number

### `C_TradeSkillUI.GetSalvagableItemIDs(recipeID) -> itemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number
- Retours : itemIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetShowLearned() -> flag`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Retours : flag: bool

### `C_TradeSkillUI.GetShowUnlearned() -> flag`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsTemplates)
- Retours : flag: bool

### `C_TradeSkillUI.GetSkillLineForGear(itemInfo) -> skillLineID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Tutorials, ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : skillLineID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.GetSourceTypeFilter() -> sourceTypeFilter`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Retours : sourceTypeFilter: number

### `C_TradeSkillUI.GetTradeSkillDisplayName(skillLineID) -> professionDisplayName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Communities, FrameXML)
- Arguments : skillLineID: number
- Retours : professionDisplayName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.HasFavoriteOrderRecipes() -> hasFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Retours : hasFavorites: bool

### `C_TradeSkillUI.HasNoReagentCost(recipeID) -> hasNoReagentCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsTemplates, Professions)
- Arguments : recipeID: number
- Retours : hasNoReagentCost: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsEnchantTargetValid(recipeID, itemGUID, craftingReagents) -> valid`
- Statut : **verifie en jeu : present**
- Arguments : recipeID: number; itemGUID: WOWGUID; craftingReagents: table<CraftingReagentInfo>?
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsGuildTradeSkillsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Communities)
- Retours : enabled: bool

### `C_TradeSkillUI.IsNPCCrafting() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (ProfessionsTemplates, Professions)
- Retours : result: bool

### `C_TradeSkillUI.IsNearProfessionSpellFocus(profession) -> nearFocus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions)
- Arguments : profession: Profession
- Retours : nearFocus: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsOriginalCraftRecipeLearned(itemGUID) -> learned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsTemplates, FrameXMLUtil)
- Arguments : itemGUID: WOWGUID
- Retours : learned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecipeFirstCraft(recipeID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecipeInBaseSkillLine(recipeID) -> result`
- Statut : **verifie en jeu : present**
- Arguments : recipeID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecipeInSkillLine(recipeID, skillLineID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : recipeID: number; skillLineID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecipeProfessionLearned(recipeID) -> recipeProfessionLearned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : recipeID: number
- Retours : recipeProfessionLearned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecipeTracked(recipeID, isRecraft) -> tracked`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates, ProfessionsCustomerOrders)
- Arguments : recipeID: number; isRecraft: bool
- Retours : tracked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecraftItemEquipped(recraftItemGUID) -> isEquipped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : recraftItemGUID: WOWGUID
- Retours : isEquipped: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRecraftReagentValid(itemGUID, reagent) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Arguments : itemGUID: WOWGUID; reagent: CraftingReagent
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.IsRuneforging() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Professions, ProfessionsTemplates)
- Retours : result: bool

### `C_TradeSkillUI.OpenRecipe(recipeID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, ProfessionsTemplates)
- Arguments : recipeID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.OpenTradeSkill(skillLineID) -> opened`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (Professions, FrameXMLUtil, FrameXML)
- Arguments : skillLineID: number
- Retours : opened: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.RecraftLimitCategoryValid(reagent) -> recraftValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : reagent: CraftingReagent
- Retours : recraftValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.RecraftRecipe(itemGUID, craftingReagents, removedModifications, applyConcentration) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : itemGUID: WOWGUID; craftingReagents: table<CraftingReagentInfo>?; removedModifications: table<CraftingItemSlotModification>?; applyConcentration: bool?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.RecraftRecipeForOrder(orderID, itemGUID, craftingReagents, removedModifications, applyConcentration) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : orderID: BigUInteger; itemGUID: WOWGUID; craftingReagents: table<CraftingReagentInfo>?; removedModifications: table<CraftingItemSlotModification>?; applyConcentration: bool?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetOnlyShowAvailableForOrders(flag)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : flag: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetProfessionChildSkillLineID(skillLineID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Professions, FrameXMLUtil, FrameXML)
- Arguments : skillLineID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetRecipeTracked(recipeID, tracked, isRecraft)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (ProfessionsTemplates, ObjectiveTracker, ProfessionsCustomerOrders)
- Arguments : recipeID: number; tracked: bool; isRecraft: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetShowLearned(flag)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Arguments : flag: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetShowUnlearned(flag)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsTemplates)
- Arguments : flag: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TradeSkillUI.SetSourceTypeFilter(sourceTypeFilter)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : sourceTypeFilter: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CRAFTING_DETAILS_UPDATE`
- Arguments : aucun documente

### `NEW_RECIPE_LEARNED`
- Arguments : recipeID: number; recipeLevel: luaIndex?; baseRecipeID: number?

### `OBLITERUM_FORGE_PENDING_ITEM_CHANGED`
- Arguments : aucun documente

### `OPEN_RECIPE_RESPONSE`
- Arguments : recipeID: number; skillLineID: number; expansionSkillLineID: number

### `PROFESSION_RESPEC_CONFIRMATION`
- Arguments : skillName: cstring

### `TRACKED_RECIPE_UPDATE`
- Arguments : recipeID: number; tracked: bool

### `TRADE_SKILL_CLOSE`
- Arguments : aucun documente

### `TRADE_SKILL_CRAFT_BEGIN`
- Arguments : recipeSpellID: number

### `TRADE_SKILL_CRAFTING_REAGENT_BONUS_TEXT_UPDATED`
- Arguments : itemID: number

### `TRADE_SKILL_CURRENCY_REWARD_RESULT`
- Arguments : data: CraftingCurrencyResultData

### `TRADE_SKILL_DATA_SOURCE_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRADE_SKILL_DATA_SOURCE_CHANGING`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRADE_SKILL_DETAILS_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRADE_SKILL_FAVORITES_CHANGED`
- Arguments : isFavorite: bool; recipeSpellID: number
- Restrictions : UniqueEvent

### `TRADE_SKILL_ITEM_CRAFTED_RESULT`
- Arguments : data: CraftingItemResultData

### `TRADE_SKILL_ITEM_UPDATE`
- Arguments : itemGUID: WOWGUID

### `TRADE_SKILL_LIST_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRADE_SKILL_NAME_UPDATE`
- Arguments : aucun documente

### `TRADE_SKILL_SHOW`
- Arguments : aucun documente

### `UPDATE_TRADESKILL_CAST_STOPPED`
- Arguments : isScrapping: bool
- Restrictions : UniqueEvent

