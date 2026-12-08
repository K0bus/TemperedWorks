---
title: Ref API - C_VideoOptions
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Video` (namespace `C_VideoOptions`) : 11 fonctions, 9 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_VideoOptions.AreHighResTexturesAvailable() -> areAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Retours : areAvailable: bool

### `C_VideoOptions.GetCurrentGameWindowSize() -> size`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared)
- Retours : size: vector2

### `C_VideoOptions.GetDefaultGameWindowSize(monitor) -> size`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : monitor: number
- Retours : size: vector2
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VideoOptions.GetGameWindowSizes(monitor, fullscreen) -> sizes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared)
- Arguments : monitor: number; fullscreen: bool
- Retours : sizes: table<vector2>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VideoOptions.GetGxAdapterInfo() -> adapters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : adapters: table<GxAdapterInfoDetails>

### `C_VideoOptions.IsLinearEnabledOnStart() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : isEnabled: bool

### `C_VideoOptions.IsOutlineModeSupported() -> isSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Settings_Shared, SettingsDefinitions_Shared)
- Retours : isSupported: bool

### `C_VideoOptions.IsPBRWaterSupported() -> isSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SettingsDefinitions_Shared, Settings_Shared)
- Retours : isSupported: bool

### `C_VideoOptions.IsSecondaryLightingSupported() -> isSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SettingsDefinitions_Shared, Settings_Shared)
- Retours : isSupported: bool

### `C_VideoOptions.IsSpellVisualDensitySystemSupported() -> isSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Shared, Settings_Shared)
- Retours : isSupported: bool

### `C_VideoOptions.SetGameWindowSize(x, y)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : x: number; y: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ADAPTER_LIST_CHANGED`
- Arguments : aucun documente

### `DISPLAY_SIZE_CHANGED`
- Arguments : aucun documente

### `GLUE_SCREENSHOT_FAILED`
- Arguments : aucun documente

### `GLUE_SCREENSHOT_STARTED`
- Arguments : aucun documente

### `GLUE_SCREENSHOT_SUCCEEDED`
- Arguments : aucun documente

### `GX_RESTARTED`
- Arguments : aucun documente

### `SCREENSHOT_FAILED`
- Arguments : aucun documente

### `SCREENSHOT_STARTED`
- Arguments : aucun documente

### `SCREENSHOT_SUCCEEDED`
- Arguments : aucun documente

## Types

### `GraphicsValidationResult` (Enumeration)
- Valeurs : Supported=0, Illegal=1, Unsupported=2, Graphics=3, DualCore=4, QuadCore=5, CpuMem_2=6, CpuMem_4=7, CpuMem_8=8, Needs_5_0=9, Needs_6_0=10, NeedsRt=11, NeedsDx12=12, NeedsDx12Vrs2=13, NeedsAppleGpu=14, NeedsAmdGpu=15, NeedsIntelGpu=16, NeedsNvidiaGpu=17, NeedsQualcommGpu=18, NeedsMacOs_10_13=19, NeedsMacOs_10_14=20, NeedsMacOs_10_15=21, NeedsMacOs_11_0=22, NeedsMacOs_12_0=23, NeedsMacOs_13_0=24, NeedsWindows_10=25, NeedsWindows_11=26, MacOsUnsupported=27, WindowsUnsupported=28, LegacyUnsupported=29, Dx11Unsupported=30, Dx12Win7Unsupported=31, RemoteDesktopUnsupported=32, WineUnsupported=33, NvapiWineUnsupported=34, AppleGpuUnsupported=35, AmdGpuUnsupported=36, IntelGpuUnsupported=37, NvidiaGpuUnsupported=38, QualcommGpuUnsupported=39, GpuDriver=40, CompatMode=41, Unknown=42

### `GxAdapterInfoDetails` (Structure)
- Champs : name: string; isLowPower: bool; isExternal: bool

