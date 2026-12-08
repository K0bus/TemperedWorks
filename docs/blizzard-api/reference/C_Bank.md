---
title: Ref API - C_Bank
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Bank` (namespace `C_Bank`) : 26 fonctions, 7 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Bank.AreAnyBankTypesViewable() -> areAnyBankTypesViewable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : areAnyBankTypesViewable: bool

### `C_Bank.AutoDepositItemsIntoBank(bankType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.BankBagTypeAndIDToInvSlot(bankType, slotIndex) -> slot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType; slotIndex: luaIndex
- Retours : slot: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CanDepositMoney(bankType) -> canDepositMoney`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : canDepositMoney: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CanPurchaseBankTab(bankType) -> canPurchaseBankTab`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : canPurchaseBankTab: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CanUseBank(bankType) -> canUseBank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : canUseBank: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CanViewBank(bankType) -> canViewBank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : canViewBank: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CanWithdrawMoney(bankType) -> canWithdrawMoney`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : canWithdrawMoney: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.CloseBankFrame()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)

### `C_Bank.DepositMoney(bankType, amount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType; amount: WOWMONEY
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.DoesBankTypeSupportAutoDeposit(bankType) -> doesBankTypeSupportAutoDeposit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : doesBankTypeSupportAutoDeposit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.DoesBankTypeSupportMoneyTransfer(bankType) -> doesBankTypeSupportMoneyTransfer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : doesBankTypeSupportMoneyTransfer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchBankLockedReason(bankType) -> reason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : reason: BankLockedReason?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchDepositedMoney(bankType) -> amount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MoneyFrame)
- Arguments : bankType: BankType
- Retours : amount: WOWMONEY
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchMaxNumBankTabs(bankType) -> numPurchasedBankTabs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : numPurchasedBankTabs: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchNextPurchasableBankTabData(bankType) -> nextPurchasableTabData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : nextPurchasableTabData: PurchasableBankTabData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchNumPurchasedBankTabs(bankType) -> numPurchasedBankTabs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, UIPanels_Game)
- Arguments : bankType: BankType
- Retours : numPurchasedBankTabs: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchPurchasedBankTabData(bankType) -> purchasedBankTabData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : purchasedBankTabData: table<BankTabData>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchPurchasedBankTabIDs(bankType) -> purchasedBankTabIDs`
- Statut : **verifie en jeu : present**
- Arguments : bankType: BankType
- Retours : purchasedBankTabIDs: table<BagIndex>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.FetchViewableBankTypes() -> viewableBankTypes`
- Statut : **verifie en jeu : present**
- Retours : viewableBankTypes: table<BankType>

### `C_Bank.HasMaxBankTabs(bankType) -> hasMaxBankTabs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Retours : hasMaxBankTabs: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.IsItemAllowedInBankType(bankType, itemLocation) -> isItemAllowedInBankType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : bankType: BankType; itemLocation: ItemLocation
- Retours : isItemAllowedInBankType: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.PurchaseBankTab(bankType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : bankType: BankType
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Bank.ShouldUsePlayerBagsInBank() -> shouldUsePlayerBagsInBank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game)
- Retours : shouldUsePlayerBagsInBank: bool

### `C_Bank.UpdateBankTabSettings(bankType, tabID, tabName, tabIcon, depositFlags)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : bankType: BankType; tabID: BagIndex; tabName: cstring; tabIcon: cstring; depositFlags: BagSlotFlags
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Bank.WithdrawMoney(bankType, amount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : bankType: BankType; amount: WOWMONEY
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BANK_BAG_SLOT_FLAGS_UPDATED`
- Arguments : slot: number

### `BANK_TAB_SETTINGS_UPDATED`
- Arguments : bankType: BankType

### `BANK_TABS_CHANGED`
- Arguments : bankType: BankType

### `BANKFRAME_CLOSED`
- Arguments : aucun documente

### `BANKFRAME_OPENED`
- Arguments : aucun documente

### `PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED`
- Arguments : slot: number

### `PLAYERBANKSLOTS_CHANGED`
- Arguments : slot: number

## Types

### `BankLockedReason` (Enumeration)
- Valeurs : None=0, NoAccountInventoryLock=1, BankDisabled=2, BankConversionFailed=3

### `BankTabData` (Structure)
- Champs : ID: number; bankType: BankType; name: cstring; icon: fileID; depositFlags: BagSlotFlags; tabCleanupConfirmation: cstring; tabNameEditBoxHeader: cstring

### `PurchasableBankTabData` (Structure)
- Champs : tabCost: BigUInteger; canAfford: bool; purchasePromptTitle: cstring; purchasePromptBody: cstring; purchasePromptConfirmation: cstring

