---
title: Ref API - SimpleFrameScriptObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleFrameScriptObjectAPI` (fonctions globales) : 21 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddAccessRestrictions(restrictions)`
- Statut : **verifie en jeu : present**
- Role : Adds access restrictions to a script object, preventing it from being used in API calls when enforced.
- Arguments : restrictions: ScriptObjectAccessRestriction
- Restrictions : HasRestrictions, SecretArguments=NotAllowed

### `AddForbiddenAspects(aspects)`
- Statut : **verifie en jeu : present**
- Role : Adds forbidden aspects to a script object, restricting access to various functionalities such as script bindings.
- Arguments : aspects: ForbiddenAspect
- Restrictions : HasRestrictions, SecretArguments=NotAllowed

### `AddSecretAspect(aspect)`
- Statut : **verifie en jeu : present**
- Arguments : aspect: SecretAspect
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `CanBeAccessedInContext() -> canAccess`
- Statut : **verifie en jeu : present**
- Role : Returns whether the current Lua execution context has permission to access this object.
- Retours : canAccess: bool
- Restrictions : SecretReturnsForAspect

### `GetAccessRestrictions() -> restrictions`
- Statut : **verifie en jeu : present**
- Role : Returns the mask of all access restrictions applied to this object.
- Retours : restrictions: ScriptObjectAccessRestriction
- Restrictions : SecretReturnsForAspect

### `GetForbiddenAspects() -> aspects`
- Statut : **verifie en jeu : present**
- Role : Returns the mask of all forbidden aspects applied to this object.
- Retours : aspects: ForbiddenAspect
- Restrictions : SecretReturnsForAspect

### `GetInheritableForbiddenAspects(path) -> aspects`
- Statut : **verifie en jeu : present**
- Role : Returns the mask of all forbidden aspects applied to this object that can propagate to others.
- Arguments : path: ScriptObjectPropagationPath
- Retours : aspects: ForbiddenAspect
- Restrictions : SecretArguments=NotAllowed, SecretReturnsForAspect

### `GetName() -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ItemUpgradeUI)
- Retours : name: cstring
- Restrictions : SecretReturnsForAspect

### `GetObjectTable() -> objectTable`
- Statut : **verifie en jeu : present**
- Retours : objectTable: FrameScriptObject

### `GetObjectType() -> objectType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Narration)
- Retours : objectType: cstring
- Restrictions : SecretReturnsForAspect

### `HasAccessConstraints() -> hasAccessConstraints`
- Statut : **verifie en jeu : present**
- Role : Returns whether this object has any access constraints that may limit access from some Lua execution contexts.
- Retours : hasAccessConstraints: bool
- Restrictions : SecretReturnsForAspect

### `HasAnyAccessRestrictions(restrictions) -> hasAnyAccessRestriction`
- Statut : **verifie en jeu : present**
- Role : Returns true if this object has any of the supplied access restrictions applied.
- Arguments : restrictions: ScriptObjectAccessRestriction?
- Retours : hasAnyAccessRestriction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `HasAnyForbiddenAspects(aspects) -> hasAnyForbiddenAspect`
- Statut : **verifie en jeu : present**
- Role : Returns true if this object has any of the supplied forbidden aspects added.
- Arguments : aspects: ForbiddenAspect?
- Retours : hasAnyForbiddenAspect: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `HasAnySecretAspect() -> hasSecretAspect`
- Statut : **verifie en jeu : present**
- Retours : hasSecretAspect: bool
- Restrictions : SecretReturnsForAspect

### `HasSecretAspect(aspect) -> hasSecretAspect`
- Statut : **verifie en jeu : present**
- Arguments : aspect: SecretAspect
- Retours : hasSecretAspect: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `HasSecretValues() -> hasSecretValues`
- Statut : **verifie en jeu : present**
- Retours : hasSecretValues: bool
- Restrictions : SecretReturnsForAspect

### `IsForbidden() -> isForbidden`
- Statut : **verifie en jeu : present**
- Role : Returns whether this object has been explicitly marked as forbidden.
- Retours : isForbidden: bool
- Restrictions : SecretReturnsForAspect

### `IsObjectType(objectType) -> isType`
- Statut : **verifie en jeu : present**
- Arguments : objectType: cstring
- Retours : isType: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `IsPreventingSecretValues() -> isPreventingSecretValues`
- Statut : **verifie en jeu : present**
- Retours : isPreventingSecretValues: bool
- Restrictions : SecretReturnsForAspect

### `SetForbidden()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `SetToDefaults()`
- Statut : **verifie en jeu : present**
- Role : Reset all script accessible values to their default values. If possible, clears secret states.
- Usage dans l'UI Blizzard : 7 appels (Menu)
- Restrictions : ChecksForbiddenAspects, IsProtectedFunction

