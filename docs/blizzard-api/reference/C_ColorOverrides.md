---
title: Ref API - C_ColorOverrides
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ColorOverrides` (namespace `C_ColorOverrides`) : 6 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ColorOverrides.ClearColorOverrides()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)

### `C_ColorOverrides.GetColorForQuality(quality) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Colors)
- Arguments : quality: ItemQuality
- Retours : color: colorRGBA
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorOverrides.GetColorOverrideInfo(overrideType) -> overrideInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Colors, SettingsDefinitions_Frame)
- Arguments : overrideType: ColorOverride
- Retours : overrideInfo: ColorOverrideInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorOverrides.GetDefaultColorForQuality(quality) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Colors)
- Arguments : quality: ItemQuality
- Retours : color: colorRGBA
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorOverrides.RemoveColorOverride(overrideType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Arguments : overrideType: ColorOverride
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorOverrides.SetColorOverride(overrideType, color)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame)
- Arguments : overrideType: ColorOverride; color: colorRGBA
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `COLOR_OVERRIDE_UPDATED`
- Arguments : overrideType: ColorOverride

### `COLOR_OVERRIDES_RESET`
- Arguments : aucun documente

## Types

### `ColorOverrideInfo` (Structure)
- Champs : overrideType: ColorOverride; overrideColor: colorRGB; overrideColorString: string

