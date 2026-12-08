---
title: Ref API - C_PetInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PetInfo` (namespace `C_PetInfo`) : 14 fonctions, 12 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PetInfo.CanPetEatItem(itemID) -> canEat`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : itemID: number
- Retours : canEat: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetInfo.GetPetFoodTypes() -> foodTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : foodTypes: table<string>

### `C_PetInfo.GetPetHappiness() -> happiness, damagePercentage, loyaltyRate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : happiness: number; damagePercentage: number; loyaltyRate: number
- Restrictions : MayReturnNothing

### `C_PetInfo.GetPetLoyalty() -> loyaltyName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : loyaltyName: string
- Restrictions : MayReturnNothing

### `C_PetInfo.GetPetTalentTree() -> talentTreeName`
- Statut : **verifie en jeu : present**
- Retours : talentTreeName: stringView
- Restrictions : MayReturnNothing

### `C_PetInfo.GetPetTamersForMap(uiMapID) -> petTamers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : petTamers: table<PetTamerMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetInfo.GetPetTrainingPoints() -> totalPoints, usedPoints`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TrainerUI)
- Retours : totalPoints: number; usedPoints: number

### `C_PetInfo.GetPetUIModelSceneID() -> modelSceneID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : modelSceneID: number

### `C_PetInfo.GetSpellForPetAction(actionID) -> spellID`
- Statut : **verifie en jeu : present**
- Arguments : actionID: number
- Retours : spellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetInfo.IsPetActionPassive(actionID) -> isPassive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : actionID: number
- Retours : isPassive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetInfo.IsPetOrderMoveToPending() -> isPetOrderMoveToPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Retours : isPetOrderMoveToPending: bool

### `C_PetInfo.PetAbandon(petNumber)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : petNumber: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetInfo.PetAssistMode()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `C_PetInfo.PetRename(name, petNumber, declensions)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeclensionFrame, StaticPopup_Game)
- Arguments : name: cstring; petNumber: number?; declensions: table<cstring>?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PET_ATTACK_START`
- Arguments : aucun documente

### `PET_ATTACK_STOP`
- Arguments : aucun documente

### `PET_BAR_HIDEGRID`
- Arguments : aucun documente

### `PET_BAR_SHOWGRID`
- Arguments : aucun documente

### `PET_BAR_UPDATE_COOLDOWN`
- Arguments : aucun documente

### `PET_DISMISS_START`
- Arguments : delay: number

### `PET_FORCE_NAME_DECLENSION`
- Arguments : name: cstring; petNumber: number?; declinedName1: cstring?; declinedName2: cstring?; declinedName3: cstring?; declinedName4: cstring?; declinedName5: cstring?

### `PET_ORDER_MOVE_TO_PENDING_CHANGED`
- Arguments : isPetOrderMoveToPending: bool

### `PET_UI_CLOSE`
- Arguments : aucun documente

### `RAISED_AS_GHOUL`
- Arguments : aucun documente

### `UPDATE_POSSESS_BAR`
- Arguments : aucun documente

### `UPDATE_VEHICLE_ACTIONBAR`
- Arguments : aucun documente

## Types

### `PetTamerMapInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; atlasName: string?; textureIndex: number?

