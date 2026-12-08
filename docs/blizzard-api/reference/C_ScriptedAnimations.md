---
title: Ref API - C_ScriptedAnimations
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ScriptedAnimations` (namespace `C_ScriptedAnimations`) : 1 fonctions, 1 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ScriptedAnimations.GetAllScriptedAnimationEffects() -> scriptedAnimationEffects`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : scriptedAnimationEffects: table<ScriptedAnimationEffect>

## Evenements

### `SCRIPTED_ANIMATIONS_UPDATE`
- Arguments : aucun documente

## Types

### `ScriptedAnimationBehavior` (Enumeration)
- Valeurs : None=0, TargetShake=1, TargetKnockBack=2, SourceRecoil=3, SourceCollideWithTarget=4, UIParentShake=5

### `ScriptedAnimationFlags` (Enumeration)
- Valeurs : UseTargetAsSource=1

### `ScriptedAnimationTrajectory` (Enumeration)
- Valeurs : AtSource=0, AtTarget=1, Straight=2, CurveLeft=3, CurveRight=4, CurveRandom=5, HalfwayBetween=6

### `ScriptedAnimationEffect` (Structure)
- Champs : id: number; visual: fileID; visualScale: number; duration: number; trajectory: ScriptedAnimationTrajectory; yawRadians: number; pitchRadians: number; rollRadians: number; offsetX: number; offsetY: number; offsetZ: number; animation: number; animationSpeed: number; alpha: number; useTargetAsSource: bool; startBehavior: ScriptedAnimationBehavior?; startSoundKitID: number?; finishEffectID: number?; finishBehavior: ScriptedAnimationBehavior?; finishSoundKitID: number?; startAlphaFade: number?; startAlphaFadeDuration: number?; endAlphaFade: number?; endAlphaFadeDuration: number?; animationStartOffset: number?; loopingSoundKitID: number?; particleOverrideScale: number?

