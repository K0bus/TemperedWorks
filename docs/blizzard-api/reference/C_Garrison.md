---
title: Ref API - C_Garrison
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GarrisonInfo` (namespace `C_Garrison`) : 40 fonctions, 65 evenements, 20 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Garrison.AddFollowerToMission(missionID, followerID, boardIndex) -> followerAdded`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonTemplates, GarrisonUI)
- Arguments : missionID: number; followerID: GarrisonFollower; boardIndex: number?
- Retours : followerAdded: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetAutoCombatDamageClassValues() -> damageClassStrings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Retours : damageClassStrings: table<AutoCombatDamageClassString>

### `C_Garrison.GetAutoMissionBoardState(missionID) -> targetInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Arguments : missionID: number
- Retours : targetInfo: table<AutoMissionTargetingInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetAutoMissionEnvironmentEffect(missionID) -> autoMissionEnvEffect`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonUI)
- Arguments : missionID: number
- Retours : autoMissionEnvEffect: AutoMissionEnvironmentEffect?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetAutoMissionTargetingInfo(missionID, followerID, casterBoardIndex) -> targetInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonUI)
- Arguments : missionID: number; followerID: GarrisonFollower; casterBoardIndex: number
- Retours : targetInfo: table<AutoMissionTargetingInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetAutoMissionTargetingInfoForSpell(missionID, autoCombatSpellID, casterBoardIndex) -> targetInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonUI)
- Arguments : missionID: number; autoCombatSpellID: number; casterBoardIndex: number
- Retours : targetInfo: table<AutoMissionTargetingInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetAutoTroops(followerType) -> autoTroopInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonTemplates)
- Arguments : followerType: number
- Retours : autoTroopInfo: table<AutoCombatTroopInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetCombatLogSpellInfo(autoCombatSpellID) -> spellInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GarrisonBase, GarrisonUI)
- Arguments : autoCombatSpellID: number
- Retours : spellInfo: AutoCombatSpellInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetCurrentCypherEquipmentLevel() -> equipmentLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OrderHallUI)
- Retours : equipmentLevel: number

### `C_Garrison.GetCurrentGarrTalentTreeFriendshipFactionID() -> currentGarrTalentTreeFriendshipFactionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OrderHallUI)
- Retours : currentGarrTalentTreeFriendshipFactionID: number?

### `C_Garrison.GetCurrentGarrTalentTreeID() -> currentGarrTalentTreeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (OrderHallUI)
- Retours : currentGarrTalentTreeID: number?

### `C_Garrison.GetCyphersToNextEquipmentLevel() -> cyphersToNext`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OrderHallUI)
- Retours : cyphersToNext: number?

