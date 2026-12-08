---
title: Ref API - C_PlayerInteractionManager
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PlayerInteractionManager` (namespace `C_PlayerInteractionManager`) : 8 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PlayerInteractionManager.ClearInteraction(type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (StaticPopup_Game, ProfessionsCustomerOrders, HousingBulletinBoard)
- Arguments : type: PlayerInteractionType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInteractionManager.ConfirmationInteraction(type)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : type: PlayerInteractionType?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInteractionManager.InteractUnit(unit, exactMatch, looseTargeting) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, GamepadActionBars)
- Arguments : unit: string; exactMatch: bool = False; looseTargeting: bool = True
- Retours : success: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_PlayerInteractionManager.IsInteractingWithNpcOfType(type) -> interacting`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GuildRename)
- Arguments : type: PlayerInteractionType
- Retours : interacting: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInteractionManager.IsReplacingUnit() -> replacing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Retours : replacing: bool

### `C_PlayerInteractionManager.IsValidNPCInteraction(type) -> isValidInteraction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : type: PlayerInteractionType
- Retours : isValidInteraction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInteractionManager.ReopenInteraction()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `C_PlayerInteractionManager.ShardTransferConfirm()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)

## Evenements

### `PLAYER_INTERACTION_MANAGER_FRAME_HIDE`
- Arguments : type: PlayerInteractionType

### `PLAYER_INTERACTION_MANAGER_FRAME_SHOW`
- Arguments : type: PlayerInteractionType

