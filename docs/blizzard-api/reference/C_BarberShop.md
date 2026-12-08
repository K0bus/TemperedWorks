---
title: Ref API - C_BarberShop
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `BarberShop` (namespace `C_BarberShop`) : 29 fonctions, 7 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_BarberShop.ApplyCustomizationChoices() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Retours : success: bool

### `C_BarberShop.Cancel()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (BarbershopUI)

### `C_BarberShop.ClearPreviewChoices(clearSavedChoices)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : clearSavedChoices: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.GetAvailableCustomizations() -> categories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PTRFeedback, BarbershopUI)
- Retours : categories: table<CharCustomizationCategory>
- Restrictions : MayReturnNothing

### `C_BarberShop.GetCurrentCameraZoom() -> zoomLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Retours : zoomLevel: number

### `C_BarberShop.GetCurrentCharacterData() -> characterData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (BarbershopUI, PTRFeedback)
- Retours : characterData: PlayerInfoCharacterData
- Restrictions : MayReturnNothing

### `C_BarberShop.GetCurrentCost() -> cost`
- Statut : **verifie en jeu : present**
- Retours : cost: number

### `C_BarberShop.GetViewingChrModel() -> chrModelID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Retours : chrModelID: number?

### `C_BarberShop.HasAlteredForm() -> hasAlteredForm`
- Statut : **verifie en jeu : present**
- Retours : hasAlteredForm: bool

### `C_BarberShop.HasAnyChanges() -> hasChanges`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Retours : hasChanges: bool

### `C_BarberShop.HasCustomizationFeature(featureMask) -> hasCustomizationFeature`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (BarbershopUI)
- Arguments : featureMask: ChrModelFeatureFlags
- Retours : hasCustomizationFeature: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.IsViewingAlteredForm() -> isViewingAlteredForm`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Retours : isViewingAlteredForm: bool

### `C_BarberShop.MarkCustomizationChoiceAsSeen(choiceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : choiceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.MarkCustomizationOptionAsSeen(optionID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : optionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.PreviewCustomizationChoice(optionID, choiceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : optionID: number; choiceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.RandomizeCustomizationChoices()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)

### `C_BarberShop.ResetCameraRotation()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)

### `C_BarberShop.ResetCustomizationChoices()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)

### `C_BarberShop.RotateCamera(diffDegrees)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : diffDegrees: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SaveSeenChoices()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)

### `C_BarberShop.SetCameraDistanceOffset(offset)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : offset: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetCameraZoomLevel(zoomLevel, keepCustomZoom)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : zoomLevel: number; keepCustomZoom: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetCustomizationChoice(optionID, choiceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : optionID: number; choiceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetModelDressState(dressedState)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : dressedState: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetSelectedSex(sex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : sex: UnitSex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetViewingAlteredForm(isViewingAlteredForm)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : isViewingAlteredForm: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetViewingChrModel(chrModelID, spellShapeshiftFormID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : chrModelID: number?; spellShapeshiftFormID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.SetViewingShapeshiftForm(shapeshiftFormID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : shapeshiftFormID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_BarberShop.ZoomCamera(zoomAmount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BarbershopUI)
- Arguments : zoomAmount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BARBER_SHOP_APPEARANCE_APPLIED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `BARBER_SHOP_CAMERA_VALUES_UPDATED`
- Arguments : aucun documente

### `BARBER_SHOP_CLOSE`
- Arguments : aucun documente

### `BARBER_SHOP_COST_UPDATE`
- Arguments : aucun documente

### `BARBER_SHOP_FORCE_CUSTOMIZATIONS_UPDATE`
- Arguments : aucun documente

### `BARBER_SHOP_OPEN`
- Arguments : aucun documente

### `BARBER_SHOP_RESULT`
- Arguments : success: bool

