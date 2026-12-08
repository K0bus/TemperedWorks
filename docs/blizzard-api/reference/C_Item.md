---
title: Ref API - C_Item
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Item` (namespace `C_Item`) : 121 fonctions, 19 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Item.ActionBindsItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.BindEnchant()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.CanBeRefunded(itemLocation) -> canBeRefunded`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : itemLocation: ItemLocation
- Retours : canBeRefunded: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.CanItemTransmogAppearance(itemLoc) -> canTransmog, errorCode`
- Statut : **verifie en jeu : present**
- Arguments : itemLoc: ItemLocation
- Retours : canTransmog: bool; errorCode: TransmogOutfitSlotError
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.CanScrapItem(itemLoc) -> canBeScrapped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : canBeScrapped: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.CanViewItemPowers(itemLoc) -> isItemViewable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : itemLoc: ItemLocation
- Retours : isItemViewable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.ConfirmBindOnUse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.ConfirmDeleteItem(itemGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Item.ConfirmNoRefundOnUse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.ConfirmOnUse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.DeleteItem(itemGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (StaticPopup_Game)
- Arguments : itemGUID: WOWGUID
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemContainSpec(itemInfo, classID, specID) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo; classID: number; specID: number = 0
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemExist(emptiableItemLocation) -> itemExists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 23 appels (FrameXMLUtil, AuctionHouseUI, UIPanels_Game)
- Arguments : emptiableItemLocation: EmptiableItemLocation
- Retours : itemExists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemExistByID(itemInfo) -> itemExists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : itemExists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemMatchBonusTreeReplacement(itemLoc) -> matchesBonusTree`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : matchesBonusTree: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemMatchSpellItemCondition(itemLoc) -> matches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : matches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemMatchTargetEnchantingSpell(itemLoc) -> matchesTargetEnchantingSpell`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : matchesTargetEnchantingSpell: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DoesItemMatchTrackJump(itemLoc) -> matchesTrackJump`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : matchesTrackJump: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.DropItemOnUnit(unitGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, UIPanels_Game)
- Arguments : unitGUID: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.EndBoundTradeable(type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : type: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.EndRefund(type)`
- Statut : **verifie en jeu : present**
- Arguments : type: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.EquipItemByName(itemInfo, dstSlot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, FrameXML)
- Arguments : itemInfo: ItemInfo; dstSlot: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetAppliedItemTransmogInfo(itemLoc) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Arguments : itemLoc: ItemLocation
- Retours : info: ItemTransmogInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetBaseItemTransmogInfo(itemLoc) -> info`
- Statut : **verifie en jeu : present**
- Arguments : itemLoc: ItemLocation
- Retours : info: ItemTransmogInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetCurrentItemLevel(itemLocation) -> currentItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (RuneforgeUI, AuctionHouseUI, ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : currentItemLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetCurrentItemTransmogInfo(itemLoc) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemLoc: ItemLocation
- Retours : info: ItemTransmogInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetDelvePreviewItemLink(itemID, context) -> itemLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Arguments : itemID: number; context: ItemCreationContext
- Retours : itemLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetDelvePreviewItemQuality(itemID, context) -> itemQuality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DelvesDifficultyPicker)
- Arguments : itemID: number; context: ItemCreationContext
- Retours : itemQuality: ItemQuality
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetDetailedItemLevelInfo(itemInfo) -> actualItemLevel, previewLevel, sparseItemLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (WeeklyRewards, NewPlayerExperience, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : actualItemLevel: number; previewLevel: bool; sparseItemLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetFirstTriggeredSpellForItem(itemID, itemQuality) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : itemID: number; itemQuality: number
- Retours : spellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemChildInfo(itemInfo, slotID) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo; slotID: luaIndex?
- Retours : result: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemClassInfo(itemClassID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemClassID: number
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemConversionOutputIcon(itemLoc) -> icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)
- Arguments : itemLoc: ItemLocation
- Retours : icon: fileID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemCooldown(itemInfo) -> startTimeSeconds, durationSeconds, enableCooldownTimer`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemInfo: ItemInfo
- Retours : startTimeSeconds: number; durationSeconds: number; enableCooldownTimer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemCount(itemInfo, includeBank, includeUses, includeReagentBank, includeAccountBank) -> count`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 8 appels (UIPanels_Game, ItemUpgradeUI, FrameXMLUtil)
- Arguments : itemInfo: ItemInfo; includeBank: bool = False; includeUses: bool = False; includeReagentBank: bool = False; includeAccountBank: bool = False
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemCreationContext(itemInfo) -> itemID, creationContext`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : itemID: number; creationContext: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemFamily(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemGUID(itemLocation) -> itemGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (UIPanels_Game, ProfessionsTemplates, Professions)
- Arguments : itemLocation: ItemLocation
- Retours : itemGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemGem(hyperlink, index) -> gemName, gemLink`
- Statut : **verifie en jeu : present**
- Arguments : hyperlink: cstring; index: luaIndex
- Retours : gemName: string; gemLink: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemGemID(itemInfo, index) -> gemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo; index: luaIndex
- Retours : gemID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemID(itemLocation) -> itemID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 16 appels (FrameXMLUtil, FrameXML, AuctionHouseUI)
- Arguments : itemLocation: ItemLocation
- Retours : itemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemIDByGUID(itemGUID) -> itemID`
- Statut : **verifie en jeu : present**
- Arguments : itemGUID: WOWGUID
- Retours : itemID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemIDForItemInfo(itemInfo) -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : itemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemIcon(itemLocation) -> icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AuctionHouseUI, FrameXMLUtil, Gamepad)
- Arguments : itemLocation: ItemLocation
- Retours : icon: fileID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemIconByID(itemInfo) -> icon`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 17 appels (PerksProgram, HousingMarketCart, UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : icon: fileID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInfo(itemInfo) -> itemName, itemLink, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, sellPrice, classID, subclassID, bindType, expansionID, setID, isCraftingReagent, itemDescription`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 94 appels (UIPanels_Game, ChatFrameBase, FrameXML)
- Arguments : itemInfo: ItemInfo
- Retours : itemName: cstring; itemLink: cstring; itemQuality: ItemQuality; itemLevel: number; itemMinLevel: number; itemType: cstring; itemSubType: cstring; itemStackCount: number; itemEquipLoc: cstring; itemTexture: fileID; sellPrice: number; classID: number; subclassID: number; bindType: number; expansionID: number; setID: number?; isCraftingReagent: bool; itemDescription: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInfoInstant(itemInfo) -> itemID, itemType, itemSubType, itemEquipLoc, icon, classID, subClassID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 22 appels (UIPanels_Game, TransmogShared, StaticPopup_Game)
- Arguments : itemInfo: ItemInfo
- Retours : itemID: number; itemType: cstring; itemSubType: cstring; itemEquipLoc: cstring; icon: fileID; classID: number; subClassID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInventorySlotInfo(inventorySlot) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (AuctionHouseUI)
- Arguments : inventorySlot: InventoryType
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInventorySlotKey(inventorySlot) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : inventorySlot: InventoryType
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInventoryType(itemLocation) -> inventoryType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : inventoryType: InventoryType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemInventoryTypeByID(itemInfo) -> inventoryType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLGame, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : inventoryType: InventoryType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemLearnTransmogSet(itemInfo) -> setID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : setID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemLink(itemLocation) -> itemLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (AuctionHouseUI, RuneforgeUI, ItemButton)
- Arguments : itemLocation: ItemLocation
- Retours : itemLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemLinkByGUID(itemGUID) -> itemLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : itemGUID: WOWGUID
- Retours : itemLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemLocation(itemGUID) -> itemLocation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsTemplates, ProfessionsCustomerOrders, ObjectAPI)
- Arguments : itemGUID: WOWGUID
- Retours : itemLocation: ItemLocation?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemMaxStackSize(itemLocation) -> stackSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : stackSize: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemMaxStackSizeByID(itemInfo) -> stackSize`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (ProfessionsTemplates, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : stackSize: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemName(itemLocation) -> itemName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CooldownViewer, StaticPopup_Game, AuctionHouseUI)
- Arguments : itemLocation: ItemLocation
- Retours : itemName: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemNameByID(itemInfo) -> itemName`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 9 appels (SharedXMLGame, HousingMarketCart, HouseEditor)
- Arguments : itemInfo: ItemInfo
- Retours : itemName: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemNumAddedSockets(itemInfo) -> socketCount`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : socketCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemNumSockets(itemInfo) -> socketCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : socketCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemQuality(itemLocation) -> itemQuality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AuctionHouseUI, StaticPopup_Game, CooldownViewer)
- Arguments : itemLocation: ItemLocation
- Retours : itemQuality: ItemQuality?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemQualityByID(itemInfo) -> itemQuality`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (SharedXMLGame, AuctionHouseUI, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : itemQuality: ItemQuality?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemQualityColor(quality) -> colorRGBR, colorRGBG, colorRGBB, qualityString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (UIPanels_Game, WeeklyRewards, SharedTalentUI)
- Arguments : quality: ItemQuality
- Retours : colorRGBR: number; colorRGBG: number; colorRGBB: number; qualityString: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemSetInfo(setID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : setID: number
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemSpecInfo(itemInfo) -> specTable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : specTable: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemSpell(itemInfo) -> spellName, spellID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 7 appels (ChatFrameBase, UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : spellName: cstring; spellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemStatDelta(itemLink1, itemLink2) -> statTable`
- Statut : **verifie en jeu : present**
- Arguments : itemLink1: cstring; itemLink2: cstring
- Retours : statTable: LuaValueVariant
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemStats(itemLink) -> statTable`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemLink: cstring
- Retours : statTable: LuaValueVariant
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemSubClassInfo(itemClassID, itemSubClassID) -> subClassName, subClassUsesInvType`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemClassID: number; itemSubClassID: number
- Retours : subClassName: cstring; subClassUsesInvType: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemUniqueness(itemInfo) -> limitCategory, limitMax`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : limitCategory: number; limitMax: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemUniquenessByID(itemInfo) -> isUnique, limitCategoryName, limitCategoryCount, limitCategoryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemInfo: ItemInfo
- Retours : isUnique: bool; limitCategoryName: cstring?; limitCategoryCount: number?; limitCategoryID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetItemUpgradeInfo(itemInfo) -> itemUpgradeInfo`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : itemUpgradeInfo: ItemUpgradeInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetLimitedCurrencyItemInfo(itemInfo) -> name, icon, quantity, maxQuantity, totalEarned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : name: cstring; icon: fileID; quantity: number; maxQuantity: number; totalEarned: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetSetBonusesForSpecializationByItemID(specID, itemID) -> itemSetSpellIDs`
- Statut : **verifie en jeu : present**
- Arguments : specID: number; itemID: number
- Retours : itemSetSpellIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Item.GetStackCount(itemLocation) -> stackCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates, AuctionHouseUI, ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : stackCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.GetWeaponEnchantInfo(weaponSlot) -> enchants`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BuffFrame)
- Arguments : weaponSlot: WeaponSlot
- Retours : enchants: table<WeaponEnchantInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsAnimaItemByID(itemInfo) -> isAnimaItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : isAnimaItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsArtifactPowerItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsBound(itemLocation) -> isBound`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Arguments : itemLocation: ItemLocation
- Retours : isBound: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsBoundToAccountUntilEquip(itemLocation) -> isBoundToAccountUntilEquip`
- Statut : **verifie en jeu : present**
- Role : You can use IsItemBindToAccountUntilEquip instead if the item is not in your inventory
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemLocation: ItemLocation
- Retours : isBoundToAccountUntilEquip: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsConsumableItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsCorruptedItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsCosmeticItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsCurioItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns whether the item is a consumable curio that can be applied to a delves companion.
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsCurrentItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsDecorItem(itemInfo) -> isDecor`
- Statut : **verifie en jeu : present**
- Role : Returns whether the item is a consumable decor item.
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : isDecor: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsDressableItemByID(itemInfo) -> isDressableItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, PlayerChoice)
- Arguments : itemInfo: ItemInfo
- Retours : isDressableItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsEquippableItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, FrameXML, ChatFrameBase)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsEquippedItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, ChatFrameBase)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsEquippedItemType(type) -> result`
- Statut : **verifie en jeu : present**
- Arguments : type: cstring
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsHarmfulItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsHelpfulItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemBindToAccount(itemInfo) -> isItemBindToAccount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : itemInfo: ItemInfo
- Retours : isItemBindToAccount: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemBindToAccountUntilEquip(itemInfo) -> isItemBindToAccountUntilEquip`
- Statut : **verifie en jeu : present**
- Role : You can use IsBoundToAccountUntilEquip instead if the item exists in your inventory
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : isItemBindToAccountUntilEquip: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemConduit(itemLoc) -> isConduit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds, FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : isConduit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemConvertibleAndValidForPlayer(itemLoc) -> isItemConvertibleAndValidForPlayer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : isItemConvertibleAndValidForPlayer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemCorrupted(itemLoc) -> isCorrupted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemLoc: ItemLocation
- Retours : isCorrupted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemCorruptionRelated(itemLoc) -> isCorruptionRelated`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : itemLoc: ItemLocation
- Retours : isCorruptionRelated: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemCorruptionResistant(itemLoc) -> isCorruptionResistant`
- Statut : **verifie en jeu : present**
- Arguments : itemLoc: ItemLocation
- Retours : isCorruptionResistant: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemDataCached(itemLocation) -> isCached`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : isCached: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemDataCachedByID(itemInfo) -> isCached`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ArtifactUI, ObjectAPI)
- Arguments : itemInfo: ItemInfo
- Retours : isCached: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemGUIDInInventory(itemGUID) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates)
- Arguments : itemGUID: WOWGUID
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemInRange(itemInfo, targetToken) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemInfo: ItemInfo; targetToken: cstring
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemKeystoneByID(itemInfo) -> isKeystone`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (WeeklyRewards, FrameXMLUtil)
- Arguments : itemInfo: ItemInfo
- Retours : isKeystone: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsItemSpecificToPlayerClass(itemInfo) -> isItemSpecificToPlayerClass`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WeeklyRewards)
- Arguments : itemInfo: ItemInfo
- Retours : isItemSpecificToPlayerClass: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsLocked(itemLocation) -> isLocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Retours : isLocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsRelicItem(itemInfo) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns whether the item is a consumable relic  that can be applied to an artifact weapon.
- Usage dans l'UI Blizzard : 1 appels (ItemButton)
- Arguments : itemInfo: ItemInfo
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.IsUsableItem(itemInfo) -> usable, noMana`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : itemInfo: ItemInfo
- Retours : usable: bool; noMana: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.ItemHasRange(itemInfo) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemInfo: ItemInfo
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.LockItem(itemLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RuneforgeUI, AuctionHouseUI, ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.LockItemByGUID(itemGUID)`
- Statut : **verifie en jeu : present**
- Arguments : itemGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.PickupItem(itemInfo)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RestrictedAddOnEnvironment)
- Arguments : itemInfo: ItemInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.ReplaceEnchant()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.ReplaceTradeEnchant()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.ReplaceTradeskillEnchant()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Item.RequestLoadItemData(itemLocation)`
- Statut : **verifie en jeu : present**
- Arguments : itemLocation: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.RequestLoadItemDataByID(itemInfo)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemInfo: ItemInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.UnlockItem(itemLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RuneforgeUI, AuctionHouseUI, ObjectAPI)
- Arguments : itemLocation: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.UnlockItemByGUID(itemGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Arguments : itemGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Item.UseItemByName(itemInfo, target)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : itemInfo: ItemInfo; target: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTION_WILL_BIND_ITEM`
- Arguments : aucun documente

### `BIND_ENCHANT`
- Arguments : aucun documente

### `CHARACTER_ITEM_FIXUP_NOTIFICATION`
- Arguments : fixupVersion: number

### `CONFIRM_BEFORE_USE`
- Arguments : aucun documente

### `CONVERT_TO_BIND_TO_ACCOUNT_CONFIRM`
- Arguments : aucun documente

### `DELETE_ITEM_CONFIRM`
- Arguments : itemName: cstring; qualityID: number; bonding: number; questWarn: number; itemGUID: WOWGUID?

### `END_BOUND_TRADEABLE`
- Arguments : reason: cstring

### `GET_ITEM_INFO_RECEIVED`
- Arguments : itemID: number; success: bool

### `ITEM_CHANGED`
- Arguments : previousHyperlink: string; newHyperlink: string

### `ITEM_CONVERSION_DATA_READY`
- Arguments : itemGUID: WOWGUID

### `ITEM_COUNT_CHANGED`
- Arguments : itemID: number
- Restrictions : UniqueEvent

### `ITEM_DATA_LOAD_RESULT`
- Arguments : itemID: number; success: bool

### `MERCHANT_CONFIRM_TRADE_TIMER_REMOVAL`
- Arguments : itemLink: cstring

### `REPLACE_ENCHANT`
- Arguments : existingStr: cstring; replacementStr: cstring

### `REPLACE_TRADESKILL_ENCHANT`
- Arguments : existing: cstring; replacement: cstring

### `TRADE_REPLACE_ENCHANT`
- Arguments : existing: cstring; replacement: cstring

### `USE_BIND_CONFIRM`
- Arguments : aucun documente

### `USE_NO_REFUND_CONFIRM`
- Arguments : aucun documente

### `WEAPON_ENCHANT_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `ItemInfoResult` (Structure)
- Champs : itemName: cstring; itemLink: cstring; itemQuality: ItemQuality; itemLevel: number; itemMinLevel: number; itemType: cstring; itemSubType: cstring; itemStackCount: number; itemEquipLoc: cstring; itemTexture: fileID; sellPrice: number; classID: number; subclassID: number; bindType: number; expansionID: number; setID: number?; isCraftingReagent: bool; itemDescription: cstring

### `ItemUpgradeInfo` (Structure)
- Champs : currentLevel: number; maxLevel: number; maxItemLevel: number; trackString: cstring?; trackStringID: number?

### `WeaponEnchantInfo` (Structure)
- Champs : hasEnchant: bool; enchantType: ItemEnchantType; timeLeft: number; charges: number; enchantID: number; enchantIconID: number

