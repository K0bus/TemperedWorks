---
title: Ref API - FrameAPIModelSceneFrame
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIModelSceneFrame` (fonctions globales) : 47 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearFog()`
- Statut : **verifie en jeu : present**

### `CreateActor(name, template)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : name: cstring; template: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetActorAtIndex(index)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAllowOverlappedModels() -> allowOverlappedModels`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : allowOverlappedModels: bool

### `GetCameraFarClip() -> farClip`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : farClip: number

### `GetCameraFieldOfView() -> fov`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Field of view in radians
- Retours : fov: number

### `GetCameraForward() -> forwardX, forwardY, forwardZ`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : forwardX: number; forwardY: number; forwardZ: number

### `GetCameraNearClip() -> nearClip`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : nearClip: number

### `GetCameraPosition() -> positionX, positionY, positionZ`
- Statut : **verifie en jeu : present**
- Retours : positionX: number; positionY: number; positionZ: number

### `GetCameraRight() -> rightX, rightY, rightZ`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : rightX: number; rightY: number; rightZ: number

### `GetCameraUp() -> upX, upY, upZ`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : upX: number; upY: number; upZ: number

### `GetDrawLayer() -> layer, sublevel`
- Statut : **verifie en jeu : present**
- Retours : layer: DrawLayer; sublevel: number

### `GetFogColor() -> colorR, colorG, colorB`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number

### `GetFogFar() -> far`
- Statut : **verifie en jeu : present**
- Retours : far: number

### `GetFogNear() -> near`
- Statut : **verifie en jeu : present**
- Retours : near: number

### `GetLightAmbientColor() -> colorR, colorG, colorB`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : colorR: number; colorG: number; colorB: number

### `GetLightDiffuseColor() -> colorR, colorG, colorB`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : colorR: number; colorG: number; colorB: number

### `GetLightDirection() -> directionX, directionY, directionZ`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : directionX: number; directionY: number; directionZ: number

### `GetLightPosition() -> positionX, positionY, positionZ`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : positionX: number; positionY: number; positionZ: number

### `GetLightType() -> lightType`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : lightType: ModelLightType?

### `GetNumActors() -> numActors`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : numActors: number

### `GetViewInsets() -> insets`
- Statut : **verifie en jeu : present**
- Retours : insets: uiRect

### `GetViewTranslation() -> translationX, translationY`
- Statut : **verifie en jeu : present**
- Retours : translationX: number; translationY: number

### `IsLightVisible() -> isVisible`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isVisible: bool

### `Project3DPointTo2D(pointX, pointY, pointZ) -> point2DX, point2DY, depth`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : pointX: number; pointY: number; pointZ: number
- Retours : point2DX: number; point2DY: number; depth: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `SetAllowOverlappedModels(allowOverlappedModels)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : allowOverlappedModels: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraFarClip(farClip)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : farClip: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraFieldOfView(fov)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Field of view in radians
- Arguments : fov: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraNearClip(nearClip)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : nearClip: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraOrientationByAxisVectors(forwardX, forwardY, forwardZ, rightX, rightY, rightZ, upX, upY, upZ)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : forwardX: number; forwardY: number; forwardZ: number; rightX: number; rightY: number; rightZ: number; upX: number; upY: number; upZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraOrientationByYawPitchRoll(yaw, pitch, roll)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : yaw: number; pitch: number; roll: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraPosition(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesaturation(strength)`
- Statut : **verifie en jeu : present**
- Arguments : strength: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDrawLayer(layer)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogColor(colorR, colorG, colorB)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogFar(far)`
- Statut : **verifie en jeu : present**
- Arguments : far: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFogNear(near)`
- Statut : **verifie en jeu : present**
- Arguments : near: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightAmbientColor(colorR, colorG, colorB)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : colorR: number; colorG: number; colorB: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightDiffuseColor(colorR, colorG, colorB)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : colorR: number; colorG: number; colorB: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightDirection(directionX, directionY, directionZ)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : directionX: number; directionY: number; directionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightPosition(positionX, positionY, positionZ)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightType(lightType)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : lightType: ModelLightType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLightVisible(visible)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : visible: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPaused(paused, affectsGlobalPause)`
- Statut : **verifie en jeu : present**
- Arguments : paused: bool; affectsGlobalPause: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetViewInsets(insets)`
- Statut : **verifie en jeu : present**
- Arguments : insets: uiRect
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetViewTranslation(translationX, translationY)`
- Statut : **verifie en jeu : present**
- Arguments : translationX: number; translationY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TakeActor()`
- Statut : **en jeu : ABSENT** (la doc le liste)

