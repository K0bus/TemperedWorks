---
title: Ref API - C_BattlePet
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `BattlePet` (namespace `C_BattlePet`) : 0 fonctions, 26 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Evenements

### `PET_BATTLE_ABILITY_CHANGED`
- Arguments : owner: number; petIndex: number; abilityID: number

### `PET_BATTLE_ACTION_SELECTED`
- Arguments : aucun documente

### `PET_BATTLE_AURA_APPLIED`
- Arguments : owner: number; petIndex: number; auraInstanceID: number

### `PET_BATTLE_AURA_CANCELED`
- Arguments : owner: number; petIndex: number; auraInstanceID: number

### `PET_BATTLE_AURA_CHANGED`
- Arguments : owner: number; petIndex: number; auraInstanceID: number

### `PET_BATTLE_CAPTURED`
- Arguments : owner: number; petIndex: number

### `PET_BATTLE_CLOSE`
- Arguments : aucun documente

### `PET_BATTLE_FINAL_ROUND`
- Arguments : owner: number

### `PET_BATTLE_HEALTH_CHANGED`
- Arguments : owner: number; petIndex: number; healthChange: number

### `PET_BATTLE_LEVEL_CHANGED`
- Arguments : owner: number; petIndex: number; newLevel: number

### `PET_BATTLE_MAX_HEALTH_CHANGED`
- Arguments : owner: number; petIndex: number; healthChange: number

### `PET_BATTLE_OPENING_DONE`
- Arguments : aucun documente

### `PET_BATTLE_OPENING_START`
- Arguments : aucun documente

### `PET_BATTLE_OVER`
- Arguments : aucun documente

### `PET_BATTLE_OVERRIDE_ABILITY`
- Arguments : abilityIndex: number

### `PET_BATTLE_PET_CHANGED`
- Arguments : owner: number

### `PET_BATTLE_PET_ROUND_PLAYBACK_COMPLETE`
- Arguments : roundNumber: number

### `PET_BATTLE_PET_ROUND_RESULTS`
- Arguments : roundNumber: number

### `PET_BATTLE_PET_TYPE_CHANGED`
- Arguments : owner: number; petIndex: number; stateValue: number

### `PET_BATTLE_PVP_DUEL_REQUEST_CANCEL`
- Arguments : aucun documente

### `PET_BATTLE_PVP_DUEL_REQUESTED`
- Arguments : fullName: cstring

### `PET_BATTLE_QUEUE_PROPOSAL_ACCEPTED`
- Arguments : aucun documente

### `PET_BATTLE_QUEUE_PROPOSAL_DECLINED`
- Arguments : aucun documente

### `PET_BATTLE_QUEUE_PROPOSE_MATCH`
- Arguments : aucun documente

### `PET_BATTLE_QUEUE_STATUS`
- Arguments : aucun documente

### `PET_BATTLE_XP_CHANGED`
- Arguments : owner: number; petIndex: number; xpChange: number

