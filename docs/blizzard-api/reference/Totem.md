---
title: Ref API - Totem
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Totem` (fonctions globales) : 7 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `DestroyTotem(slot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, UnitFrame)
- Arguments : slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetNumTotemSlots() -> numSlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Retours : numSlots: number

### `GetTotemCannotDismiss(slot) -> cannotDismiss`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : slot: luaIndex
- Retours : cannotDismiss: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetTotemDuration(slot) -> duration`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Retours : duration: LuaDurationObject
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetTotemInfo(slot) -> haveTotem, totemName, startTime, duration, icon, modRate, spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CooldownViewer, ActionBar, UnitFrame)
- Arguments : slot: luaIndex
- Retours : haveTotem: bool; totemName: cstring; startTime: number; duration: number; icon: fileID; modRate: number; spellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenTotemSlotSecret

### `GetTotemTimeLeft(slot) -> timeLeft`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : slot: luaIndex
- Retours : timeLeft: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenTotemSlotSecret

### `TargetTotem(slot)`
- Statut : **verifie en jeu : present**
- Arguments : slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `TotemInfoScript` (Structure)
- Champs : haveTotem: bool; totemName: cstring; startTime: number; duration: number; icon: fileID; modRate: number; spellID: number

