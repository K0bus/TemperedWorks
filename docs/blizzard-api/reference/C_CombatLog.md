---
title: Ref API - C_CombatLog
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CombatLog` (namespace `C_CombatLog`) : 11 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CombatLog.ApplyFilterSettings(filterSettings)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (CombatLog)
- Arguments : filterSettings: LuaValueVariant
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatLog.AreFilteredEventsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `C_CombatLog.ClearEntries()`
- Statut : **verifie en jeu : present**

### `C_CombatLog.DoesObjectMatchFilter(mask, flags) -> matches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (CombatLogProcessor, CombatLogBase)
- Arguments : mask: CombatLogObject; flags: CombatLogObject
- Retours : matches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatLog.GetEntryRetentionTime() -> retentionTime`
- Statut : **verifie en jeu : present**
- Retours : retentionTime: number

### `C_CombatLog.GetMessageLimit() -> messageLimit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Retours : messageLimit: number

### `C_CombatLog.IsCombatLogRestricted() -> restricted`
- Statut : **verifie en jeu : present**
- Retours : restricted: bool

### `C_CombatLog.RefilterEntries()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CombatLog)

### `C_CombatLog.SetEntryRetentionTime(retentionTime)`
- Statut : **verifie en jeu : present**
- Arguments : retentionTime: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatLog.SetFilteredEventsEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CombatLog)
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatLog.SetMessageLimit(messageLimit)`
- Statut : **verifie en jeu : present**
- Arguments : messageLimit: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `COMBAT_LOG_ENTRIES_CLEARED`
- Arguments : aucun documente

### `COMBAT_LOG_EVENT`
- Arguments : aucun documente
- Restrictions : CallbackEvent, HasRestrictions

### `COMBAT_LOG_EVENT_UNFILTERED`
- Arguments : aucun documente
- Restrictions : CallbackEvent, HasRestrictions

### `COMBAT_LOG_MESSAGE_LIMIT_CHANGED`
- Arguments : messageLimit: number

