---
title: Ref API - C_LegendaryCrafting
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LegendaryCrafting` (namespace `C_LegendaryCrafting`) : 20 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LegendaryCrafting.CloseRuneforgeInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)

### `C_LegendaryCrafting.CraftRuneforgeLegendary(description)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : description: RuneforgeLegendaryCraftDescription
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeItemPreviewInfo(baseItem, runeforgePowerID, modifiers) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RuneforgeUI)
- Arguments : baseItem: ItemLocation; runeforgePowerID: number?; modifiers: table<number>?
- Retours : info: RuneforgeItemPreviewInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeLegendaryComponentInfo(runeforgeLegendary) -> componentInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : runeforgeLegendary: ItemLocation
- Retours : componentInfo: RuneforgeLegendaryComponentInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeLegendaryCost(baseItem) -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RuneforgeUI, ItemInteractionUI)
- Arguments : baseItem: ItemLocation
- Retours : cost: table<CurrencyCost>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeLegendaryCraftSpellID() -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RuneforgeUI)
- Retours : spellID: number

### `C_LegendaryCrafting.GetRuneforgeLegendaryCurrencies() -> currencies`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Retours : currencies: table<number>

### `C_LegendaryCrafting.GetRuneforgeLegendaryUpgradeCost(runeforgeLegendary, upgradeItem) -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RuneforgeUI)
- Arguments : runeforgeLegendary: ItemLocation; upgradeItem: ItemLocation
- Retours : cost: table<CurrencyCost>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeModifierInfo(baseItem, powerID, addedModifierIndex, modifiers) -> name, description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : baseItem: ItemLocation; powerID: number?; addedModifierIndex: luaIndex; modifiers: table<number>
- Retours : name: string; description: table<string>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgeModifiers() -> modifiedReagentItemIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RuneforgeUI)
- Retours : modifiedReagentItemIDs: table<number>

### `C_LegendaryCrafting.GetRuneforgePowerInfo(runeforgePowerID) -> power`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RuneforgeUI, FrameXMLUtil)
- Arguments : runeforgePowerID: number
- Retours : power: RuneforgePower
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgePowerSlots(runeforgePowerID) -> slotNames`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : runeforgePowerID: number
- Retours : slotNames: table<cstring>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgePowers(baseItem, filter) -> primaryRuneforgePowerIDs, otherRuneforgePowerIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : baseItem: ItemLocation?; filter: RuneforgePowerFilter?
- Retours : primaryRuneforgePowerIDs: table<number>; otherRuneforgePowerIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.GetRuneforgePowersByClassSpecAndCovenant(classID, specID, covenantID, filter) -> runeforgePowerIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RuneforgeUI, EncounterJournal)
- Arguments : classID: number?; specID: number?; covenantID: number?; filter: RuneforgePowerFilter?
- Retours : runeforgePowerIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.IsRuneforgeLegendary(item) -> isRuneforgeLegendary`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, RuneforgeUI)
- Arguments : item: ItemLocation
- Retours : isRuneforgeLegendary: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.IsRuneforgeLegendaryMaxLevel(runeforgeLegendary) -> isMaxLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RuneforgeUI, FrameXMLUtil)
- Arguments : runeforgeLegendary: ItemLocation
- Retours : isMaxLevel: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.IsUpgradeItemValidForRuneforgeLegendary(runeforgeLegendary, upgradeItem) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : runeforgeLegendary: ItemLocation; upgradeItem: ItemLocation
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.IsValidRuneforgeBaseItem(baseItem) -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (RuneforgeUI, FrameXMLUtil)
- Arguments : baseItem: ItemLocation
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.MakeRuneforgeCraftDescription(baseItem, runeforgePowerID, modifiers) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : baseItem: ItemLocation; runeforgePowerID: number; modifiers: table<number>
- Retours : description: RuneforgeLegendaryCraftDescription
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LegendaryCrafting.UpgradeRuneforgeLegendary(runeforgeLegendary, upgradeItem)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RuneforgeUI)
- Arguments : runeforgeLegendary: ItemLocation; upgradeItem: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `NEW_RUNEFORGE_POWER_ADDED`
- Arguments : powerID: number

### `RUNEFORGE_LEGENDARY_CRAFTING_CLOSED`
- Arguments : aucun documente

### `RUNEFORGE_LEGENDARY_CRAFTING_OPENED`
- Arguments : isUpgrade: bool

### `RUNEFORGE_POWER_INFO_UPDATED`
- Arguments : powerID: number

