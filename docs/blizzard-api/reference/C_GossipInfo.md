---
title: Ref API - C_GossipInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GossipInfo` (namespace `C_GossipInfo`) : 20 fonctions, 7 evenements, 10 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GossipInfo.CloseGossip()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (NewPlayerExperienceGuide, UIPanels_Game, TorghastLevelPicker)

### `C_GossipInfo.ForceGossip() -> forceGossip`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : forceGossip: bool

### `C_GossipInfo.GetActiveQuests() -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (BoostTutorial, UIPanels_Game)
- Retours : info: table<GossipQuestUIInfo>

### `C_GossipInfo.GetAvailableQuests() -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : info: table<GossipQuestUIInfo>

### `C_GossipInfo.GetCompletedOptionDescriptionString() -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TorghastLevelPicker)
- Retours : description: string?

### `C_GossipInfo.GetCustomGossipDescriptionString() -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TorghastLevelPicker)
- Retours : description: string?

### `C_GossipInfo.GetFriendshipReputation(friendshipFactionID) -> reputationInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (UIPanels_Game, StatusTrackingBar, DelvesCompanionConfiguration)
- Arguments : friendshipFactionID: number
- Retours : reputationInfo: FriendshipReputationInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.GetFriendshipReputationRanks(friendshipFactionID) -> rankInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, StatusTrackingBar, DelvesCompanionConfiguration)
- Arguments : friendshipFactionID: number
- Retours : rankInfo: FriendshipReputationRankInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.GetNumActiveQuests() -> numQuests`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (BoostTutorial, UIPanels_Game)
- Retours : numQuests: number

### `C_GossipInfo.GetNumAvailableQuests() -> numQuests`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (BoostTutorial, UIPanels_Game)
- Retours : numQuests: number

### `C_GossipInfo.GetOptionUIWidgetSetsAndTypesByOptionID(gossipOptionID) -> gossipOptionUIWidgetSetsAndTypes`
- Statut : **verifie en jeu : present**
- Arguments : gossipOptionID: number
- Retours : gossipOptionUIWidgetSetsAndTypes: table<GossipOptionUIWidgetSetAndType>?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.GetOptions() -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, TutorialManager, NewPlayerExperienceGuide)
- Retours : info: table<GossipOptionUIInfo>

### `C_GossipInfo.GetPoiForUiMapID(uiMapID) -> gossipPoiID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : gossipPoiID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.GetPoiInfo(uiMapID, gossipPoiID) -> gossipPoiInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number; gossipPoiID: number
- Retours : gossipPoiInfo: GossipPoiInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.GetText() -> gossipText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TorghastLevelPicker, UIPanels_Game)
- Retours : gossipText: cstring

### `C_GossipInfo.RefreshOptions()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TorghastLevelPicker)

### `C_GossipInfo.SelectActiveQuest(optionID)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : optionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.SelectAvailableQuest(optionID)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : optionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.SelectOption(optionID, text, confirmed)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : optionID: number; text: cstring?; confirmed: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GossipInfo.SelectOptionByIndex(optionID, text, confirmed)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, TorghastLevelPicker, NewPlayerExperienceGuide)
- Arguments : optionID: number; text: cstring?; confirmed: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `DYNAMIC_GOSSIP_POI_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GOSSIP_CLOSED`
- Arguments : interactionIsContinuing: bool

### `GOSSIP_CONFIRM`
- Arguments : gossipID: number; text: string; cost: WOWMONEY

### `GOSSIP_CONFIRM_CANCEL`
- Arguments : aucun documente

### `GOSSIP_ENTER_CODE`
- Arguments : gossipID: number

### `GOSSIP_OPTIONS_REFRESHED`
- Arguments : aucun documente

### `GOSSIP_SHOW`
- Arguments : uiTextureKit: textureKit?

## Types

### `GossipOptionRewardType` (Enumeration)
- Valeurs : Item=0, Currency=1

### `GossipOptionStatus` (Enumeration)
- Valeurs : Available=0, Unavailable=1, Locked=2, AlreadyComplete=3

### `GossipOptionUIWidgetSetTypes` (Enumeration)
- Valeurs : Modifiers=0, Background=1

### `FriendshipReputationInfo` (Structure)
- Champs : friendshipFactionID: number; standing: number; maxRep: number; name: string?; text: string; texture: number; reaction: string; reactionThreshold: number; nextThreshold: number?; reversedColor: bool; overrideColor: number?

### `FriendshipReputationRankInfo` (Structure)
- Champs : currentLevel: number; maxLevel: number

### `GossipOptionRewardInfo` (Structure)
- Champs : id: number; quantity: number; rewardType: GossipOptionRewardType; context: ItemCreationContext

### `GossipOptionUIInfo` (Structure)
- Champs : gossipOptionID: number?; name: string; icon: fileID; rewards: table<GossipOptionRewardInfo>; status: GossipOptionStatus; spellID: number?; flags: number; overrideIconID: fileID?; selectOptionWhenOnlyOption: bool; orderIndex: number; failureDescription: string?

### `GossipOptionUIWidgetSetAndType` (Structure)
- Champs : widgetType: number; uiWidgetSetID: number

### `GossipPoiInfo` (Structure)
- Champs : name: string; textureIndex: number; position: vector2; inBattleMap: bool

### `GossipQuestUIInfo` (Structure)
- Champs : title: string; questLevel: number; isTrivial: bool; frequency: number?; repeatable: bool?; isComplete: bool?; isLegendary: bool; isIgnored: bool; questID: number; isImportant: bool; isMeta: bool; questInfoID: number

