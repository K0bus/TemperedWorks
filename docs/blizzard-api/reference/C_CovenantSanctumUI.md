---
title: Ref API - C_CovenantSanctumUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CovenantSanctumUI` (namespace `C_CovenantSanctumUI`) : 16 fonctions, 2 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CovenantSanctumUI.CanAccessReservoir() -> canAccess`
- Statut : **verifie en jeu : present**
- Retours : canAccess: bool

### `C_CovenantSanctumUI.CanDepositAnima() -> canDeposit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantSanctum)
- Retours : canDeposit: bool

### `C_CovenantSanctumUI.DepositAnima()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantSanctum)

### `C_CovenantSanctumUI.EndInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantSanctum, CovenantRenown)

### `C_CovenantSanctumUI.GetAnimaInfo() -> currencyID, maxDisplayableValue`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CovenantSanctum, AnimaDiversionUI)
- Retours : currencyID: number; maxDisplayableValue: number

### `C_CovenantSanctumUI.GetCurrentTalentTreeID() -> currentTalentTreeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantSanctum)
- Retours : currentTalentTreeID: number?

### `C_CovenantSanctumUI.GetFeatures() -> features`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantSanctum)
- Retours : features: table<CovenantSanctumFeatureInfo>

### `C_CovenantSanctumUI.GetRenownLevel() -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CovenantRenown, Soulbinds, LandingSoulbinds)
- Retours : level: number

### `C_CovenantSanctumUI.GetRenownLevels(covenantID) -> levels`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantToasts, CovenantRenown)
- Arguments : covenantID: number
- Retours : levels: table<CovenantSanctumRenownLevelInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CovenantSanctumUI.GetRenownRewardsForLevel(covenantID, renownLevel) -> rewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CovenantToasts, CovenantRenown)
- Arguments : covenantID: number; renownLevel: number
- Retours : rewards: table<CovenantSanctumRenownRewardInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CovenantSanctumUI.GetSanctumType() -> sanctumType`
- Statut : **verifie en jeu : present**
- Retours : sanctumType: GarrTalentFeatureSubtype?

### `C_CovenantSanctumUI.GetSoulCurrencies() -> currencyIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantSanctum)
- Retours : currencyIDs: table<number>

### `C_CovenantSanctumUI.HasMaximumRenown() -> hasMaxRenown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantRenown)
- Retours : hasMaxRenown: bool

### `C_CovenantSanctumUI.IsPlayerInRenownCatchUpMode() -> isInCatchUpMode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantRenown)
- Retours : isInCatchUpMode: bool

### `C_CovenantSanctumUI.IsWeeklyRenownCapped() -> isWeeklyCapped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantRenown)
- Retours : isWeeklyCapped: bool

### `C_CovenantSanctumUI.RequestCatchUpState()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantRenown)

## Evenements

### `COVENANT_RENOWN_CATCH_UP_STATE_UPDATE`
- Arguments : aucun documente

### `COVENANT_SANCTUM_RENOWN_LEVEL_CHANGED`
- Arguments : newRenownLevel: number; oldRenownLevel: number

## Types

### `CovenantSanctumFeatureInfo` (Structure)
- Champs : garrTalentTreeID: number; featureType: number; uiOrder: number

### `CovenantSanctumRenownLevelInfo` (Structure)
- Champs : level: number; locked: bool; isMilestone: bool; isCapstone: bool

### `CovenantSanctumRenownRewardInfo` (Structure)
- Champs : uiOrder: number; itemID: number?; spellID: number?; mountID: number?; transmogID: number?; transmogSetID: number?; titleMaskID: number?; garrFollowerID: number?; transmogIllusionSourceID: number?; icon: fileID?; name: cstring?; description: cstring?; toastDescription: cstring?

