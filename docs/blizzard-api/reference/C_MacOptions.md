---
title: Ref API - C_MacOptions
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `MacOptions` (namespace `C_MacOptions`) : 10 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_MacOptions.AreOSShortcutsDisabled() -> osShortcutsDisabledCVar, osShortcutsDisabled`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : osShortcutsDisabledCVar: bool?; osShortcutsDisabled: bool

### `C_MacOptions.GetGameBundleName() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Shared)
- Retours : result: cstring

### `C_MacOptions.HasNewStyleInputMonitoring() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : result: bool

### `C_MacOptions.IsInputMonitoringEnabled() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Retours : result: bool

### `C_MacOptions.IsMicrophoneEnabled() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : result: bool

### `C_MacOptions.IsUniversalAccessEnabled() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : result: bool

### `C_MacOptions.OpenInputMonitoring()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)

### `C_MacOptions.OpenMicrophoneRequestDialogue()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)

### `C_MacOptions.OpenUniversalAccess()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)

### `C_MacOptions.SetOSShortcutsDisabled(disable)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : disable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

