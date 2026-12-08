---
title: Ref API - C_ConfigurationWarnings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ConfigurationWarnings` (namespace `C_ConfigurationWarnings`) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ConfigurationWarnings.GetConfigurationWarningSeen(configurationWarning) -> hasSeenConfigurationWarning`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : configurationWarning: ConfigurationWarning
- Retours : hasSeenConfigurationWarning: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ConfigurationWarnings.GetConfigurationWarningString(configurationWarning) -> configurationWarningString`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (GlueParent)
- Arguments : configurationWarning: ConfigurationWarning
- Retours : configurationWarningString: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ConfigurationWarnings.GetConfigurationWarnings(includeSeenWarnings) -> configurationWarnings`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (GlueParent, GlueXML)
- Arguments : includeSeenWarnings: bool = False
- Retours : configurationWarnings: table<ConfigurationWarning>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ConfigurationWarnings.SetConfigurationWarningSeen(configurationWarning)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Glue)
- Arguments : configurationWarning: ConfigurationWarning
- Restrictions : SecretArguments=AllowedWhenUntainted

