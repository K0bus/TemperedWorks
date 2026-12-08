---
title: Ref API - C_LossOfControl
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LossOfControl` (namespace `C_LossOfControl`) : 5 fonctions, 6 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LossOfControl.GetActiveLossOfControlData(index) -> event`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML)
- Arguments : index: luaIndex
- Retours : event: LossOfControlData?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenLossOfControlRestricted

### `C_LossOfControl.GetActiveLossOfControlDataByUnit(unitToken, index) -> event`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Commentator, NamePlates, UnitFrame)
- Arguments : unitToken: UnitToken; index: luaIndex
- Retours : event: LossOfControlData?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenLossOfControlRestricted

### `C_LossOfControl.GetActiveLossOfControlDataCount() -> count`
- Statut : **verifie en jeu : present**
- Retours : count: number

### `C_LossOfControl.GetActiveLossOfControlDataCountByUnit(unitToken) -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unitToken: UnitToken
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LossOfControl.GetActiveLossOfControlDuration(unitToken, index) -> duration`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitToken; index: luaIndex
- Retours : duration: LuaDurationObject?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LOSS_OF_CONTROL_ADDED`
- Arguments : unitTarget: UnitTokenVariant; effectIndex: luaIndex

### `LOSS_OF_CONTROL_COMMENTATOR_ADDED`
- Arguments : victim: WOWGUID; effectIndex: luaIndex

### `LOSS_OF_CONTROL_COMMENTATOR_UPDATE`
- Arguments : victim: WOWGUID
- Restrictions : UniqueEvent

### `LOSS_OF_CONTROL_UPDATE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `PLAYER_CONTROL_GAINED`
- Arguments : aucun documente

### `PLAYER_CONTROL_LOST`
- Arguments : aucun documente

## Types

### `LossOfControlData` (Structure)
- Champs : locType: cstring; spellID: number; displayText: cstring; iconTexture: number; startTime: number?; timeRemaining: number?; duration: number?; lockoutSchool: number; priority: number; displayType: number; auraInstanceID: number?

