---
title: Ref API - C_PingSecure
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PingManagerSecure` (namespace `C_PingSecure`) : 19 fonctions, 2 evenements, 11 types. Environnement : SecureOnly. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PingSecure.ClearHitTestPingInfo()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Restrictions : HasRestrictions

### `C_PingSecure.CreateFrame()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Restrictions : HasRestrictions

### `C_PingSecure.DisplayError(error)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 6 appels (PingUI)
- Arguments : error: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.GetTargetPingReceiver(mousePosX, mousePosY) -> frame`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : mousePosX: number; mousePosY: number
- Retours : frame: ScriptRegion
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SendHitTestPing(type) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : type: PingSubjectType?
- Retours : result: SendPingResult
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SendPlayerItemPing(itemID) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : itemID: number
- Retours : result: SendPingResult
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SendPlayerSpellCategoryPing(spellCategoryID) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : spellCategoryID: number
- Retours : result: SendPingResult
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SendPlayerSpellPing(spellID) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : spellID: number
- Retours : result: SendPingResult
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SendUnitPing(target, type, isPlayerResource) -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : target: WOWGUID; type: PingSubjectType?; isPlayerResource: bool?
- Retours : result: SendPingResult
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetHitTestPingTarget(mousePosX, mousePosY, forcePointPing) -> state`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 3 appels (PingUI)
- Arguments : mousePosX: number; mousePosY: number; forcePointPing: bool?
- Retours : state: PingSetTargetState
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetHitTestTargetAndSendPing() -> result`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Retours : result: SendPingResult
- Restrictions : HasRestrictions

### `C_PingSecure.SetPendingPingOffScreenCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PendingPingOffScreenCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetPingCooldownStartedCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PingCooldownStartedCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetPingPinFrameAddedCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PingPinFrameAddedCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetPingPinFrameRemovedCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PingPinFrameRemovedCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetPingPinFrameScreenClampStateUpdatedCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PingPinFrameScreenClampStateUpdatedCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetPingRadialWheelCreatedCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: PingRadialWheelCreatedCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetSendMacroPingCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: SendMacroPingCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PingSecure.SetTogglePingListenerCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : cb: TogglePingListenerCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `UNIT_PING_PIN_ADDED`
- Arguments : guid: WOWGUID; uiTextureKit: textureKit
- Restrictions : HasRestrictions

### `UNIT_PING_PIN_REMOVED`
- Arguments : guid: WOWGUID
- Restrictions : HasRestrictions

## Types

### `PingActionCooldownUIInfo` (Structure)
- Champs : durationMs: number = 0; remainingMs: number = 0

### `PingActionUIInfo` (Structure)
- Champs : spellID: number = 0; itemID: number = 0; textureFileDataID: number = 0; cooldownInfo: PingActionCooldownUIInfo?; spellCategoryID: number = 0

### `SendPingResult` (Structure)
- Champs : type: PingSubjectType?; result: PingResult

### `PendingPingOffScreenCallback` (CallbackType)

### `PingCooldownStartedCallback` (CallbackType)

### `PingPinFrameAddedCallback` (CallbackType)

### `PingPinFrameRemovedCallback` (CallbackType)

### `PingPinFrameScreenClampStateUpdatedCallback` (CallbackType)

### `PingRadialWheelCreatedCallback` (CallbackType)

### `SendMacroPingCallback` (CallbackType)

### `TogglePingListenerCallback` (CallbackType)

