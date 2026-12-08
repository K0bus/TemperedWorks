---
title: Ref API - C_ScrappingMachineUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ScrappingMachineUI` (namespace `C_ScrappingMachineUI`) : 11 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ScrappingMachineUI.CloseScrappingMachine()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)

### `C_ScrappingMachineUI.DropPendingScrapItemFromCursor(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Arguments : index: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ScrappingMachineUI.GetCurrentPendingScrapItemLocationByIndex(index) -> itemLoc`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Arguments : index: number
- Retours : itemLoc: ItemLocation
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ScrappingMachineUI.GetScrapSpellID() -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Retours : spellID: number

### `C_ScrappingMachineUI.GetScrappingMachineName() -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Retours : name: string
- Restrictions : MayReturnNothing

### `C_ScrappingMachineUI.HasScrappableItems() -> hasScrappableItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Retours : hasScrappableItems: bool

### `C_ScrappingMachineUI.RemoveAllScrapItems()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)

### `C_ScrappingMachineUI.RemoveCurrentScrappingItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)

### `C_ScrappingMachineUI.RemoveItemToScrap(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)
- Arguments : index: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ScrappingMachineUI.ScrapItems()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScrappingMachineUI)

### `C_ScrappingMachineUI.ValidateScrappingList()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ScrappingMachineUI)

## Evenements

### `SCRAPPING_MACHINE_ITEM_ADDED`
- Arguments : index: number

### `SCRAPPING_MACHINE_ITEM_REMOVED`
- Arguments : index: number

### `SCRAPPING_MACHINE_PENDING_ITEM_CHANGED`
- Arguments : aucun documente

### `SCRAPPING_MACHINE_SCRAPPING_FINISHED`
- Arguments : aucun documente

