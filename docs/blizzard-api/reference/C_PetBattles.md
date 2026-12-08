---
title: Ref API - C_PetBattles
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PetBattles` (namespace `C_PetBattles`) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PetBattles.GetBreedQuality(petOwner, slot) -> quality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PetBattleUI)
- Arguments : petOwner: BattlePetOwner; slot: number
- Retours : quality: BattlePetBreedQuality
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PetBattles.GetIcon(petOwner, slot) -> iconFileID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PetBattleUI)
- Arguments : petOwner: BattlePetOwner; slot: number
- Retours : iconFileID: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetBattles.GetName(petOwner, slot) -> customName, speciesName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PetBattleUI)
- Arguments : petOwner: BattlePetOwner; slot: number
- Retours : customName: string; speciesName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PetBattles.IsPlayerNPC() -> isPlayerNPC`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PetBattleUI)
- Retours : isPlayerNPC: bool

### `C_PetBattles.IsWildBattle() -> isWildBattle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PetBattleUI)
- Retours : isWildBattle: bool

