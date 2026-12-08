---
title: Ref API - C_LootJournal
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LootJournal` (namespace `C_LootJournal`) : 2 fonctions, 1 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LootJournal.GetItemSetItems(setID) -> items`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : setID: number
- Retours : items: table<LootJournalItemInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_LootJournal.GetItemSets(classID, specID) -> itemSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : classID: number?; specID: number?
- Retours : itemSets: table<LootJournalItemSetInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `LOOT_JOURNAL_ITEM_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `LootJournalItemInfo` (Structure)
- Champs : itemID: number; icon: fileID; invType: luaIndex

### `LootJournalItemSetInfo` (Structure)
- Champs : setID: number; itemLevel: number; name: cstring

