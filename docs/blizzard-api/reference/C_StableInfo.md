---
title: Ref API - C_StableInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `StableInfo` (namespace `C_StableInfo`) : 17 fonctions, 5 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_StableInfo.BuyStableSlot()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_StableInfo.ClosePetStables()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StableUI)

### `C_StableInfo.GetActivePetList() -> activePets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StableUI)
- Retours : activePets: table<PetInfo>

### `C_StableInfo.GetAvailablePetSpecInfos() -> petSpecInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StableUI)
- Retours : petSpecInfos: table<PetSpecInfo>

### `C_StableInfo.GetNextStableSlotCost() -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StableUI, StaticPopup_Game)
- Retours : cost: number

### `C_StableInfo.GetNumActivePets() -> numActivePets`
- Statut : **verifie en jeu : present**
- Retours : numActivePets: number

### `C_StableInfo.GetNumStablePets() -> numStablePets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NewPlayerExperience)
- Retours : numStablePets: number

### `C_StableInfo.GetNumStableSlots() -> numSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (StableUI)
- Retours : numSlots: number

### `C_StableInfo.GetStablePetFoodTypes(index) -> foodTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, StableUI, UIPanels_Game)
- Arguments : index: luaIndex
- Retours : foodTypes: table<string>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StableInfo.GetStablePetInfo(index) -> petInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 15 appels (StableUI, FrameXML, Gamepad)
- Arguments : index: luaIndex
- Retours : petInfo: PetInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StableInfo.GetStabledPetList() -> stabledPets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StableUI)
- Retours : stabledPets: table<PetInfo>

### `C_StableInfo.IsAtStableMaster() -> isAtStableMaster`
- Statut : **verifie en jeu : present**
- Retours : isAtStableMaster: bool

### `C_StableInfo.IsBonusPetSlotAvailable() -> isAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StableUI)
- Retours : isAvailable: bool

### `C_StableInfo.IsPetFavorite(slot) -> isFavorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StableUI)
- Arguments : slot: luaIndex
- Retours : isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StableInfo.PickupStablePet(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (StableUI)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StableInfo.SetPetFavorite(slot, isFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StableUI)
- Arguments : slot: luaIndex; isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StableInfo.SetPetSlot(index, slot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StableUI)
- Arguments : index: luaIndex; slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PET_INFO_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PET_STABLE_CLOSED`
- Arguments : aucun documente

### `PET_STABLE_FAVORITES_UPDATED`
- Arguments : aucun documente

### `PET_STABLE_SHOW`
- Arguments : aucun documente

### `PET_STABLE_UPDATE`
- Arguments : aucun documente

## Types

### `PetInfo` (Structure)
- Champs : slotID: number; icon: fileID; name: string; level: number; familyName: string; specialization: string; type: string; petAbilities: table<number>; specAbilities: table<number>; displayID: number; isFavorite: bool; isExotic: bool; uiModelSceneID: number = 718; petNumber: number; creatureID: number; specID: number; loyaltyLevel: number; loyaltyName: string; happinessLevel: number; experience: number; experienceNeeded: number

### `PetSpecInfo` (Structure)
- Champs : specID: number; specIndex: luaIndex; specializationName: string

