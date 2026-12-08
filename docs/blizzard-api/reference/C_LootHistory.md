---
title: Ref API - C_LootHistory
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LootHistory` (namespace `C_LootHistory`) : 5 fonctions, 5 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LootHistory.GetAllEncounterInfos() -> infos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML)
- Retours : infos: table<EncounterLootInfo>

### `C_LootHistory.GetInfoForEncounter(encounterID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : encounterID: number
- Retours : info: EncounterLootInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LootHistory.GetLootHistoryTime() -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : time: number

### `C_LootHistory.GetSortedDropsForEncounter(encounterID) -> drops`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML)
- Arguments : encounterID: number
- Retours : drops: table<EncounterLootDropInfo>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LootHistory.GetSortedInfoForDrop(encounterID, lootListKey) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML)
- Arguments : encounterID: number; lootListKey: number
- Retours : info: EncounterLootDropInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LOOT_HISTORY_CLEAR_HISTORY`
- Arguments : aucun documente

### `LOOT_HISTORY_GO_TO_ENCOUNTER`
- Arguments : encounterID: number
- Restrictions : UniqueEvent

### `LOOT_HISTORY_ONE_HUNDRED_ROLL`
- Arguments : encounterID: number; lootListKey: number

### `LOOT_HISTORY_UPDATE_DROP`
- Arguments : encounterID: number; lootListKey: number
- Restrictions : UniqueEvent

### `LOOT_HISTORY_UPDATE_ENCOUNTER`
- Arguments : encounterID: number
- Restrictions : UniqueEvent

## Types

### `EncounterLootDropRollState` (Enumeration)
- Valeurs : NeedMainSpec=0, NeedOffSpec=1, Transmog=2, Greed=3, NoRoll=4, Pass=5

### `EncounterLootDropInfo` (Structure)
- Champs : lootListKey: number; itemHyperlink: string; playerRollState: EncounterLootDropRollState; currentLeader: EncounterLootDropRollInfo?; isTied: bool = False; winner: EncounterLootDropRollInfo?; allPassed: bool = False; rollInfos: table<EncounterLootDropRollInfo>; startTime: number; duration: number

### `EncounterLootDropRollInfo` (Structure)
- Champs : playerName: string; playerGUID: WOWGUID; playerClass: string; isSelf: bool; state: EncounterLootDropRollState; isWinner: bool = False; roll: number?

### `EncounterLootDrops` (Structure)
- Champs : encounterID: number; drops: table<EncounterLootDropInfo>

### `EncounterLootInfo` (Structure)
- Champs : encounterName: string; encounterID: number; startTime: number; duration: number

