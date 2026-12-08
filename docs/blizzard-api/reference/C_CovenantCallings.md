---
title: Ref API - C_CovenantCallings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CovenantCallings` (namespace `C_CovenantCallings`) : 2 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CovenantCallings.AreCallingsUnlocked() -> unlocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantCallings, ObjectAPI)
- Retours : unlocked: bool

### `C_CovenantCallings.RequestCallings()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantCallings, ObjectAPI)

## Evenements

### `COVENANT_CALLINGS_UPDATED`
- Arguments : callings: table<BountyInfo>

