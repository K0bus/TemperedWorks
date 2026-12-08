---
title: Ref API - C_PetJournal
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PetJournalInfo` (namespace `C_PetJournal`) : 25 fonctions, 15 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PetJournal.ClearHoveredBattlePet()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

### `C_PetJournal.ClearSearchFilter()`
- Statut : **verifie en jeu : present**

### `C_PetJournal.DismissSummonedPet(petID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : petID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetDisplayIDByIndex(speciesID, index) -> displayID`
- Statut : **verifie en jeu : present**
- Arguments : speciesID: number; index: luaIndex
- Retours : displayID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetDisplayProbabilityByIndex(speciesID, index) -> displayProbability`
- Statut : **verifie en jeu : present**
- Arguments : speciesID: number; index: luaIndex
- Retours : displayProbability: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetNonBattlePetLinkByIndex(index) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Arguments : index: luaIndex
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetNumDisplays(speciesID) -> numDisplays`
- Statut : **verifie en jeu : present**
- Arguments : speciesID: number
- Retours : numDisplays: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetNumPetsInJournal(creatureID) -> maxAllowed, numPets`
- Statut : **verifie en jeu : present**
- Arguments : creatureID: number
- Retours : maxAllowed: number; numPets: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetOwnedPetIDs() -> ownedPetIDs`
- Statut : **verifie en jeu : present**
- Retours : ownedPetIDs: table<WOWGUID>

### `C_PetJournal.GetPetAbilityInfo(abilityID) -> name, icon, petType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Collections, PetBattleUI)
- Arguments : abilityID: number
- Retours : name: string; icon: fileID; petType: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetPetAbilityListTable(speciesID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PetBattleUI)
- Arguments : speciesID: number
- Retours : info: table<PetAbilityLevelInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetPetInfoTableByPetID(petID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Arguments : petID: WOWGUID
- Retours : info: PetJournalPetInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetPetInfoTableBySpeciesID(speciesID) -> petInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : speciesID: number
- Retours : petInfo: PetJournalPetInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetPetLoadOutInfo(slot) -> petID, ability1ID, ability2ID, ability3ID, locked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, SharedMapDataProviders)
- Arguments : slot: luaIndex
- Retours : petID: WOWGUID?; ability1ID: number; ability2ID: number; ability3ID: number; locked: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetPetSummonInfo(battlePetGUID) -> isSummonable, error, errorText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : battlePetGUID: WOWGUID
- Retours : isSummonable: bool; error: PetJournalError; errorText: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.GetSearchFilter() -> filterText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : filterText: cstring

### `C_PetJournal.HasFavoritePets() -> hasFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : hasFavorites: bool

### `C_PetJournal.IsCurrentlySummoned(petID) -> isSummoned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Arguments : petID: WOWGUID
- Retours : isSummoned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.IsUsingDefaultFilters() -> isUsingDefaultFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : isUsingDefaultFilters: bool

### `C_PetJournal.PetIsSummonable(battlePetGUID) -> isSummonable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : battlePetGUID: WOWGUID
- Retours : isSummonable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.PetUsesRandomDisplay(speciesID) -> usesRandomDisplay`
- Statut : **verifie en jeu : present**
- Arguments : speciesID: number
- Retours : usesRandomDisplay: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.SetDefaultFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)

### `C_PetJournal.SetHoveredBattlePet(battlePetGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : battlePetGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.SetSearchFilter(filterText)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (HouseEditor, Collections)
- Arguments : filterText: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetJournal.SpellTargetBattlePet(battlePetGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections)
- Arguments : battlePetGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BATTLEPET_FORCE_NAME_DECLENSION`
- Arguments : name: cstring; battlePetGUID: WOWGUID

### `COMPANION_LEARNED`
- Arguments : aucun documente

### `COMPANION_UNLEARNED`
- Arguments : aucun documente

### `COMPANION_UPDATE`
- Arguments : companionType: cstring?

### `NEW_PET_ADDED`
- Arguments : battlePetGUID: WOWGUID

### `PET_JOURNAL_AUTO_SLOTTED_PET`
- Arguments : slotIndex: number; battlePetGUID: WOWGUID

### `PET_JOURNAL_CAGE_FAILED`
- Arguments : aucun documente

### `PET_JOURNAL_LIST_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PET_JOURNAL_NEW_BATTLE_SLOT`
- Arguments : aucun documente

### `PET_JOURNAL_PET_DELETED`
- Arguments : battlePetGUID: WOWGUID

### `PET_JOURNAL_PET_RESTORED`
- Arguments : battlePetGUID: WOWGUID

### `PET_JOURNAL_PET_REVOKED`
- Arguments : battlePetGUID: WOWGUID

### `PET_JOURNAL_PETS_HEALED`
- Arguments : aucun documente

### `PET_JOURNAL_TRAP_LEVEL_SET`
- Arguments : trapLevel: number

### `UPDATE_SUMMONPETS_ACTION`
- Arguments : aucun documente

## Types

### `PetJournalError` (Enumeration)
- Valeurs : None=0, PetIsDead=1, JournalIsLocked=2, InvalidFaction=3, NoFavoritesToSummon=4, NoValidRandomSummon=5

### `PetAbilityLevelInfo` (Structure)
- Champs : abilityID: number; level: number

### `PetJournalPetInfo` (Structure)
- Champs : speciesID: number; customName: cstring?; petLevel: number?; xp: number?; maxXP: number?; displayID: number?; isFavorite: bool?; icon: fileID; petType: luaIndex; creatureID: number; name: cstring?; sourceText: cstring; description: cstring; isWild: bool?; canBattle: bool; tradable: bool; unique: bool; obtainable: bool; canAttachToDecor: bool; creatureModelScale: number?

