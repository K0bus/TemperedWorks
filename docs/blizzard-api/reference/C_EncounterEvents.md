---
title: Ref API - C_EncounterEvents
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncounterEvents` (namespace `C_EncounterEvents`) : 8 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EncounterEvents.GetEventColor(encounterEventID, trigger) -> color`
- Statut : **verifie en jeu : present**
- Role : Returns any custom color override applied for an encounter event.
- Arguments : encounterEventID: number; trigger: EncounterEventColorTrigger
- Retours : color: colorRGBA?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterEvents.GetEventInfo(encounterEventID) -> encounterEventInfo`
- Statut : **verifie en jeu : present**
- Role : Returns information about an encounter event.
- Arguments : encounterEventID: number
- Retours : encounterEventInfo: EncounterEventInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncounterEvents.GetEventList() -> encounterEventIDs`
- Statut : **verifie en jeu : present**
- Role : Returns a list of all encounter event IDs.
- Retours : encounterEventIDs: table<number>

### `C_EncounterEvents.GetEventSound(encounterEventID, trigger) -> sound`
- Statut : **verifie en jeu : present**
- Role : Returns information on a custom sound file to be played when an encounter event trigger occurs.
- Arguments : encounterEventID: number; trigger: EncounterEventSoundTrigger
- Retours : sound: EncounterEventSoundInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncounterEvents.HasEventInfo(encounterEventID) -> exists`
- Statut : **verifie en jeu : present**
- Role : Returns true if an encounter event record with a specified ID exists.
- Arguments : encounterEventID: number
- Retours : exists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterEvents.PlayEventSound(encounterEventID, trigger) -> handle`
- Statut : **verifie en jeu : present**
- Role : Plays any registered custom sound file for a given encounter event trigger.
- Arguments : encounterEventID: number; trigger: EncounterEventSoundTrigger
- Retours : handle: SoundHandle
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterEvents.SetEventColor(encounterEventID, trigger, color)`
- Statut : **verifie en jeu : present**
- Role : Sets a custom color override for an encounter event. This can be used to colorize text or timer bars individually.
- Arguments : encounterEventID: number; trigger: EncounterEventColorTrigger; color: colorRGBA?
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterEvents.SetEventSound(encounterEventID, trigger, sound)`
- Statut : **verifie en jeu : present**
- Role : Sets a custom sound file to be played when an encounter event trigger occurs.
- Arguments : encounterEventID: number; trigger: EncounterEventSoundTrigger; sound: EncounterEventSoundInfo?
- Restrictions : SecretArguments=NotAllowed

