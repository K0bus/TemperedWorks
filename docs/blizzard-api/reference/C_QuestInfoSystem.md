---
title: Ref API - C_QuestInfoSystem
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestInfoSystem` (namespace `C_QuestInfoSystem`) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestInfoSystem.GetQuestClassification(questID, questInfoID) -> classification`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (SharedMapDataProviders, FrameXMLUtil, UIPanels_Game)
- Arguments : questID: number?; questInfoID: number?
- Retours : classification: QuestClassification
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestHasShortExpirationWarning(questID) -> hasShortExpirationWarning`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number?
- Retours : hasShortExpirationWarning: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestLogRewardFavor(questID, clampFavorToCycleCap) -> amount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingDashboard, FrameXMLUtil, GameTooltip)
- Arguments : questID: number?; clampFavorToCycleCap: bool?
- Retours : amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestRewardCurrencies(questID) -> questRewardCurrencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, UIPanels_Game)
- Arguments : questID: number?
- Retours : questRewardCurrencyInfo: table<QuestRewardCurrencyInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestRewardSpellInfo(questID, spellID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, GameTooltip)
- Arguments : questID: number?; spellID: number
- Retours : info: QuestRewardSpellInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestRewardSpells(questID) -> spellIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, GameTooltip)
- Arguments : questID: number?
- Retours : spellIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.GetQuestShouldToastCompletion(questID) -> shouldToast`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML)
- Arguments : questID: number?
- Retours : shouldToast: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.HasQuestRewardCurrencies(questID) -> hasQuestRewardCurrencies`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, FrameXMLUtil, GameTooltip)
- Arguments : questID: number?
- Retours : hasQuestRewardCurrencies: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestInfoSystem.HasQuestRewardSpells(questID) -> hasRewardSpells`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameTooltip, UIPanels_Game)
- Arguments : questID: number?
- Retours : hasRewardSpells: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

