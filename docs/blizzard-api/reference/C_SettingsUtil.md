---
title: Ref API - C_SettingsUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SettingsUtil` (namespace `C_SettingsUtil`) : 2 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SettingsUtil.NotifySettingsLoaded()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)

### `C_SettingsUtil.OpenSettingsPanel(openToCategoryID, scrollToElementName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Arguments : openToCategoryID: number?; scrollToElementName: stringView?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `SETTINGS_LOADED`
- Arguments : aucun documente

### `SETTINGS_PANEL_OPEN`
- Arguments : openToCategoryID: number?; scrollToElementName: stringView?

