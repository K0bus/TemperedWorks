---
title: Ref API - C_QuestOffer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestOffer` (namespace `C_QuestOffer`) : 4 fonctions, 5 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestOffer.GetHideRequiredItems() -> hideRequiredItems`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : hideRequiredItems: bool

### `C_QuestOffer.GetQuestOfferMajorFactionReputationRewards() -> reputationRewards`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : reputationRewards: table<QuestRewardReputationInfo>
- Restrictions : MayReturnNothing

### `C_QuestOffer.GetQuestRequiredCurrencyInfo(questRewardIndex) -> questRequiredCurrencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questRewardIndex: luaIndex
- Retours : questRequiredCurrencyInfo: QuestRequiredCurrencyInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestOffer.GetQuestRewardCurrencyInfo(questInfoType, questRewardIndex) -> questRewardCurrencyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : questInfoType: cstring; questRewardIndex: luaIndex
- Retours : questRewardCurrencyInfo: QuestRewardCurrencyInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `QUEST_ACCEPT_CONFIRM`
- Arguments : name: cstring; questTitle: cstring; questID: number

### `QUEST_FINISHED`
- Arguments : aucun documente

### `QUEST_GREETING`
- Arguments : aucun documente

### `QUEST_ITEM_UPDATE`
- Arguments : aucun documente

### `QUEST_PROGRESS`
- Arguments : aucun documente

## Types

### `QuestRequiredCurrencyInfo` (Structure)
- Champs : texture: fileID; name: cstring; currencyID: number; quality: number; requiredAmount: number

