---
title: Ref API - C_Roleset
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RolesetSystem` (namespace `C_Roleset`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Roleset.ApplyRolesetFilters(blockedRolesets, allowedRolesets)`
- Statut : **verifie en jeu : present**
- Role : Sets or clears both blocklist and allowlist filters atomically with a single visibility reevaluation. Pass an empty table to clear the corresponding filter. Blocked for tainted callers while in combat lockdown.
- Usage dans l'UI Blizzard : 2 appels (UIModes)
- Arguments : blockedRolesets: table<string>; allowedRolesets: table<string>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Roleset.GetActiveAllowedRolesets() -> allowedRolesets`
- Statut : **verifie en jeu : present**
- Role : Returns the rolesets in the currently active allowlist.
- Retours : allowedRolesets: table<string>

### `C_Roleset.GetActiveBlockedRolesets() -> blockedRolesets`
- Statut : **verifie en jeu : present**
- Role : Returns the rolesets in the currently active blocklist.
- Retours : blockedRolesets: table<string>

