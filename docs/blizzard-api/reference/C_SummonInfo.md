---
title: Ref API - C_SummonInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SummonInfo` (namespace `C_SummonInfo`) : 7 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SummonInfo.CancelSummon()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)

### `C_SummonInfo.ConfirmSummon()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)

### `C_SummonInfo.GetSummonConfirmAreaName() -> areaName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : areaName: string

### `C_SummonInfo.GetSummonConfirmSummoner() -> summoner`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : summoner: string?

### `C_SummonInfo.GetSummonConfirmTimeLeft() -> timeLeft`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (StaticPopup_Game, Game)
- Retours : timeLeft: number

### `C_SummonInfo.GetSummonReason() -> summonReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Game)
- Retours : summonReason: number

### `C_SummonInfo.IsSummonSkippingStartExperience() -> isSummonSkippingStartExperience`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Game)
- Retours : isSummonSkippingStartExperience: bool

