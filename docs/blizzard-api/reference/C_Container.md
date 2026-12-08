---
title: Ref API - C_Container
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Container` (namespace `C_Container`) : 47 fonctions, 17 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Container.CalculateTotalNumberOfFreeBagSlots() -> totalFreeSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (MailFrame, MainMenuBarBagButtons, UIPanels_Game)
- Retours : totalFreeSlots: number

### `C_Container.ContainerIDToInventoryID(containerID) -> inventoryID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, MainMenuBarBagButtons)
- Arguments : containerID: BagIndex
- Retours : inventoryID: luaIndex
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.ContainerRefundItemPurchase(containerIndex, slotIndex, isEquipped)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (StaticPopup_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; isEquipped: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetBackpackAutosortDisabled() -> isDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : isDisabled: bool

### `C_Container.GetBackpackSellJunkDisabled() -> isDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : isDisabled: bool

### `C_Container.GetBagName(bagIndex) -> name`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bagIndex: BagIndex
- Retours : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetBagSlotFlag(bagIndex, flag) -> isSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game)
- Arguments : bagIndex: BagIndex; flag: BagSlotFlags
- Retours : isSet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetBankAutosortDisabled() -> isDisabled`
- Statut : **verifie en jeu : present**
- Retours : isDisabled: bool

### `C_Container.GetContainerFreeSlots(containerIndex) -> freeSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : containerIndex: BagIndex
- Retours : freeSlots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemCooldown(containerIndex, slotIndex) -> startTime, duration, enable`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, HUDInventoryTemplates, FrameXML)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : startTime: number; duration: number; enable: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemDurability(containerIndex, slotIndex) -> durability, maxDurability`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : durability: number; maxDurability: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemEquipmentSetInfo(containerIndex, slotIndex) -> inSet, setList`
- Statut : **verifie en jeu : present**
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : inSet: bool; setList: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemID(containerIndex, slotIndex) -> containerID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game, Tutorials, NewPlayerExperience)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : containerID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemInfo(containerIndex, slotIndex) -> containerInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 33 appels (UIPanels_Game, Tutorials, NewPlayerExperience)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : containerInfo: ContainerItemInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemLink(containerIndex, slotIndex) -> itemLink`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, HUDInventoryTemplates, ChatFrameBase)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : itemLink: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemPurchaseCurrency(containerIndex, slotIndex, itemIndex, isEquipped) -> currencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; itemIndex: luaIndex; isEquipped: bool
- Retours : currencyInfo: ItemPurchaseCurrency
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemPurchaseInfo(containerIndex, slotIndex, isEquipped) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; isEquipped: bool
- Retours : info: ItemPurchaseInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemPurchaseItem(containerIndex, slotIndex, itemIndex, isEquipped) -> itemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; itemIndex: luaIndex; isEquipped: bool
- Retours : itemInfo: ItemPurchaseItem
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerItemQuestInfo(containerIndex, slotIndex) -> questInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : questInfo: ItemQuestInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerNumFreeSlots(bagIndex) -> numFreeSlots, bagFamily`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (MainMenuBarBagButtons, StoreUI, CatalogShop)
- Arguments : bagIndex: BagIndex
- Retours : numFreeSlots: number; bagFamily: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetContainerNumSlots(containerIndex) -> numSlots`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 14 appels (UIPanels_Game, NewPlayerExperience, Tutorials)
- Arguments : containerIndex: BagIndex
- Retours : numSlots: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.GetInsertItemsLeftToRight() -> isEnabled`
- Statut : **verifie en jeu : present**
- Retours : isEnabled: bool

### `C_Container.GetItemCooldown(itemID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : itemID: number
- Retours : startTime: number; duration: number; enable: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Container.GetMaxArenaCurrency() -> maxCurrency`
- Statut : **verifie en jeu : present**
- Retours : maxCurrency: number

### `C_Container.GetSortBagsRightToLeft() -> isEnabled`
- Statut : **verifie en jeu : present**
- Retours : isEnabled: bool

### `C_Container.HasContainerItem(containerIndex, slotIndex) -> hasItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : hasItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.IsBattlePayItem(containerIndex, slotIndex) -> isBattlePayItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : isBattlePayItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.IsContainerFiltered(containerIndex) -> isFiltered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, MainMenuBarBagButtons)
- Arguments : containerIndex: BagIndex
- Retours : isFiltered: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.PickupContainerItem(containerIndex, slotIndex)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 14 appels (UIPanels_Game, FrameXML, RestrictedAddOnEnvironment)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.PlayerHasHearthstone() -> itemID`
- Statut : **verifie en jeu : present**
- Retours : itemID: number?

### `C_Container.SetBackpackAutosortDisabled(disable)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : disable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetBackpackSellJunkDisabled(disable)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : disable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetBagPortraitTexture(texture, bagIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : texture: SimpleTexture; bagIndex: BagIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetBagSlotFlag(bagIndex, flag, isSet)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : bagIndex: BagIndex; flag: BagSlotFlags; isSet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetBankAutosortDisabled(disable)`
- Statut : **verifie en jeu : present**
- Arguments : disable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetInsertItemsLeftToRight(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetItemSearch(searchString)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanelTemplates)
- Arguments : searchString: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SetSortBagsRightToLeft(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.ShowContainerSellCursor(containerIndex, slotIndex)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SocketContainerItem(containerIndex, slotIndex) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SortAccountBankBags()`
- Statut : **verifie en jeu : present**

### `C_Container.SortBags()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)

### `C_Container.SortBank(bankType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.SortBankBags()`
- Statut : **verifie en jeu : present**

### `C_Container.SplitContainerItem(containerIndex, slotIndex, amount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.UseContainerItem(containerIndex, slotIndex, unitToken, bankType, reagentBankOpen)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game, HUDInventoryTemplates, FrameXML)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex; unitToken: UnitToken?; bankType: BankType?; reagentBankOpen: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Container.UseHearthstone() -> used`
- Statut : **verifie en jeu : present**
- Retours : used: bool

## Evenements

### `BAG_CLOSED`
- Arguments : bagID: BagIndex

### `BAG_CONTAINER_UPDATE`
- Arguments : aucun documente

### `BAG_NEW_ITEMS_UPDATED`
- Arguments : aucun documente

### `BAG_OPEN`
- Arguments : bagID: number

### `BAG_OVERFLOW_WITH_FULL_INVENTORY`
- Arguments : aucun documente

### `BAG_SLOT_FLAGS_UPDATED`
- Arguments : slot: number

### `BAG_UPDATE`
- Arguments : bagID: BagIndex

### `BAG_UPDATE_COOLDOWN`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `BAG_UPDATE_DELAYED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `EQUIP_BIND_REFUNDABLE_CONFIRM`
- Arguments : slot: number; itemLocation: ItemLocation

### `EQUIP_BIND_TRADEABLE_CONFIRM`
- Arguments : slot: number; itemLocation: ItemLocation

### `EXPAND_BAG_BAR_CHANGED`
- Arguments : expandBagBar: bool

### `INVENTORY_SEARCH_UPDATE`
- Arguments : aucun documente

### `ITEM_LOCK_CHANGED`
- Arguments : bagOrSlotIndex: BagIndex; slotIndex: luaIndex?

### `ITEM_LOCKED`
- Arguments : bagOrSlotIndex: BagIndex; slotIndex: luaIndex?

### `ITEM_UNLOCKED`
- Arguments : bagOrSlotIndex: BagIndex; slotIndex: luaIndex?

### `USE_COMBINED_BAGS_CHANGED`
- Arguments : useCombinedBags: bool

## Types

### `ContainerItemInfo` (Structure)
- Champs : iconFileID: fileID; stackCount: number; isLocked: bool; quality: ItemQuality?; isReadable: bool; hasLoot: bool; hyperlink: string; isFiltered: bool; hasNoValue: bool; itemID: number; isBound: bool; itemName: string

### `ItemPurchaseCurrency` (Structure)
- Champs : iconFileID: number?; currencyCount: number; name: cstring

### `ItemPurchaseInfo` (Structure)
- Champs : money: WOWMONEY; itemCount: number; refundSeconds: time_t; currencyCount: number; hasEnchants: bool

### `ItemPurchaseItem` (Structure)
- Champs : iconFileID: number?; itemCount: number; hyperlink: string

### `ItemQuestInfo` (Structure)
- Champs : isQuestItem: bool; questID: number?; isActive: bool

