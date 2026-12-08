---
title: Ref API - C_ItemInteraction
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ItemInteractionUI` (namespace `C_ItemInteraction`) : 10 fonctions, 2 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ItemInteraction.ClearPendingItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ItemInteractionUI)

### `C_ItemInteraction.CloseUI()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)

### `C_ItemInteraction.GetChargeInfo() -> chargeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemInteractionUI)
- Retours : chargeInfo: ItemInteractionChargeInfo

### `C_ItemInteraction.GetItemConversionCurrencyCost(item) -> conversionCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemInteractionUI)
- Arguments : item: ItemLocation
- Retours : conversionCost: ConversionCurrencyCost
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemInteraction.GetItemInteractionInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)
- Retours : info: ItemInteractionFrameInfo?

### `C_ItemInteraction.GetItemInteractionSpellId() -> spellId`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)
- Retours : spellId: number

### `C_ItemInteraction.InitializeFrame()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)

### `C_ItemInteraction.PerformItemInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemInteractionUI)
- Restrictions : HasRestrictions

### `C_ItemInteraction.Reset()`
- Statut : **verifie en jeu : present**

### `C_ItemInteraction.SetPendingItem(item) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ItemInteractionUI)
- Arguments : item: ItemLocation?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ITEM_INTERACTION_CHARGE_INFO_UPDATED`
- Arguments : aucun documente

### `ITEM_INTERACTION_ITEM_SELECTION_UPDATED`
- Arguments : itemLocation: ItemLocation?

## Types

### `ConversionCurrencyCost` (Structure)
- Champs : currencyID: number; amount: number

### `ItemInteractionChargeInfo` (Structure)
- Champs : newChargeAmount: number; rechargeRate: number; timeToNextCharge: number

### `ItemInteractionFrameInfo` (Structure)
- Champs : textureKit: textureKit; openSoundKitID: number; closeSoundKitID: number; titleText: string; tutorialText: string; buttonText: string; interactionType: UIItemInteractionType; flags: UIItemInteractionFlags; description: string?; buttonTooltip: string?; confirmationDescription: string?; slotTooltip: string?; cost: number?; currencyTypeId: number?; dropInSlotSoundKitId: number?

