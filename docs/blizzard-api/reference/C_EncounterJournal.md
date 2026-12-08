---
title: Ref API - C_EncounterJournal
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncounterJournal` (namespace `C_EncounterJournal`) : 22 fonctions, 3 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EncounterJournal.GetBaseDifficultyID(difficultyID) -> baseDifficultyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : difficultyID: number
- Retours : baseDifficultyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetDungeonEntrancesForMap(uiMapID) -> dungeonEntrances`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : dungeonEntrances: table<DungeonEntranceMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetEncounterJournalLink(linkType, ID, displayText, difficultyID) -> link`
- Statut : **verifie en jeu : present**
- Arguments : linkType: JournalLinkTypes; ID: number; displayText: string; difficultyID: number
- Retours : link: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetEncountersOnMap(uiMapID) -> encounters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (WorldMap, SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : encounters: table<EncounterJournalMapEncounterInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetInstanceForGameMap(mapID) -> journalInstanceID`
- Statut : **verifie en jeu : present**
- Role : GameMap as opposed to UIMap since we use a mapID not a uiMapID.
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, DelvesDifficultyPicker)
- Arguments : mapID: number
- Retours : journalInstanceID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetLootInfo(id) -> itemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : id: number
- Retours : itemInfo: EncounterJournalItemInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetLootInfoByIndex(index, encounterIndex) -> itemInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (EncounterJournal)
- Arguments : index: luaIndex; encounterIndex: luaIndex?
- Retours : itemInfo: EncounterJournalItemInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetSectionIconFlags(sectionID) -> iconFlags`
- Statut : **verifie en jeu : present**
- Role : Represents the icon indices for this EJ section.  An icon index can be used to arrive at texture coordinates for specific encounter types, e.g.: EncounterJournal_SetFlagIcon
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : sectionID: number
- Retours : iconFlags: table<number>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetSectionInfo(sectionID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (EncounterJournal)
- Arguments : sectionID: number
- Retours : info: EncounterJournalSectionInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.GetSlotFilter() -> filter`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Retours : filter: ItemSlotFilterType

### `C_EncounterJournal.InitalizeSelectedTier()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (EncounterJournal)

### `C_EncounterJournal.InstanceHasDifficultyID(difficultyID) -> hasDifficultyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : difficultyID: number
- Retours : hasDifficultyID: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.InstanceHasLoot(instanceID) -> hasLoot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : instanceID: number?
- Retours : hasLoot: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.IsEncounterComplete(journalEncounterID) -> isEncounterComplete`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Arguments : journalEncounterID: number
- Retours : isEncounterComplete: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.OnClose()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Restrictions : HasRestrictions

### `C_EncounterJournal.OnOpen()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Restrictions : HasRestrictions

### `C_EncounterJournal.ResetSlotFilter()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)

### `C_EncounterJournal.SetPreviewMythicPlusLevel(level)`
- Statut : **verifie en jeu : present**
- Arguments : level: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.SetPreviewPvpTier(tier)`
- Statut : **verifie en jeu : present**
- Arguments : tier: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.SetSlotFilter(filterSlot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Arguments : filterSlot: ItemSlotFilterType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.SetTab(tabIdx)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : tabIdx: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_EncounterJournal.StartArathiRPE()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)

## Evenements

### `EJ_DIFFICULTY_UPDATE`
- Arguments : difficultyID: number

### `EJ_LOOT_DATA_RECIEVED`
- Arguments : itemID: number?
- Restrictions : UniqueEvent

### `SHOW_JOURNEYS_UI`
- Role : Signaled when the UI needs to display the journeys dashboard at a specific faction.
- Arguments : factionID: number

## Types

### `ItemSlotFilterType` (Enumeration)
- Valeurs : Head=0, Neck=1, Shoulder=2, Cloak=3, Chest=4, Wrist=5, Hand=6, Waist=7, Legs=8, Feet=9, MainHand=10, OffHand=11, Finger=12, Trinket=13, Other=14, NoFilter=15

### `DungeonEntranceMapInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; description: cstring; atlasName: string; journalInstanceID: number

### `EncounterJournalItemInfo` (Structure)
- Champs : itemID: number; encounterID: number?; name: string?; itemQuality: string?; filterType: ItemSlotFilterType?; icon: fileID?; slot: string?; armorType: string?; link: string?; handError: bool?; weaponTypeError: bool?; displayAsPerPlayerLoot: bool?; displayAsVeryRare: bool?; displayAsExtremelyRare: bool?; displaySeasonID: number?

### `EncounterJournalMapEncounterInfo` (Structure)
- Champs : encounterID: number; mapX: number; mapY: number

### `EncounterJournalSectionInfo` (Structure)
- Champs : spellID: number; title: cstring; description: string?; headerType: number; abilityIcon: fileID; creatureDisplayID: number; uiModelSceneID: number; siblingSectionID: number?; firstChildSectionID: number?; filteredByDifficulty: bool; link: string; startsOpen: bool

