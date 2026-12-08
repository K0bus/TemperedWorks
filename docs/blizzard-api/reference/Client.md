---
title: Ref API - Client
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Client` (fonctions globales) : 12 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `FlashClientIcon(briefly)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 15 appels (FrameXML, GroupFinder, LFGUtil)
- Arguments : briefly: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetBillingTimeRested() -> billingTimeRested`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Professions, UnitFrame)
- Retours : billingTimeRested: number

### `GetFileIDFromPath(filePath) -> fileID`
- Statut : **verifie en jeu : present**
- Arguments : filePath: cstring
- Retours : fileID: fileID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFramerate() -> framerate`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (FramerateFrame, PerformanceBar)
- Retours : framerate: number

### `IsCpuBound() -> isCpuBound`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FramerateFrame)
- Retours : isCpuBound: bool?

### `PlatformIsHandheld() -> isHandheld`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : isHandheld: bool

### `ReportBug(description)`
- Statut : **verifie en jeu : present**
- Arguments : description: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ReportSuggestion(description)`
- Statut : **verifie en jeu : present**
- Arguments : description: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `RestartGx()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)

### `Screenshot()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (GlueXML, AddOnList, CharacterCreate)

### `UIReload()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)

### `UpdateWindow()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)

