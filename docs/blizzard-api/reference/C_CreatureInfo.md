---
title: Ref API - C_CreatureInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CreatureInfo` (namespace `C_CreatureInfo`) : 8 fonctions, 0 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CreatureInfo.GetClassInfo(classID) -> classInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 28 appels (Communities, Collections, RecentAllies)
- Arguments : classID: number
- Retours : classInfo: ClassInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CreatureInfo.GetCreatureFamilyIDs() -> creatureFamilyIDs`
- Statut : **verifie en jeu : present**
- Retours : creatureFamilyIDs: table<number>

### `C_CreatureInfo.GetCreatureFamilyInfo(creatureFamilyID) -> creatureFamilyInfo`
- Statut : **verifie en jeu : present**
- Arguments : creatureFamilyID: number
- Retours : creatureFamilyInfo: CreatureFamilyInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CreatureInfo.GetCreatureID(creatureGUID) -> creatureID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (NewPlayerExperience, PTRFeedback, BoostTutorial)
- Arguments : creatureGUID: WOWGUID
- Retours : creatureID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CreatureInfo.GetCreatureTypeIDs() -> creatureTypeIDs`
- Statut : **verifie en jeu : present**
- Retours : creatureTypeIDs: table<number>

### `C_CreatureInfo.GetCreatureTypeInfo(creatureTypeID) -> creatureTypeInfo`
- Statut : **verifie en jeu : present**
- Arguments : creatureTypeID: number
- Retours : creatureTypeInfo: CreatureTypeInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CreatureInfo.GetFactionInfo(raceID) -> factionInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RecentAllies, SharedMapDataProviders)
- Arguments : raceID: number
- Retours : factionInfo: FactionInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CreatureInfo.GetRaceInfo(raceID) -> raceInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RecentAllies, Communities)
- Arguments : raceID: number
- Retours : raceInfo: RaceInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `ClassInfo` (Structure)
- Champs : className: string; classFile: string; classID: number

### `CreatureFamilyInfo` (Structure)
- Champs : id: number; name: cstring; iconFile: fileID?

### `CreatureTypeInfo` (Structure)
- Champs : id: number; name: cstring

### `FactionInfo` (Structure)
- Champs : name: cstring; groupTag: cstring

### `RaceInfo` (Structure)
- Champs : raceName: string; clientFileString: string; raceID: number

