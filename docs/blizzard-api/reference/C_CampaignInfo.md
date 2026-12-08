---
title: Ref API - C_CampaignInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WarCampaign` (namespace `C_CampaignInfo`) : 10 fonctions, 0 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CampaignInfo.GetAvailableCampaigns() -> campaignIDs`
- Statut : **verifie en jeu : present**
- Retours : campaignIDs: table<number>

### `C_CampaignInfo.GetCampaignChapterInfo(campaignChapterID) -> campaignChapterInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectAPI, UIPanels_Game)
- Arguments : campaignChapterID: number
- Retours : campaignChapterInfo: CampaignChapterInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetCampaignID(questID) -> campaignID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questID: number
- Retours : campaignID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetCampaignInfo(campaignID) -> campaignInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : campaignID: number
- Retours : campaignInfo: CampaignInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetChapterIDs(campaignID) -> chapterIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : campaignID: number
- Retours : chapterIDs: table<number>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetCurrentChapterID(campaignID) -> currentChapterID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : campaignID: number
- Retours : currentChapterID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetFailureReason(campaignID) -> failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : campaignID: number
- Retours : failureReason: CampaignFailureReason?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.GetState(campaignID) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : campaignID: number
- Retours : state: CampaignState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.IsCampaignQuest(questID) -> isCampaignQuest`
- Statut : **verifie en jeu : present**
- Arguments : questID: number
- Retours : isCampaignQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CampaignInfo.SortAsNormalQuest(campaignID) -> sortAsNormalQuest`
- Statut : **verifie en jeu : present**
- Arguments : campaignID: number
- Retours : sortAsNormalQuest: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `CampaignState` (Enumeration)
- Valeurs : Invalid=0, Complete=1, InProgress=2, Stalled=3

### `CampaignChapterInfo` (Structure)
- Champs : name: cstring; description: cstring; rewardQuestID: number

### `CampaignFailureReason` (Structure)
- Champs : text: string; questID: number?; mapID: number?

### `CampaignInfo` (Structure)
- Champs : name: cstring; description: cstring; uiTextureKit: textureKit; isWarCampaign: bool; usesNormalQuestIcons: bool; isContainerCampaign: bool; sortAsNormalQuest: bool; hideFutureChapters: bool

