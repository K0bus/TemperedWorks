---
title: Ref API - C_AuraContainerUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AuraContainerUtil` (namespace `C_AuraContainerUtil`) : 10 fonctions, 0 evenements, 15 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AuraContainerUtil.ProcessAuraTooltipBackdropOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: AuraContainerTooltipBackdropOptions
- Retours : result: AuraContainerTooltipBackdropOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessAuraTooltipNineSliceOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: AuraContainerTooltipNineSliceOptions
- Retours : result: AuraContainerTooltipNineSliceOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessAuraTooltipTextureSliceOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: AuraContainerTooltipTextureSliceOptions
- Retours : result: AuraContainerTooltipTextureSliceOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonApplicationBarOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonApplicationBarOptions
- Retours : result: CustomAuraButtonApplicationBarOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonApplicationCountOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonApplicationCountOptions?
- Retours : result: CustomAuraButtonApplicationCountOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonCasterNameOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonCasterNameOptions?
- Retours : result: CustomAuraButtonCasterNameOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonDispelTypeTextOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonDispelTypeTextOptions?
- Retours : result: CustomAuraButtonDispelTypeTextOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonDispelTypeTextureOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonDispelTypeTextureOptions?
- Retours : result: CustomAuraButtonDispelTypeTextureOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonDurationBarOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonDurationBarOptions?
- Retours : result: CustomAuraButtonDurationBarOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuraContainerUtil.ProcessCustomAuraButtonDurationTextOptions(options) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : options: CustomAuraButtonDurationTextOptions?
- Retours : result: CustomAuraButtonDurationTextOptions
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `AuraContainerTooltipAnchorOffsets` (Structure)
- Champs : left: number = 0; right: number = 0; top: number = 0; bottom: number = 0

### `AuraContainerTooltipBackdropInfo` (Structure)
- Champs : bgFile: TextureAssetDisk?; edgeFile: TextureAssetDisk?; edgeSize: number?; insets: AuraContainerTooltipBackdropInsets?; tile: bool?; tileEdge: bool?; tileSize: number?

### `AuraContainerTooltipBackdropInsets` (Structure)
- Champs : left: number = 0; right: number = 0; top: number = 0; bottom: number = 0

### `AuraContainerTooltipBackdropOptions` (Structure)
- Champs : backdropInfo: AuraContainerTooltipBackdropInfo; borderColor: colorRGBA?; centerColor: colorRGBA?; anchorOffsets: AuraContainerTooltipAnchorOffsets?

### `AuraContainerTooltipNineSliceOptions` (Structure)
- Champs : layoutName: cstring; borderColor: colorRGBA?; centerColor: colorRGBA?; anchorOffsets: AuraContainerTooltipAnchorOffsets?

### `AuraContainerTooltipTextureSliceOptions` (Structure)
- Champs : asset: TextureAssetDisk; sliceMargins: UITextureSliceMargins?; sliceMode: UITextureSliceMode?; color: colorRGBA?; anchorOffsets: AuraContainerTooltipAnchorOffsets?; drawLayer: DrawLayer?; drawLayerSublevel: number = 0

### `CustomAuraButtonApplicationBarOptions` (Structure)
- Champs : maxApplications: number; minApplications: number = 0; interpolation: StatusBarInterpolation?

### `CustomAuraButtonApplicationCountOptions` (Structure)
- Champs : formatter: NumericFormatter?

### `CustomAuraButtonCasterNameOptions` (Structure)
- Champs : showRealmName: bool = False; useClassColors: bool = False

### `CustomAuraButtonDispelTypeTextOptions` (Structure)
- Champs : showWhenHarmful: bool = True; showWhenHelpful: bool = False; showWithoutDispelType: bool = False; customDispelTextMap: table<stringView>?

### `CustomAuraButtonDispelTypeTextureAsset` (Structure)
- Champs : asset: TextureAssetDisk; useAtlasSize: bool = False; texCoords: CustomAuraButtonDispelTypeTextureTexCoords?

### `CustomAuraButtonDispelTypeTextureOptions` (Structure)
- Champs : showAlways: bool = False; showWhenHarmful: bool = True; showWhenHelpful: bool = False; showWithoutDispelType: bool = False; stealableFilter: CustomAuraButtonDispelTypeStealableFilter?; style: CustomAuraButtonDispelTypeTextureStyle = BorderWithIcon; customDispelAssetMap: table<CustomAuraButtonDispelTypeTextureAsset>?; customDispelColorMap: table<colorRGB>?; customDispelColorCurve: LuaColorCurveObject?

### `CustomAuraButtonDispelTypeTextureTexCoords` (Structure)
- Champs : left: number = 0; right: number = 1; top: number = 0; bottom: number = 1

### `CustomAuraButtonDurationBarOptions` (Structure)
- Champs : interpolation: StatusBarInterpolation?; direction: StatusBarTimerDirection?

### `CustomAuraButtonDurationTextOptions` (Structure)
- Champs : binding: DurationTextBinding?; textFormatter: NumericFormatter?; textFormat: DurationTextBindingFormatOptions?; textColor: DurationTextBindingColorOptions?

