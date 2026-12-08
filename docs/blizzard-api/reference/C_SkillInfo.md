---
title: Ref API - C_SkillInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SkillInfo` (namespace `C_SkillInfo`) : 8 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SkillInfo.AbandonSkill(skillLineID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : skillLineID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SkillInfo.CollapseSkillHeader(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SkillInfo.ExpandSkillHeader(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SkillInfo.GetNumSkillLines() -> numSkillLines`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : numSkillLines: number

### `C_SkillInfo.GetSelectedSkill() -> index`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : index: luaIndex

### `C_SkillInfo.GetSkillLineInfo(index) -> skillLineAttributes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Retours : skillLineAttributes: SkillLineAttributes?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SkillInfo.GetSkillLineInfoByID(ID) -> skillLineAttributes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : ID: number
- Retours : skillLineAttributes: SkillLineAttributes?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SkillInfo.SetSelectedSkill(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SKILL_LINES_CHANGED`
- Arguments : aucun documente

## Types

### `SkillLineAttributes` (Structure)
- Champs : skillID: number; name: cstring; isHeader: bool; isCollapsed: bool; rank: number; tempPoints: number; modifier: number; maxRank: number; isAbandonable: bool; stepCost: number; rankCost: number; minLevel: number; costType: number; parentSkillLineID: number; skillLineCategoryID: number; description: cstring

