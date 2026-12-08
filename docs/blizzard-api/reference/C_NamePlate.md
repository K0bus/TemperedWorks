---
title: Ref API - C_NamePlate
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `NamePlate` (namespace `C_NamePlate`) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_NamePlate.GetNamePlateForUnit(unitToken, includeForbidden) -> nameplate`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (NewPlayerExperience, NamePlates)
- Arguments : unitToken: UnitTokenNamePlate; includeForbidden: bool = False
- Retours : nameplate: NamePlateFrame
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NamePlate.GetNamePlateSize() -> width, height`
- Statut : **verifie en jeu : present**
- Retours : width: uiUnit; height: uiUnit

### `C_NamePlate.GetNamePlates() -> nameplates`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Retours : nameplates: table<NamePlateFrame>

### `C_NamePlate.SetNamePlateSize(width, height)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : width: uiUnit; height: uiUnit
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

