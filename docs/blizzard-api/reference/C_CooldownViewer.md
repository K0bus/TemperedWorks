---
title: Ref API - C_CooldownViewer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CooldownViewer` (namespace `C_CooldownViewer`) : 7 fonctions, 3 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CooldownViewer.GetCooldownViewerCategorySet(category, allowUnlearned) -> cooldownIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : category: CooldownViewerCategory; allowUnlearned: bool = False
- Retours : cooldownIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CooldownViewer.GetCooldownViewerCooldownInfo(cooldownID) -> cooldownInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CooldownViewer)
- Arguments : cooldownID: number
- Retours : cooldownInfo: CooldownViewerCooldown
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CooldownViewer.GetGroupBuffItems() -> groupBuffItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CooldownViewer)
- Retours : groupBuffItems: table<GroupBuffItem>

### `C_CooldownViewer.GetLayoutData() -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Retours : data: cstring

### `C_CooldownViewer.GetValidAlertTypes(cooldownID) -> validAlertTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : cooldownID: number
- Retours : validAlertTypes: table<CooldownViewerAlertEventType>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CooldownViewer.IsCooldownViewerAvailable() -> isAvailable, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame, CooldownViewer, Settings_Shared)
- Retours : isAvailable: bool; failureReason: string

### `C_CooldownViewer.SetLayoutData(data)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : data: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `COOLDOWN_VIEWER_DATA_LOADED`
- Arguments : aucun documente

### `COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED`
- Arguments : baseSpellID: number; overrideSpellID: number?

### `COOLDOWN_VIEWER_TABLE_HOTFIXED`
- Arguments : aucun documente

## Types

### `CooldownViewerCooldown` (Structure)
- Champs : cooldownID: number; spellID: number?; spellCategoryID: number?; overrideSpellID: number?; overrideTooltipSpellID: number?; equipSlot: luaIndex?; buffSlot: luaIndex?; linkedSpellIDs: table<number>; selfAura: bool; hasAura: bool; charges: bool; isKnown: bool; isInvisible: bool; flags: CooldownSetSpellFlags; category: CooldownViewerCategory

### `GroupBuffItem` (Structure)
- Champs : spellID: number; displaySpellID: number; name: cstring; iconID: fileID; flags: GroupBuffItemFlags; isKnown: bool

