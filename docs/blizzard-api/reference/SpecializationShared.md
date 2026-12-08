---
title: Ref API - SpecializationShared
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SpecializationShared` (fonctions globales) : 5 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetSpecializationInfoForClassID(classID, index, gender) -> id, name, description, icon, role, recommended, allowedForBoost, masterySpell1, masterySpell2`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (Communities, GlueXML, CharacterCreate)
- Arguments : classID: number; index: luaIndex; gender: UnitSex?
- Retours : id: number; name: cstring; description: string; icon: fileID; role: cstring; recommended: bool; allowedForBoost: bool; masterySpell1: number?; masterySpell2: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetSpecializationInfoForSpecID(specID, gender) -> id, name, description, icon, role, recommended, allowedForBoost, masterySpell1, masterySpell2`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (GlueXML, Communities, Soulbinds)
- Arguments : specID: number; gender: UnitSex?
- Retours : id: number; name: cstring; description: string; icon: fileID; role: cstring; recommended: bool; allowedForBoost: bool; masterySpell1: number?; masterySpell2: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetSpecializationNameForSpecID(specID, gender) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GlueXML)
- Arguments : specID: number; gender: UnitSex?
- Retours : name: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetSpecializationSystem() -> system`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : system: SpecializationSystem

### `HasLootSpecializations() -> hasLootSpecializations`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Retours : hasLootSpecializations: bool

## Types

### `SpecializationSystem` (Enumeration)
- Valeurs : TalentTab=0, ChrSpecialization=1

### `SpecializationInfoResult` (Structure)
- Champs : id: number; name: cstring; description: string; icon: fileID; role: cstring; recommended: bool; allowedForBoost: bool; masterySpell1: number?; masterySpell2: number?

