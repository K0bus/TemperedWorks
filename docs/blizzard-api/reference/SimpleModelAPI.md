---
title: Ref API - SimpleModelAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleModelAPI` (fonctions globales) : 65 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AdvanceTime()`
- Statut : **verifie en jeu : present**

### `ClearFog()`
- Statut : **verifie en jeu : present**

### `ClearModel()`
- Statut : **verifie en jeu : present**

### `ClearTransform()`
- Statut : **verifie en jeu : present**

### `GetCameraDistance() -> distance`
- Statut : **verifie en jeu : present**
- Retours : distance: number

### `GetCameraFacing() -> radians`
- Statut : **verifie en jeu : present**
- Retours : radians: number

### `GetCameraPosition() -> positionX, positionY, positionZ`
- Statut : **verifie en jeu : present**
- Retours : positionX: number; positionY: number; positionZ: number

### `GetCameraRoll() -> radians`
- Statut : **verifie en jeu : present**
- Retours : radians: number

### `GetCameraTarget() -> targetX, targetY, targetZ`
- Statut : **verifie en jeu : present**
- Retours : targetX: number; targetY: number; targetZ: number

### `GetDesaturation() -> strength`
- Statut : **verifie en jeu : present**
- Retours : strength: number

### `GetFacing() -> facing`
- Statut : **verifie en jeu : present**
- Retours : facing: number

### `GetFogColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetFogFar() -> fogFar`
- Statut : **verifie en jeu : present**
- Retours : fogFar: number

### `GetFogNear() -> fogNear`
- Statut : **verifie en jeu : present**
- Retours : fogNear: number

### `GetLight() -> enabled, light`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool; light: ModelLight

### `GetModelAlpha() -> alpha`
- Statut : **verifie en jeu : present**
- Retours : alpha: number

### `GetModelDrawLayer() -> layer, sublayer`
- Statut : **verifie en jeu : present**
- Retours : layer: DrawLayer; sublayer: number

### `GetModelFileID() -> modelFileID`
- Statut : **verifie en jeu : present**
- Retours : modelFileID: fileID

### `GetModelScale() -> scale`
- Statut : **verifie en jeu : present**
- Retours : scale: number

### `GetPaused() -> paused`
- Statut : **verifie en jeu : present**
- Retours : paused: bool

### `GetPitch() -> pitch`
- Statut : **verifie en jeu : present**
- Retours : pitch: number

### `GetPosition() -> positionX, positionY, positionZ`
- Statut : **verifie en jeu : present**
- Retours : positionX: number; positionY: number; positionZ: number

### `GetRoll() -> roll`
- Statut : **verifie en jeu : present**
- Retours : roll: number

### `GetShadowEffect() -> strength`
- Statut : **verifie en jeu : present**
- Retours : strength: number

### `GetViewInsets() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit

### `GetViewTranslation() -> x, y`
- Statut : **verifie en jeu : present**
- Retours : x: uiUnit; y: uiUnit

### `GetWorldScale() -> worldScale`
- Statut : **verifie en jeu : present**
- Retours : worldScale: number

### `HasAttachmentPoints() -> hasAttachmentPoints`
- Statut : **verifie en jeu : present**
- Retours : hasAttachmentPoints: bool

### `HasCustomCamera() -> hasCustomCamera`
- Statut : **verifie en jeu : present**
- Retours : hasCustomCamera: bool

### `IsUsingModelCenterToTransform() -> useCenter`
- Statut : **verifie en jeu : present**
- Retours : useCenter: bool

### `MakeCurrentCameraCustom()`
- Statut : **verifie en jeu : present**

### `ReplaceIconTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: FileAsset
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCamera(cameraIndex)`
- Statut : **verifie en jeu : present**
- Arguments : cameraIndex: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraDistance(distance)`
- Statut : **verifie en jeu : present**
- Arguments : distance: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraFacing(radians)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraPosition(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraRoll(radians)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraTarget(targetX, targetY, targetZ)`
- Statut : **verifie en jeu : present**
- Arguments : targetX: number; targetY: number; targetZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCustomCamera(cameraIndex)`
- Statut : **verifie en jeu : present**
- Arguments : cameraIndex: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesaturation(strength)`
- Statut : **verifie en jeu : present**
- Arguments : strength: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFacing(facing)`
- Statut : **verifie en jeu : present**
- Arguments : facing: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogFar(fogFar)`
- Statut : **verifie en jeu : present**
- Arguments : fogFar: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogNear(fogNear)`
- Statut : **verifie en jeu : present**
- Arguments : fogNear: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetGlow(glow)`
- Statut : **verifie en jeu : present**
- Arguments : glow: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetGradientMask(grad0, grad1, grad2, grad3)`
- Statut : **verifie en jeu : present**
- Arguments : grad0: number; grad1: number; grad2: number; grad3: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLight(enabled, light)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool; light: ModelLight
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModel(asset, noMip)`
- Statut : **verifie en jeu : present**
- Arguments : asset: ModelAsset; noMip: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelAlpha(alpha)`
- Statut : **verifie en jeu : present**
- Arguments : alpha: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelDrawLayer(layer)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelScale(scale)`
- Statut : **verifie en jeu : present**
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetParticlesEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPaused(paused)`
- Statut : **verifie en jeu : present**
- Arguments : paused: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPitch(pitch)`
- Statut : **verifie en jeu : present**
- Arguments : pitch: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPosition(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRoll(roll)`
- Statut : **verifie en jeu : present**
- Arguments : roll: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSequence(sequence)`
- Statut : **verifie en jeu : present**
- Arguments : sequence: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSequenceTime(sequence, timeOffset)`
- Statut : **verifie en jeu : present**
- Arguments : sequence: number; timeOffset: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowEffect(strength)`
- Statut : **verifie en jeu : present**
- Arguments : strength: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTransform(translation, rotation, scale)`
- Statut : **verifie en jeu : present**
- Arguments : translation: vector3?; rotation: vector3?; scale: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseGBuffer(useGBuffer)`
- Statut : **verifie en jeu : present**
- Arguments : useGBuffer: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `SetViewInsets(left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Arguments : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetViewTranslation(x, y)`
- Statut : **verifie en jeu : present**
- Arguments : x: uiUnit; y: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TransformCameraSpaceToModelSpace(cameraPosition) -> modelPosition`
- Statut : **verifie en jeu : present**
- Arguments : cameraPosition: vector3
- Retours : modelPosition: vector3
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UseModelCenterToTransform(useCenter)`
- Statut : **verifie en jeu : present**
- Arguments : useCenter: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

