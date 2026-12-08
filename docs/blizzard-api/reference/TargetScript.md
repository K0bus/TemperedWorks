---
title: Ref API - TargetScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TargetScript` (fonctions globales) : 24 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AssistUnit(name, exactMatch)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase, FrameXML)
- Arguments : name: cstring = ; exactMatch: bool = False
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `AttackTarget()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GamepadActionBars)

### `ClearFocus()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UnitPopupShared, ChatFrameBase, EditMode)

### `ClearTarget() -> willMakeChange`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Commentator, GamepadActionBars, Game)
- Retours : willMakeChange: bool

### `FocusUnit(name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (EditMode, Deprecated_ArenaUI, ChatFrameBase)
- Arguments : name: cstring = 
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `IsTargetLoose() -> isTargetLoose`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Retours : isTargetLoose: bool

### `SetPreferredGamepadInteractTarget(unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Arguments : unit: UnitToken?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `TargetDirectionEnemy(facing, coneAngle)`
- Statut : **verifie en jeu : present**
- Arguments : facing: number; coneAngle: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetDirectionFinished()`
- Statut : **verifie en jeu : present**

### `TargetDirectionFriend(facing, coneAngle)`
- Statut : **verifie en jeu : present**
- Arguments : facing: number; coneAngle: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetLastEnemy()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `TargetLastFriend()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `TargetLastTarget()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `TargetNearest(reverse)`
- Statut : **verifie en jeu : present**
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestEnemy(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadTargeting, ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestEnemyPlayer(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestFriend(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadTargeting, ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestFriendPlayer(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestPartyMember(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetNearestRaidMember(reverse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : reverse: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetPriorityHighlightEnd()`
- Statut : **verifie en jeu : present**

### `TargetPriorityHighlightStart(useStartDelay)`
- Statut : **verifie en jeu : present**
- Arguments : useStartDelay: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TargetToggle()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `TargetUnit(name, exactMatch)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (EditMode, UnitPopupShared, GamepadActionBars)
- Arguments : name: cstring = ; exactMatch: bool = False
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

