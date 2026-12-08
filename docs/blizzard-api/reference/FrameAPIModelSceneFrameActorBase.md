---
title: Ref API - FrameAPIModelSceneFrameActorBase
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIModelSceneFrameActorBase` (fonctions globales) : 50 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearModel()`
- Statut : **verifie en jeu : present**

### `GetActiveBoundingBox() -> boxBottom, boxTop`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : boxBottom: vector3; boxTop: vector3

### `GetAlpha() -> alpha`
- Statut : **verifie en jeu : present**
- Retours : alpha: number
- Restrictions : SecretReturnsForAspect

### `GetAnimation() -> animation`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : animation: AnimationDataEnum

### `GetAnimationBlendOperation() -> blendOp`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : blendOp: ModelBlendOperation

### `GetAnimationVariation() -> variation`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : variation: number

### `GetDesaturation() -> strength`
- Statut : **verifie en jeu : present**
- Retours : strength: number

### `GetMaxBoundingBox() -> boxBottom, boxTop`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : boxBottom: vector3; boxTop: vector3

### `GetModelFileID() -> file`
- Statut : **verifie en jeu : present**
- Retours : file: fileID

### `GetModelPath() -> path`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : path: string

### `GetModelUnitGUID() -> guid`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : guid: WOWGUID

### `GetParticleOverrideScale() -> scale`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : scale: number?

### `GetPitch() -> pitch`
- Statut : **verifie en jeu : present**
- Retours : pitch: number

### `GetPosition() -> positionX, positionY, positionZ`
- Statut : **verifie en jeu : present**
- Retours : positionX: number; positionY: number; positionZ: number

### `GetRoll() -> roll`
- Statut : **verifie en jeu : present**
- Retours : roll: number

### `GetScale() -> scale`
- Statut : **verifie en jeu : present**
- Retours : scale: number

### `GetSpellVisualKit() -> spellVisualKitID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : spellVisualKitID: number

### `GetYaw() -> yaw`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : yaw: number

### `Hide()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)

### `IsLoaded() -> isLoaded`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isLoaded: bool

### `IsPreferringModelCollisionBounds() -> preferringCollisionBounds`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : preferringCollisionBounds: bool

### `IsShown() -> isShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isShown: bool

### `IsUsingCenterForOrigin() -> x, y, z`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : x: bool; y: bool; z: bool

### `IsVisible() -> isVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isVisible: bool

### `PlayAnimationKit(animationKit, isLooping)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : animationKit: number; isLooping: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAlpha(alpha)`
- Statut : **verifie en jeu : present**
- Arguments : alpha: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetAnimation(animation, variation, animSpeed, animOffsetSeconds)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : animation: AnimationDataEnum; variation: number?; animSpeed: number = 1; animOffsetSeconds: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAnimationBlendOperation(blendOp)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : blendOp: ModelBlendOperation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesaturation(strength)`
- Statut : **verifie en jeu : present**
- Arguments : strength: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetGradientMask(gradientIndex0, gradientIndex1, gradientIndex2, gradientIndex3)`
- Statut : **verifie en jeu : present**
- Arguments : gradientIndex0: number; gradientIndex1: number; gradientIndex2: number; gradientIndex3: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetGradientMaskWithDyes(grad0DyeColorID, grad1DyeColorID, grad2DyeColorID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : grad0DyeColorID: number?; grad1DyeColorID: number?; grad2DyeColorID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelByCreatureDisplayID(creatureDisplayID, useActivePlayerCustomizations) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : creatureDisplayID: number; useActivePlayerCustomizations: bool = False
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelByFileID(asset, useMips) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : asset: FileAsset; useMips: bool = False
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelByPath(asset, useMips) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : asset: FileAsset; useMips: bool = False
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetModelByUnit(unit, sheatheWeapons, autoDress, hideWeapons, usePlayerNativeForm, holdBowString, customRaceID) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unit: UnitToken; sheatheWeapons: bool = False; autoDress: bool = True; hideWeapons: bool = False; usePlayerNativeForm: bool = True; holdBowString: bool = False; customRaceID: number?
- Retours : success: bool
- Restrictions : RequiresDeclassifiedUnitIdentity, SecretArguments=AllowedWhenUntainted

### `SetModelByUnitCreatureDisplayID(unit) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unit: UnitToken
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetParticleOverrideScale(scale)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scale: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPitch(pitch)`
- Statut : **verifie en jeu : present**
- Arguments : pitch: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPlayerModelFromGlues(characterIndex, sheatheWeapons, autoDress, hideWeapons, usePlayerNativeForm, customRaceID) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : characterIndex: number?; sheatheWeapons: bool = False; autoDress: bool = True; hideWeapons: bool = False; usePlayerNativeForm: bool = True; customRaceID: number?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPosition(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPreferModelCollisionBounds(preferCollisionBounds)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : If true, will try to use the collision bounds of models for sizing and centering. Will fall back to default model bounds if set to False, or if collision bounds are unavailable.
- Arguments : preferCollisionBounds: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRoll(roll)`
- Statut : **verifie en jeu : present**
- Arguments : roll: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetScale(scale)`
- Statut : **verifie en jeu : present**
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShown(show)`
- Statut : **verifie en jeu : present**
- Arguments : show: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpellVisualKit(spellVisualKitID, oneShot)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Arguments : spellVisualKitID: number = 0; oneShot: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUseCenterForOrigin(x, y, z)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : x: bool = False; y: bool = False; z: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetYaw(yaw)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : yaw: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Show()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterWarnings, UnitFrame)

### `StopAnimationKit()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `TryOn(itemLinkOrItemModifiedAppearanceID, handSlotName, spellEnchantmentID) -> reason`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : itemLinkOrItemModifiedAppearanceID: cstring; handSlotName: cstring?; spellEnchantmentID: number = 0
- Retours : reason: ItemTryOnReason?
- Restrictions : SecretArguments=AllowedWhenUntainted

