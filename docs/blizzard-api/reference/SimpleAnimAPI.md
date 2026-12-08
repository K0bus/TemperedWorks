---
title: Ref API - SimpleAnimAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleAnimAPI` (fonctions globales) : 36 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetDuration() -> durationSec`
- Statut : **verifie en jeu : present**
- Retours : durationSec: number

### `GetElapsed() -> elapsedSec`
- Statut : **verifie en jeu : present**
- Retours : elapsedSec: number
- Restrictions : ChecksForbiddenAspects

### `GetEndDelay() -> delaySec`
- Statut : **verifie en jeu : present**
- Retours : delaySec: number

### `GetOrder() -> order`
- Statut : **verifie en jeu : present**
- Retours : order: number

### `GetProgress() -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXML)
- Retours : progress: number
- Restrictions : ChecksForbiddenAspects

### `GetRegionParent() -> region`
- Statut : **verifie en jeu : present**
- Retours : region: CScriptObject

### `GetScript(scriptTypeName, bindingType) -> script`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; bindingType: ScriptBindingType = Extrinsic
- Retours : script: LuaFunctionReference
- Restrictions : ChecksForbiddenAspects, ConstSecretAccessor, RequiresSupportedScript, SecretArguments=AllowedWhenUntainted

### `GetSmoothProgress() -> progress`
- Statut : **verifie en jeu : present**
- Retours : progress: number
- Restrictions : ChecksForbiddenAspects

### `GetSmoothing() -> weights`
- Statut : **verifie en jeu : present**
- Retours : weights: SmoothingType

### `GetStartDelay() -> delaySec`
- Statut : **verifie en jeu : present**
- Retours : delaySec: number

### `GetTarget() -> target`
- Statut : **verifie en jeu : present**
- Retours : target: CScriptObject

### `HasScript(scriptName) -> hasScript`
- Statut : **verifie en jeu : present**
- Arguments : scriptName: cstring
- Retours : hasScript: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `HookScript(scriptTypeName, script, bindingType) -> success`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; script: LuaFunctionReference; bindingType: ScriptBindingType = Extrinsic
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, RequiresAssignableScript, SecretArguments=AllowedWhenUntainted

### `IsDelaying() -> isDelaying`
- Statut : **verifie en jeu : present**
- Retours : isDelaying: bool
- Restrictions : ChecksForbiddenAspects

### `IsDone() -> isDone`
- Statut : **verifie en jeu : present**
- Retours : isDone: bool
- Restrictions : ChecksForbiddenAspects

### `IsPaused() -> isPaused`
- Statut : **verifie en jeu : present**
- Retours : isPaused: bool
- Restrictions : ChecksForbiddenAspects

### `IsPlaying() -> isPlaying`
- Statut : **verifie en jeu : present**
- Retours : isPlaying: bool
- Restrictions : ChecksForbiddenAspects

### `IsStopped() -> isStopped`
- Statut : **verifie en jeu : present**
- Retours : isStopped: bool
- Restrictions : ChecksForbiddenAspects

### `Pause()`
- Statut : **verifie en jeu : present**

### `Play()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameEffects)

### `Restart()`
- Statut : **verifie en jeu : present**

### `SetChildKey(childKey) -> success`
- Statut : **verifie en jeu : present**
- Arguments : childKey: cstring
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetDuration(durationSec, recomputeGroupDuration)`
- Statut : **verifie en jeu : present**
- Arguments : durationSec: number; recomputeGroupDuration: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetEndDelay(delaySec, recomputeGroupDuration)`
- Statut : **verifie en jeu : present**
- Arguments : delaySec: number; recomputeGroupDuration: bool = True
- Restrictions : SecretArguments=NotAllowed

### `SetOrder(newOrder)`
- Statut : **verifie en jeu : present**
- Arguments : newOrder: number
- Restrictions : SecretArguments=NotAllowed

### `SetParent(parent, order)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Menu)
- Arguments : parent: SimpleAnimGroup; order: number?
- Restrictions : CheckAllowChangeParent, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetPlaying(play)`
- Statut : **verifie en jeu : present**
- Arguments : play: bool
- Restrictions : SecretArguments=NotAllowed

### `SetScript(scriptTypeName, script)`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; script: LuaFunctionReference?
- Restrictions : ChecksForbiddenAspects, RequiresAssignableScript, SecretArguments=AllowedWhenUntainted

### `SetSmoothProgress(durationSec)`
- Statut : **verifie en jeu : present**
- Arguments : durationSec: number
- Restrictions : SecretArguments=NotAllowed

### `SetSmoothing(weights)`
- Statut : **verifie en jeu : present**
- Arguments : weights: SmoothingType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStartDelay(delaySec, recomputeGroupDuration)`
- Statut : **verifie en jeu : present**
- Arguments : delaySec: number; recomputeGroupDuration: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTarget(target) -> success`
- Statut : **verifie en jeu : present**
- Arguments : target: CScriptObject
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetTargetKey(key) -> success`
- Statut : **verifie en jeu : present**
- Arguments : key: cstring
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetTargetName(name) -> success`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetTargetParent() -> success`
- Statut : **verifie en jeu : present**
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects

### `Stop()`
- Statut : **verifie en jeu : present**

