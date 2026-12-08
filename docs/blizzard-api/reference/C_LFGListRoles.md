---
title: Ref API - C_LFGListRoles
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LFGListRoles` (namespace `C_LFGListRoles`) : 3 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LFGListRoles.GetRoles() -> roles`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle)
- Retours : roles: LFGRoles
- Restrictions : MayReturnNothing

### `C_LFGListRoles.GetSavedRoles() -> roles`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder_VanillaStyle)
- Retours : roles: LFGRoles
- Restrictions : MayReturnNothing

### `C_LFGListRoles.SetRoles(roles, limitToClassRoles) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder_VanillaStyle)
- Arguments : roles: LFGRoles; limitToClassRoles: bool = False
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LFG_LIST_ROLE_UPDATE`
- Arguments : aucun documente

