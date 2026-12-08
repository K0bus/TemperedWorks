---
title: Ref API - UnitRole
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UnitRole` (fonctions globales) : 6 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AreClassRolesSoftSuggestions() -> result`
- Statut : **verifie en jeu : present**
- Role : If true, UnitGetAvailableRoles results should be treated as suggested role, not hard limits on what role the current player can display as.
- Usage dans l'UI Blizzard : 4 appels (UnitPopupShared, FrameXML)
- Retours : result: bool

### `CanShowSetRoleButton() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Retours : result: bool

### `InitiateRolePoll() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder_VanillaStyle, CompactRaidFrames)
- Retours : result: bool

### `UnitGetAvailableRoles(unit) -> tank, healer, dps`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UnitPopupShared, FrameXML, LFGUtil)
- Arguments : unit: UnitToken
- Retours : tank: bool; healer: bool; dps: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitSetRole(unit, roleStr) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder_VanillaStyle)
- Arguments : unit: UnitToken; roleStr: cstring?
- Retours : result: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `UnitSetRoleEnum(unit, role) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, FrameXML)
- Arguments : unit: UnitToken; role: LFGRole?
- Retours : result: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `ROLE_CHANGED_INFORM`
- Arguments : changedName: cstring; fromName: cstring; oldRole: cstring; newRole: cstring

### `ROLE_POLL_BEGIN`
- Arguments : fromName: cstring

