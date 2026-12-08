---
title: Ref API - C_ModelInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ModelInfo` (namespace `C_ModelInfo`) : 8 fonctions, 1 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ModelInfo.AddActiveModelScene(modelSceneFrame, modelSceneID)`
- Statut : **verifie en jeu : present**
- Role : This function does nothing in public clients
- Usage dans l'UI Blizzard : 2 appels (SharedXML)
- Arguments : modelSceneFrame: ModelSceneFrame; modelSceneID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.AddActiveModelSceneActor(modelSceneFrameActor, modelSceneActorID)`
- Statut : **verifie en jeu : present**
- Role : This function does nothing in public clients
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : modelSceneFrameActor: ModelSceneFrameActor; modelSceneActorID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.ClearActiveModelScene(modelSceneFrame)`
- Statut : **verifie en jeu : present**
- Role : This function does nothing in public clients
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : modelSceneFrame: ModelSceneFrame
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.ClearActiveModelSceneActor(modelSceneFrameActor)`
- Statut : **verifie en jeu : present**
- Role : This function does nothing in public clients
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : modelSceneFrameActor: ModelSceneFrameActor
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.GetModelSceneActorDisplayInfoByID(modelActorDisplayID) -> actorDisplayInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PerksProgram, SharedXML, CatalogShopSharedUtil)
- Arguments : modelActorDisplayID: number
- Retours : actorDisplayInfo: UIModelSceneActorDisplayInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.GetModelSceneActorInfoByID(modelActorID) -> actorInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (CatalogShopSharedUtil, SharedXML, PerksProgram)
- Arguments : modelActorID: number
- Retours : actorInfo: UIModelSceneActorInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.GetModelSceneCameraInfoByID(modelSceneCameraID) -> modelSceneCameraInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXML, CatalogShopSharedUtil, PerksProgram)
- Arguments : modelSceneCameraID: number
- Retours : modelSceneCameraInfo: UIModelSceneCameraInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ModelInfo.GetModelSceneInfoByID(modelSceneID) -> modelSceneType, modelCameraIDs, modelActorsIDs, flags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (CatalogShopSharedUtil, SharedXML, PerksProgram)
- Arguments : modelSceneID: number
- Retours : modelSceneType: ModelSceneType; modelCameraIDs: table<number>; modelActorsIDs: table<number>; flags: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `UI_MODEL_SCENE_INFO_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `UIModelSceneActorDisplayInfo` (Structure)
- Champs : animation: number; animationVariation: number; animSpeed: number; animationKitID: number?; spellVisualKitID: number?; alpha: number; scale: number

### `UIModelSceneActorInfo` (Structure)
- Champs : modelActorID: number; scriptTag: cstring; position: vector3; yaw: number; pitch: number; roll: number; normalizeScaleAggressiveness: number?; useCenterForOriginX: bool; useCenterForOriginY: bool; useCenterForOriginZ: bool; modelActorDisplayID: number?

### `UIModelSceneCameraInfo` (Structure)
- Champs : modelSceneCameraID: number; scriptTag: cstring; cameraType: cstring; target: vector3; yaw: number; pitch: number; roll: number; zoomDistance: number; minZoomDistance: number; maxZoomDistance: number; zoomedTargetOffset: vector3; zoomedYawOffset: number; zoomedPitchOffset: number; zoomedRollOffset: number; flags: ModelSceneSetting

