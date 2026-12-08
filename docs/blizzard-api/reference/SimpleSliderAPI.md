---
title: Ref API - SimpleSliderAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleSliderAPI` (fonctions globales) : 19 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `Disable()`
- Statut : **verifie en jeu : present**

### `Enable()`
- Statut : **verifie en jeu : present**

### `GetMinMaxValues() -> minValue, maxValue`
- Statut : **verifie en jeu : present**
- Retours : minValue: number; maxValue: number

### `GetObeyStepOnDrag() -> isObeyStepOnDrag`
- Statut : **verifie en jeu : present**
- Retours : isObeyStepOnDrag: bool

### `GetOrientation() -> orientation`
- Statut : **verifie en jeu : present**
- Retours : orientation: Orientation

### `GetStepsPerPage() -> stepsPerPage`
- Statut : **verifie en jeu : present**
- Retours : stepsPerPage: number

### `GetThumbTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetValue() -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 80 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame, Settings_Shared)
- Retours : value: number

### `GetValueStep() -> valueStep`
- Statut : **verifie en jeu : present**
- Retours : valueStep: number

### `IsDraggingThumb() -> isDraggingThumb`
- Statut : **verifie en jeu : present**
- Retours : isDraggingThumb: bool

### `IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `SetEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinMaxValues(minValue, maxValue)`
- Statut : **verifie en jeu : present**
- Arguments : minValue: number; maxValue: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetObeyStepOnDrag(obeyStepOnDrag)`
- Statut : **verifie en jeu : present**
- Arguments : obeyStepOnDrag: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetOrientation(orientation)`
- Statut : **verifie en jeu : present**
- Arguments : orientation: Orientation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStepsPerPage(stepsPerPage)`
- Statut : **verifie en jeu : present**
- Arguments : stepsPerPage: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetThumbTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetValue(value, treatAsMouseEvent)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 78 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame, Settings_Shared)
- Arguments : value: number; treatAsMouseEvent: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetValueStep(valueStep)`
- Statut : **verifie en jeu : present**
- Arguments : valueStep: number
- Restrictions : SecretArguments=AllowedWhenUntainted

