---
title: Ref API - C_PlayerChoice
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PlayerChoice` (namespace `C_PlayerChoice`) : 7 fonctions, 2 evenements, 8 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PlayerChoice.GetCurrentPlayerChoiceInfo() -> choiceInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PlayerChoice)
- Retours : choiceInfo: PlayerChoiceInfo
- Restrictions : MayReturnNothing

### `C_PlayerChoice.GetNumRerolls() -> numRerolls`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerChoice)
- Retours : numRerolls: number

### `C_PlayerChoice.GetRemainingTime() -> remainingTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PlayerChoice)
- Retours : remainingTime: number?

### `C_PlayerChoice.IsWaitingForPlayerChoiceResponse() -> isWaitingForResponse`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerChoice, Game)
- Retours : isWaitingForResponse: bool

### `C_PlayerChoice.OnUIClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerChoice)

### `C_PlayerChoice.RequestRerollPlayerChoice()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerChoice)

### `C_PlayerChoice.SendPlayerChoiceResponse(responseID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerChoice)
- Arguments : responseID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PLAYER_CHOICE_CLOSE`
- Arguments : aucun documente

### `PLAYER_CHOICE_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `PlayerChoiceRarity` (Enumeration)
- Valeurs : Common=0, Uncommon=1, Rare=2, Epic=3

### `PlayerChoiceInfo` (Structure)
- Champs : objectGUID: WOWGUID; choiceID: number; questionText: string; pendingChoiceText: string; uiTextureKit: textureKit; hideWarboardHeader: bool; keepOpenAfterChoice: bool; requiresSelection: bool; hideAnswerArt: bool; playerChoiceLayout: PlayerChoiceLayout; options: table<PlayerChoiceOptionInfo>; soundKitID: number?; closeUISoundKitID: number?

### `PlayerChoiceOptionButtonInfo` (Structure)
- Champs : id: number; text: string; disabled: bool; showCheckmark: bool; hideButtonShowText: bool; selected: bool; confirmation: string?; tooltip: string?; rewardQuestID: number?; soundKitID: number?; listText: string?

### `PlayerChoiceOptionInfo` (Structure)
- Champs : id: number; description: string; header: string; choiceArtID: number; desaturatedArt: bool; disabledOption: bool; hasRewards: bool; rewardInfo: PlayerChoiceOptionRewardInfo; uiTextureKit: textureKit; maxStacks: number; buttons: table<PlayerChoiceOptionButtonInfo>; widgetSetID: number?; spellID: number?; rarity: PlayerChoiceRarity?; typeArtID: number?; headerIconAtlasElement: string?; subHeader: string?; consolidateWidgets: bool

### `PlayerChoiceOptionRewardInfo` (Structure)
- Champs : currencyRewards: table<PlayerChoiceRewardCurrencyInfo>; itemRewards: table<PlayerChoiceRewardItemInfo>; repRewards: table<PlayerChoiceRewardReputationInfo>

### `PlayerChoiceRewardCurrencyInfo` (Structure)
- Champs : currencyId: number; name: string; currencyTexture: number; quantity: number; isCurrencyContainer: bool

### `PlayerChoiceRewardItemInfo` (Structure)
- Champs : itemId: number; name: string; quantity: number

### `PlayerChoiceRewardReputationInfo` (Structure)
- Champs : factionId: number; quantity: number

