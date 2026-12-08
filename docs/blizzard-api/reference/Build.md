---
title: Ref API - Build
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Build` (fonctions globales) : 12 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetBuildInfo() -> buildVersion, buildNumber, buildDate, interfaceVersion, localizedVersion, buildInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (Settings_Shared, GlueXML, SettingsDefinitions_Frame)
- Retours : buildVersion: cstring; buildNumber: cstring; buildDate: cstring; interfaceVersion: number; localizedVersion: cstring; buildInfo: string

### `GetBuildOption(name) -> isSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UnitFrame, SettingsDefinitions_Shared, SettingsDefinitions_Frame)
- Arguments : name: cstring
- Retours : isSet: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Is64BitClient() -> is64Bit`
- Statut : **verifie en jeu : present**
- Retours : is64Bit: bool

### `IsBetaBuild() -> isBetaBuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TimerunningCharacterCreate, GlueXML)
- Retours : isBetaBuild: bool

### `IsDebugBuild() -> isDebugBuild`
- Statut : **verifie en jeu : present**
- Retours : isDebugBuild: bool

### `IsLinuxClient() -> isLinux`
- Statut : **verifie en jeu : present**
- Retours : isLinux: bool

### `IsMacClient() -> isMac`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (SettingsDefinitions_Shared, StaticPopup_Game, Settings_Shared)
- Retours : isMac: bool

### `IsPublicBuild() -> isPublicBuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Menu)
- Retours : isPublicBuild: bool

### `IsPublicTestClient() -> isPublicTestClient`
- Statut : **verifie en jeu : present**
- Role : Reflects the state of the OnlyBetaAndPTR TOC directive
- Retours : isPublicTestClient: bool

### `IsTestBuild() -> isTestBuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXML, GameMenu, Minimap)
- Retours : isTestBuild: bool

### `IsWindowsClient() -> isWindows`
- Statut : **verifie en jeu : present**
- Retours : isWindows: bool

### `SupportsClipCursor() -> supportsClipCursor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : supportsClipCursor: bool