### `C_Garrison.GetFollowerAutoCombatSpells(garrFollowerID, followerLevel) -> autoCombatSpells, autoCombatAutoAttack`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GarrisonTemplates, GarrisonUI, GarrisonBase)
- Arguments : garrFollowerID: GarrisonFollower; followerLevel: number
- Retours : autoCombatSpells: table<AutoCombatSpellInfo>; autoCombatAutoAttack: AutoCombatSpellInfo?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetFollowerAutoCombatStats(garrFollowerID) -> autoCombatInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GarrisonTemplates, GarrisonUI)
- Arguments : garrFollowerID: GarrisonFollower
- Retours : autoCombatInfo: FollowerAutoCombatStatsInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetFollowerMissionCompleteInfo(followerID) -> followerMissionCompleteInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonTemplates, GarrisonUI)
- Arguments : followerID: GarrisonFollower
- Retours : followerMissionCompleteInfo: FollowerMissionCompleteInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetGarrisonPlotsInstancesForMap(uiMapID) -> garrisonPlotInstances`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : garrisonPlotInstances: table<GarrisonPlotInstanceMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetGarrisonTalentTreeCurrencyTypes(garrTalentTreeID) -> garrTalentTreeCurrencyType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OrderHallUI)
- Arguments : garrTalentTreeID: number
- Retours : garrTalentTreeCurrencyType: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetGarrisonTalentTreeType(garrTalentTreeID) -> garrTalentTreeType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (OrderHallUI, CovenantSanctum)
- Arguments : garrTalentTreeID: number
- Retours : garrTalentTreeType: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetMaxCypherEquipmentLevel() -> maxEquipmentLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OrderHallUI)
- Retours : maxEquipmentLevel: number

### `C_Garrison.GetMissionCompleteEncounters(missionID) -> encounters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonTemplates, GarrisonUI)
- Arguments : missionID: number
- Retours : encounters: table<GarrisonEnemyEncounterInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetMissionDeploymentInfo(missionID) -> missionDeploymentInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GarrisonTemplates, GarrisonUI)
- Arguments : missionID: number
- Retours : missionDeploymentInfo: MissionDeploymentInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetMissionEncounterIconInfo(missionID) -> missionEncounterIconInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GarrisonUI, GarrisonTemplates, FrameXML)
- Arguments : missionID: number
- Retours : missionEncounterIconInfo: MissionEncounterIconInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentInfo(talentID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (CovenantSanctum, OrderHallUI, AnimaDiversionUI)
- Arguments : talentID: number
- Retours : info: GarrisonTalentInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentPointsSpentInTalentTree(garrTalentTreeID) -> talentPoints`
- Statut : **verifie en jeu : present**
- Arguments : garrTalentTreeID: number
- Retours : talentPoints: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentTreeIDsByClassID(garrType, classID) -> treeIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (OrderHallUI, GarrisonUI)
- Arguments : garrType: number; classID: number
- Retours : treeIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentTreeInfo(treeID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CovenantSanctum, PTRFeedback, OrderHallUI)
- Arguments : treeID: number
- Retours : info: GarrisonTalentTreeInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentTreeResetInfo(garrTalentTreeID) -> goldCost, currencyCosts`
- Statut : **verifie en jeu : present**
- Arguments : garrTalentTreeID: number
- Retours : goldCost: number; currencyCosts: table<GarrisonTalentCurrencyCostInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentTreeTalentPointResearchInfo(garrTalentID, researchRank, garrTalentTreeID, talentPointIndex, isRespec) -> goldCost, currencyCosts, durationSecs`
- Statut : **verifie en jeu : present**
- Arguments : garrTalentID: number; researchRank: number; garrTalentTreeID: number; talentPointIndex: number; isRespec: bool
- Retours : goldCost: number; currencyCosts: table<GarrisonTalentCurrencyCostInfo>; durationSecs: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.GetTalentUnlockWorldQuest(talentID) -> worldQuestID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AnimaDiversionUI)
- Arguments : talentID: number
- Retours : worldQuestID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Garrison.HasAdventures() -> hasAdventures`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Retours : hasAdventures: bool

### `C_Garrison.IsAtGarrisonMissionNPC() -> atGarrisonMissionNPC`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GarrisonUI)
- Retours : atGarrisonMissionNPC: bool

### `C_Garrison.IsEnvironmentCountered(missionID) -> environmentCountered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GarrisonUI)
- Arguments : missionID: number
- Retours : environmentCountered: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.IsFollowerOnCompletedMission(followerID) -> followerOnCompletedMission`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonTemplates)
- Arguments : followerID: GarrisonFollower
- Retours : followerOnCompletedMission: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.IsLandingPageMinimapButtonVisible(garrType) -> isLandingPageMinimapButtonVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Minimap)
- Arguments : garrType: number
- Retours : isLandingPageMinimapButtonVisible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.IsTalentConditionMet(talentID) -> isMet, failureString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantSanctum)
- Arguments : talentID: number
- Retours : isMet: bool; failureString: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.RegenerateCombatLog(missionID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Arguments : missionID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.RemoveFollowerFromMission(missionID, followerID, boardIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GarrisonUI, GarrisonTemplates)
- Arguments : missionID: number; followerID: GarrisonFollower; boardIndex: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.RushHealAllFollowers(followerType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Arguments : followerType: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.RushHealFollower(garrFollowerID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Arguments : garrFollowerID: GarrisonFollower
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Garrison.SetAutoCombatSpellFastForward(state)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Arguments : state: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `GARRISON_ARCHITECT_CLOSED`
- Arguments : aucun documente

### `GARRISON_ARCHITECT_OPENED`
- Arguments : followerTypeID: number

### `GARRISON_BUILDING_ACTIVATABLE`
- Arguments : buildingName: cstring; garrisonType: number

### `GARRISON_BUILDING_ACTIVATED`
- Arguments : garrisonPlotInstanceID: number; garrisonBuildingID: number

### `GARRISON_BUILDING_ERROR`
- Arguments : aucun documente

### `GARRISON_BUILDING_LIST_UPDATE`
- Arguments : categoryID: number

### `GARRISON_BUILDING_PLACED`
- Arguments : garrisonPlotInstanceID: number; newPlacement: bool

### `GARRISON_BUILDING_REMOVED`
- Arguments : garrPlotInstanceID: number; garrBuildingID: number

### `GARRISON_BUILDING_UPDATE`
- Arguments : garrisonBuildingID: number; garrPlotInstanceID: number?

### `GARRISON_FOLLOWER_ADDED`
- Arguments : followerDbID: GarrisonFollower; followerName: cstring; followerClassName: cstring; followerLevel: number; followerQuality: number; isUpgraded: bool; textureKit: textureKit; followerTypeID: number

### `GARRISON_FOLLOWER_CATEGORIES_UPDATED`
- Arguments : aucun documente

### `GARRISON_FOLLOWER_DURABILITY_CHANGED`
- Arguments : garrFollowerTypeID: number; followerDbID: GarrisonFollower; followerDurability: number

### `GARRISON_FOLLOWER_HEALED`
- Arguments : followerID: GarrisonFollower

### `GARRISON_FOLLOWER_LIST_UPDATE`
- Arguments : followerTypeID: number

### `GARRISON_FOLLOWER_REMOVED`
- Arguments : followerTypeID: number

### `GARRISON_FOLLOWER_UPGRADED`
- Arguments : followerDbID: GarrisonFollower

### `GARRISON_FOLLOWER_XP_CHANGED`
- Arguments : garrFollowerTypeID: number; followerDbID: GarrisonFollower; xpChange: number; oldFollowerXp: number; oldFollowerLevel: number; oldFollowerQuality: number

### `GARRISON_HIDE_LANDING_PAGE`
- Arguments : aucun documente

### `GARRISON_INVASION_AVAILABLE`
- Arguments : aucun documente

### `GARRISON_INVASION_UNAVAILABLE`
- Arguments : aucun documente

### `GARRISON_LANDINGPAGE_SHIPMENTS`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GARRISON_MISSION_AREA_BONUS_ADDED`
- Arguments : garrisonMissonBonusAbilityID: number

### `GARRISON_MISSION_BONUS_ROLL_COMPLETE`
- Arguments : missionID: number; success: bool

### `GARRISON_MISSION_COMPLETE_RESPONSE`
- Arguments : missionID: number; canComplete: bool; success: bool; bonusRollSuccess: bool; followerDeaths: table<GarrisonFollowerDeathInfo>; autoCombatResult: AutoCombatResult?

### `GARRISON_MISSION_FINISHED`
- Arguments : followerTypeID: number; missionID: number

### `GARRISON_MISSION_LIST_UPDATE`
- Arguments : garrFollowerTypeID: number

### `GARRISON_MISSION_NPC_CLOSED`
- Arguments : aucun documente

### `GARRISON_MISSION_NPC_OPENED`
- Arguments : followerTypeID: number

### `GARRISON_MISSION_REWARD_INFO`
- Arguments : missionID: number; followerDbID: GarrisonFollower

### `GARRISON_MISSION_STARTED`
- Arguments : garrFollowerTypeID: number; missionID: number

### `GARRISON_MONUMENT_CLOSE_UI`
- Arguments : aucun documente

### `GARRISON_MONUMENT_LIST_LOADED`
- Arguments : success: bool

### `GARRISON_MONUMENT_REPLACED`
- Arguments : success: bool

### `GARRISON_MONUMENT_SELECTED_TROPHY_ID_LOADED`
- Arguments : success: bool

### `GARRISON_MONUMENT_SHOW_UI`
- Arguments : aucun documente

### `GARRISON_RANDOM_MISSION_ADDED`
- Arguments : followerTypeID: number; missionID: number

### `GARRISON_RECALL_PORTAL_LAST_USED_TIME`
- Arguments : success: bool; recallPortalLastUsedTime: number

### `GARRISON_RECALL_PORTAL_USED`
- Arguments : success: bool

### `GARRISON_RECRUIT_FOLLOWER_RESULT`
- Arguments : aucun documente

### `GARRISON_RECRUITMENT_FOLLOWERS_GENERATED`
- Arguments : aucun documente

### `GARRISON_RECRUITMENT_NPC_CLOSED`
- Arguments : aucun documente

### `GARRISON_RECRUITMENT_NPC_OPENED`
- Arguments : followerTypeID: number

### `GARRISON_RECRUITMENT_READY`
- Arguments : aucun documente

### `GARRISON_SHIPMENT_RECEIVED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GARRISON_SHIPYARD_NPC_CLOSED`
- Arguments : aucun documente

### `GARRISON_SHIPYARD_NPC_OPENED`
- Arguments : followerTypeID: number

### `GARRISON_SHOW_LANDING_PAGE`
- Arguments : aucun documente

### `GARRISON_SPEC_GROUP_UPDATED`
- Arguments : garrTypeID: number; specID: number

### `GARRISON_SPEC_GROUPS_CLEARED`
- Arguments : garrTypeID: number

### `GARRISON_TALENT_COMPLETE`
- Arguments : garrTypeID: number; doAlert: bool

### `GARRISON_TALENT_EVENT_UPDATE`
- Arguments : eventType: number; eventID: number

### `GARRISON_TALENT_NPC_CLOSED`
- Arguments : aucun documente

### `GARRISON_TALENT_NPC_OPENED`
- Arguments : garrisonTypeID: number; garrisonTalentTreeID: number

### `GARRISON_TALENT_RESEARCH_STARTED`
- Arguments : garrTypeID: number; garrisonTalentTreeID: number; garrTalentID: number

### `GARRISON_TALENT_UNLOCKS_RESULT`
- Arguments : aucun documente

### `GARRISON_TALENT_UPDATE`
- Arguments : garrTypeID: number

### `GARRISON_TRADESKILL_NPC_CLOSED`
- Arguments : aucun documente

### `GARRISON_UPDATE`
- Arguments : aucun documente

### `GARRISON_UPGRADEABLE_RESULT`
- Arguments : garrisonUpgradeable: bool

### `GARRISON_USE_PARTY_GARRISON_CHANGED`
- Arguments : aucun documente

### `SHIPMENT_CRAFTER_CLOSED`
- Arguments : aucun documente

### `SHIPMENT_CRAFTER_INFO`
- Arguments : success: number; shipmentCount: number; maxShipments: number; ownedShipments: number; plotInstanceID: number

### `SHIPMENT_CRAFTER_OPENED`
- Arguments : charShipmentContainerID: number

### `SHIPMENT_CRAFTER_REAGENT_UPDATE`
- Arguments : aucun documente

### `SHIPMENT_UPDATE`
- Arguments : shipmentStarted: bool?; hasAttachedFollower: bool?

## Types

### `AutoCombatDamageClassString` (Structure)
- Champs : damageClassValue: number; locString: cstring

### `AutoCombatResult` (Structure)
- Champs : winner: bool; combatLog: table<AutoMissionRound>

### `AutoCombatSpellInfo` (Structure)
- Champs : autoCombatSpellID: number; name: cstring; description: string; cooldown: number; duration: number; schoolMask: number; previewMask: number; icon: fileID; spellTutorialFlag: number; hasThornsEffect: bool

### `AutoCombatTroopInfo` (Structure)
- Champs : name: cstring; followerID: GarrisonFollower; garrFollowerID: GarrisonFollower; followerTypeID: number; displayIDs: table<FollowerDisplayID>; level: number; quality: number; levelXP: number; maxXP: number; height: number; scale: number; displayScale: number?; displayHeight: number?; classSpec: number?; className: string?; flavorText: string?; classAtlas: textureAtlas; portraitIconID: fileID; textureKit: textureKit; isTroop: bool; raceID: number; health: number; maxHealth: number; role: number; isAutoTroop: bool; isSoulbind: bool; isCollected: bool; autoCombatStats: FollowerAutoCombatStatsInfo

### `AutoMissionCombatEventInfo` (Structure)
- Champs : boardIndex: number; oldHealth: number; newHealth: number; maxHealth: number; points: number?

### `AutoMissionEnvironmentEffect` (Structure)
- Champs : name: string; autoCombatSpellInfo: AutoCombatSpellInfo

### `AutoMissionEvent` (Structure)
- Champs : type: number; spellID: number; schoolMask: number; effectIndex: number; casterBoardIndex: number; auraType: number; targetInfo: table<AutoMissionCombatEventInfo>

### `AutoMissionRound` (Structure)
- Champs : events: table<AutoMissionEvent>

### `AutoMissionTargetingInfo` (Structure)
- Champs : targetIndex: number; previewType: number; spellID: number; effectIndex: number

### `FollowerAutoCombatStatsInfo` (Structure)
- Champs : currentHealth: number; maxHealth: number; attack: number; healingTimestamp: time_t; healCost: number; minutesHealingRemaining: number

### `FollowerDisplayID` (Structure)
- Champs : id: number; followerPageScale: number; showWeapon: bool

### `FollowerMissionCompleteInfo` (Structure)
- Champs : name: cstring; displayIDs: table<FollowerDisplayID>; level: number; quality: number; currentXP: number; maxXP: number; height: number; scale: number; movementType: number?; impactDelay: number?; castID: number?; castSoundID: number?; impactID: number?; impactSoundID: number?; targetImpactID: number?; targetImpactSoundID: number?; className: string?; classAtlas: textureAtlas; portraitIconID: fileID; textureKit: textureKit; isTroop: bool; boardIndex: number; health: number; maxHealth: number; role: number

### `GarrisonAbilityCounterInfo` (Structure)
- Champs : id: number; icon: fileID; name: cstring; factor: number; description: cstring

### `GarrisonAbilityInfo` (Structure)
- Champs : id: number; name: cstring; description: string; icon: fileID; isTrait: bool; isSpecialization: bool; temporary: bool; category: string?; counters: table<GarrisonAbilityCounterInfo>; isEmptySlot: bool

### `GarrisonEnemyEncounterInfo` (Structure)
- Champs : name: cstring; displayID: fileID; portraitFileDataID: fileID; textureKit: textureKit; scale: number; height: number; mechanics: table<GarrisonMechanicInfo>; autoCombatSpells: table<AutoCombatSpellInfo>; autoCombatAutoAttack: AutoCombatSpellInfo?; role: number; health: number; maxHealth: number; attack: number; boardIndex: number; isElite: bool

### `GarrisonFollowerDeathInfo` (Structure)
- Champs : followerID: GarrisonFollower; state: luaIndex

### `GarrisonMechanicInfo` (Structure)
- Champs : mechanicTypeID: number; icon: fileID; name: cstring; factor: number; description: cstring; ability: GarrisonAbilityInfo?

### `GarrisonPlotInstanceMapInfo` (Structure)
- Champs : buildingPlotInstanceID: number; position: vector2; name: cstring; atlasName: textureAtlas

### `MissionDeploymentInfo` (Structure)
- Champs : location: cstring; xp: number; environment: string?; environmentDesc: string?; environmentTexture: fileID; locTextureKit: textureKit; isExhausting: bool; enemies: table<GarrisonEnemyEncounterInfo>

### `MissionEncounterIconInfo` (Structure)
- Champs : portraitFileDataID: fileID; missionScalar: number; isElite: bool; isRare: bool

