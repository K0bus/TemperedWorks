---
title: Ref API - C_DamageMeter
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DamageMeter` (namespace `C_DamageMeter`) : 8 fonctions, 3 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DamageMeter.GetAvailableCombatSessions() -> availableSessions`
- Statut : **verifie en jeu : present**
- Role : Returns a list of combat sessions currently being tracked.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Retours : availableSessions: table<DamageMeterAvailableCombatSession>

### `C_DamageMeter.GetCombatSessionFromID(sessionID, type) -> session`
- Statut : **verifie en jeu : present**
- Role : Returns the data for the player's combat session with the specified ID.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Arguments : sessionID: number; type: DamageMeterType
- Retours : session: DamageMeterCombatSession
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenInCombat

### `C_DamageMeter.GetCombatSessionFromType(sessionType, type) -> session`
- Statut : **verifie en jeu : present**
- Role : Returns the data for the player's current combat session.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Arguments : sessionType: DamageMeterSessionType; type: DamageMeterType
- Retours : session: DamageMeterCombatSession
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenInCombat

### `C_DamageMeter.GetCombatSessionSourceFromID(sessionID, type, sourceGUID, sourceCreatureID) -> sessionSource`
- Statut : **verifie en jeu : present**
- Role : Returns the data for a single source (unit) in the player's current combat session with the specified ID.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Arguments : sessionID: number; type: DamageMeterType; sourceGUID: WOWGUID?; sourceCreatureID: number?
- Retours : sessionSource: DamageMeterCombatSessionSource
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenInCombat

### `C_DamageMeter.GetCombatSessionSourceFromType(sessionType, type, sourceGUID, sourceCreatureID) -> sessionSource`
- Statut : **verifie en jeu : present**
- Role : Returns the data for a single source (unit) in the player's current combat session.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Arguments : sessionType: DamageMeterSessionType; type: DamageMeterType; sourceGUID: WOWGUID?; sourceCreatureID: number?
- Retours : sessionSource: DamageMeterCombatSessionSource
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenInCombat

### `C_DamageMeter.GetSessionDurationSeconds(sessionType) -> durationSeconds`
- Statut : **verifie en jeu : present**
- Role : Returns the amount of time a combat session has lasted
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)
- Arguments : sessionType: DamageMeterSessionType
- Retours : durationSeconds: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DamageMeter.IsDamageMeterAvailable() -> isAvailable, failureReason`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player can enable and use the Damage Meter.
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame, DamageMeter)
- Retours : isAvailable: bool; failureReason: string

### `C_DamageMeter.ResetAllCombatSessions()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Clears the data for all the player's combat sessions.
- Usage dans l'UI Blizzard : 1 appels (DamageMeter)

## Evenements

### `DAMAGE_METER_COMBAT_SESSION_UPDATED`
- Arguments : type: DamageMeterType; sessionID: number
- Restrictions : UniqueEvent

### `DAMAGE_METER_CURRENT_SESSION_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `DAMAGE_METER_RESET`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `DamageMeterAvailableCombatSession` (Structure)
- Role : Data for a combat session currently being tracked.
- Champs : sessionID: number; name: cstring; durationSeconds: number?

### `DamageMeterCombatSession` (Structure)
- Role : Aggregated data for all sources (units) in a damage meter combat session.
- Champs : combatSources: table<DamageMeterCombatSource>; maxAmount: number = 0; totalAmount: number = 0; durationSeconds: number?

### `DamageMeterCombatSessionSource` (Structure)
- Role : Data for a single source (unit) in a combat session.
- Champs : combatSpells: table<DamageMeterCombatSpell>; maxAmount: number = 0; totalAmount: number = 0

### `DamageMeterCombatSource` (Structure)
- Role : Aggregated data for a single source (unit) in a damage meter combat session.
- Champs : sourceGUID: WOWGUID?; sourceCreatureID: number?; name: cstring; classFilename: cstring; specIconID: fileID; totalAmount: number; amountPerSecond: number; isLocalPlayer: bool; deathRecapID: number; deathTimeSeconds: number; classification: cstring; sourceDisplayType: DamageMeterSourceDisplayType; factionGroup: cstring?

### `DamageMeterCombatSpell` (Structure)
- Role : Aggregated data for all spells of the same ID cast by a single source (unit) in a combat session.
- Champs : spellID: number; totalAmount: number; amountPerSecond: number; creatureName: cstring; overkillAmount: number; isAvoidable: bool; isDeadly: bool; combatSpellDetails: DamageMeterCombatSpellUnitDetails

### `DamageMeterCombatSpellUnitDetails` (Structure)
- Role : Amount for a single target for all casts of the same spellID by a single source (unit) in a combat session.
- Champs : unitName: cstring; unitClassFilename: cstring; classification: cstring; isPet: bool; isMob: bool; amount: number; specIconID: fileID

