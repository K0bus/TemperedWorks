---
title: Ref API - C_RestrictedActions
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RestrictedActions` (namespace `C_RestrictedActions`) : 4 fonctions, 5 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_RestrictedActions.CheckAllowProtectedFunctions(object, silent) -> protectedFunctionsAllowed`
- Statut : **verifie en jeu : present**
- Role : Returns true if the calling context has permissions to call protected functions on the supplied object.
- Arguments : object: FrameScriptObject; silent: bool = False
- Retours : protectedFunctionsAllowed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `C_RestrictedActions.GetAddOnRestrictionState(type) -> state`
- Statut : **verifie en jeu : present**
- Role : Returns the current state of an addon restriction type.
- Arguments : type: AddOnRestrictionType
- Retours : state: AddOnRestrictionState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_RestrictedActions.InCombatLockdown() -> inCombatLockdown`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : inCombatLockdown: bool

### `C_RestrictedActions.IsAddOnRestrictionActive(type) -> active`
- Statut : **verifie en jeu : present**
- Role : Returns true if an addon restriction type is in an active state. Will always return false during dispatch of ADDON_RESTRICTION_STATE_CHANGED.
- Arguments : type: AddOnRestrictionType
- Retours : active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ADDON_ACTION_BLOCKED`
- Arguments : isTainted: cstring; function: cstring

### `ADDON_ACTION_FORBIDDEN`
- Arguments : isTainted: cstring; function: cstring

### `ADDON_RESTRICTION_STATE_CHANGED`
- Role : Fired when the state of an addon restriction type is changing. This event is sequenced such that it will always be fired before a restriction becomes active, or after it is deactivated.
- Arguments : type: AddOnRestrictionType; state: AddOnRestrictionState

### `MACRO_ACTION_BLOCKED`
- Arguments : function: cstring

### `MACRO_ACTION_FORBIDDEN`
- Arguments : function: cstring

