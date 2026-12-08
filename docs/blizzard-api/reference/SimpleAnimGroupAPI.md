---
title: Ref API - SimpleAnimGroupAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleAnimGroupAPI` (fonctions globales) : 28 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CreateAnimation(animationType, name, templateName) -> anim`
- Statut : **verifie en jeu : present**
- Arguments : animationType: cstring?; name: cstring?; templateName: cstring?
- Retours : anim: SimpleAnim
- Restrictions : ChecksForbiddenAspects, SecretArguments=NotAllowed

### `Finish()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (TutorialManager, NewPlayerExperience, PerksProgram)

### `GetAnimationSpeedMultiplier() -> animationSpeedMultiplier`
- Statut : **verifie en jeu : present**
- Retours : animationSpeedMultiplier: number

### `GetAnimations() -> anims`
- Statut : **verifie en jeu : present**
- Retours : anims: SimpleAnim

### `GetDuration() -> durationSec`
- Statut : **verifie en jeu : present**
- Retours : durationSec: number

### `GetElapsed() -> elapsedSec`
- Statut : **verifie en jeu : present**
- Retours : elapsedSec: number
- Restrictions : ChecksForbiddenAspects

### `GetLoopState() -> loopState`
- Statut : **verifie en jeu : present**
- Retours : loopState: cstring
- Restrictions : ChecksForbiddenAspects

### `GetLooping() -> loopType`
- Statut : **verifie en jeu : present**
- Retours : loopType: LoopType

### `GetProgress() -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXML)
- Retours : progress: number
- Restrictions : ChecksForbiddenAspects

### `GetScript(scriptTypeName, bindingType) -> script`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; bindingType: ScriptBindingType = Extrinsic
- Retours : script: LuaFunctionReference
- Restrictions : ChecksForbiddenAspects, ConstSecretAccessor, RequiresSupportedScript, SecretArguments=AllowedWhenUntainted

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

### `IsDone() -> isDone`
- Statut : **verifie en jeu : present**
- Retours : isDone: bool
- Restrictions : ChecksForbiddenAspects

### `IsPaused() -> isPaused`
- Statut : **verifie en jeu : present**
- Retours : isPaused: bool
- Restrictions : ChecksForbiddenAspects

### `IsPendingFinish() -> isPendingFinish`
- Statut : **verifie en jeu : present**
- Retours : isPendingFinish: bool
- Restrictions : ChecksForbiddenAspects

### `IsPlaying() -> isPlaying`
- Statut : **verifie en jeu : present**
- Retours : isPlaying: bool
- Restrictions : ChecksForbiddenAspects

### `IsReverse() -> isReverse`
- Statut : **verifie en jeu : present**
- Retours : isReverse: bool
- Restrictions : ChecksForbiddenAspects

### `IsSetToFinalAlpha() -> isSetToFinalAlpha`
- Statut : **verifie en jeu : present**
- Retours : isSetToFinalAlpha: bool

### `Pause()`
- Statut : **verifie en jeu : present**

### `Play(reverse, offset)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameEffects)
- Arguments : reverse: bool = False; offset: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `RemoveAnimations()`
- Statut : **verifie en jeu : present**

### `Restart(reverse, offset)`
- Statut : **verifie en jeu : present**
- Arguments : reverse: bool = False; offset: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAnimationSpeedMultiplier(animationSpeedMultiplier)`
- Statut : **verifie en jeu : present**
- Arguments : animationSpeedMultiplier: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLooping(loopType)`
- Statut : **verifie en jeu : present**
- Arguments : loopType: LoopType
- Restrictions : SecretArguments=NotAllowed

### `SetPlaying(play)`
- Statut : **verifie en jeu : present**
- Arguments : play: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetScript(scriptTypeName, script)`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; script: LuaFunctionReference?
- Restrictions : ChecksForbiddenAspects, RequiresAssignableScript, SecretArguments=AllowedWhenUntainted

### `SetToFinalAlpha(setToFinalAlpha)`
- Statut : **verifie en jeu : present**
- Arguments : setToFinalAlpha: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Stop()`
- Statut : **verifie en jeu : present**

