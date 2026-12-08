---
title: Ref API - PlayerScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PlayerScript` (fonctions globales) : 190 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AcceptAreaSpiritHeal()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Game)

### `AcceptGuild()`
- Statut : **verifie en jeu : present**

### `AcceptResurrect()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)

### `Ambiguate(fullName, context) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (AutoComplete, ChatFrameBase, ChatFrame)
- Arguments : fullName: cstring; context: cstring
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `AutoEquipCursorItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, UnitFrame)

### `BeginTrade()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `CanDualWield() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `CanInspect(targetGUID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (InspectUI, UnitPopupShared)
- Arguments : targetGUID: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CanLootUnit(targetUnit) -> hasLoot, canLoot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NewPlayerExperience, BoostTutorial)
- Arguments : targetUnit: WOWGUID
- Retours : hasLoot: bool; canLoot: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `CanPortGraveyard() -> canPortGraveyard`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, Game)
- Retours : canPortGraveyard: bool

### `CancelAreaSpiritHeal()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `CancelPendingEquip(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (StaticPopup_Game)
- Arguments : index: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CancelTrade()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `CheckInteractDistance(unitGUID, distIndex) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unitGUID: UnitToken; distIndex: luaIndex
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CheckTalentMasterDist() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : result: bool

### `ClearPendingBindConversionItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)

### `ConfirmTalentWipe()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `ConvertItemToBindToAccount()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `DeclineGuild()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)

### `DeclineResurrect()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)

### `Dismount()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `EquipPendingItem(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : index: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `FollowUnit(name, exactMatch)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, ChatFrameBase)
- Arguments : name: cstring = 0; exactMatch: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAllowLowLevelRaid() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `GetAllowRecentAlliesSeeLocation() -> allowRecentAlliesSeeLocation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : allowRecentAlliesSeeLocation: bool

### `GetAreaSpiritHealerTime() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : result: number

### `GetArmorPenetration() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetAttackPowerForStat(stat, value) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : stat: luaIndex; value: number
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetAutoDeclineGuildInvites() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `GetAutoDeclineNeighborhoodInvites() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `GetAvoidance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetBindLocation() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game, BoostTutorial)
- Retours : result: cstring

### `GetBlockChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetCemeteryPreference() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Retours : result: number

### `GetCollapsingStarCost() -> cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame, PersonalResourceDisplay)
- Retours : cost: number

### `GetCombatRating(ratingIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 21 appels (UIPanels_Game)
- Arguments : ratingIndex: luaIndex
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetCombatRatingBonus(ratingIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 26 appels (UIPanels_Game)
- Arguments : ratingIndex: luaIndex
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetCombatRatingBonusForCombatRatingValue(ratingIndex, value) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : ratingIndex: luaIndex; value: number
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetCorpseRecoveryDelay() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (StaticPopup_Game)
- Retours : result: number

### `GetCorruption() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number

### `GetCorruptionResistance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number

### `GetCritChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetCritChanceFromStat(stat, value) -> critChance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : stat: luaIndex; value: number
- Retours : critChance: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetCritChanceProvidesParryEffect() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: bool

### `GetDodgeChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetDodgeChanceFromAttribute() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetEvictionTimeRemaining() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SocialToast, StaticPopup_Game)
- Retours : result: number

### `GetExpertise() -> mainhandExpertise, offhandExpertise, rangedExpertise`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game)
- Retours : mainhandExpertise: number; offhandExpertise: number; rangedExpertise: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetExpertisePercent() -> mainhandExpertisePercent, offhandExpertisePercent, rangedExpertisePercent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : mainhandExpertisePercent: number; offhandExpertisePercent: number; rangedExpertisePercent: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetGlancingBlowChance(playerWeaponSkill, targetDefenseSkill) -> result`
- Statut : **verifie en jeu : present**
- Role : If no playerWeaponSkill value is provided, uses the skill value for the player's main hand weapon/shapeshift form.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : playerWeaponSkill: number?; targetDefenseSkill: number
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetGlancingBlowPenalty(playerWeaponSkill, targetDefenseSkill) -> result`
- Statut : **verifie en jeu : present**
- Role : If no playerWeaponSkill value is provided, uses the skill value for the player's main hand weapon/shapeshift form.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : playerWeaponSkill: number?; targetDefenseSkill: number
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetHaste() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetHealthRegen() -> healthRegen, combatHealthRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : healthRegen: number; combatHealthRegen: number

### `GetHealthRegenFromSpirit() -> healthRegen, combatHealthRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : healthRegen: number; combatHealthRegen: number

### `GetHitModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetJailersTowerLevel() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number

### `GetLifesteal() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetLootSpecialization() -> specializationID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, UnitPopupShared, SharedXMLGame)
- Retours : specializationID: number

### `GetManaRegen() -> baseManaRegen, castingManaRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : baseManaRegen: number; castingManaRegen: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetManaRegenFromSpirit() -> powerRegen, combatPowerRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : powerRegen: number; combatPowerRegen: number

### `GetMastery() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetMasteryEffect() -> masteryEffect, bonusCoefficient`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : masteryEffect: number; bonusCoefficient: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetMaxPlayerLevel() -> maxPlayerLevel`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 7 appels (Collections, FriendsFrame, SharedXML)
- Retours : maxPlayerLevel: number

### `GetMeleeHaste() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetModResilienceDamageReduction() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetMoney() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 52 appels (UIPanels_Game, AuctionHouseUI, MailFrame)
- Retours : result: number

### `GetNormalizedRealmName() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Retours : result: cstring

### `GetOffhandHitModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetOverrideAPBySpellPower() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetOverrideSpellPowerByAP() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPVPDesired() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Retours : result: bool

### `GetPVPGearStatRules() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game)
- Retours : result: bool

### `GetPVPLifetimeStats() -> lifetimeHonorableKills, lifetimeMaxPVPRank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : lifetimeHonorableKills: number; lifetimeMaxPVPRank: PvPRanks

### `GetPVPSessionStats() -> honorableKills, dishonorableKills`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : honorableKills: number; dishonorableKills: number

### `GetPVPTimer() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Retours : result: number

### `GetPVPYesterdayStats() -> honorableKills, dishonorableKills`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : honorableKills: number; dishonorableKills: number

### `GetParryChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetParryChanceFromAttribute() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetCritChance() -> meleeCrit, spellCrit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : meleeCrit: number; spellCrit: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetDodgeChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetHitChanceModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetMeleeHaste() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetSpellBonusDamage() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPetSpellHitChanceModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPlayerFacing() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Retours : result: number?

### `GetPlayerInfoByGUID(guid) -> localizedClass, englishClass, localizedRace, englishRace, sex, name, realmName, level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (StaticPopup_Game, ChatFrameBase, SharedXML)
- Arguments : guid: WOWGUID
- Retours : localizedClass: cstring; englishClass: cstring; localizedRace: cstring; englishRace: cstring; sex: number; name: string; realmName: cstring; level: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `GetPowerRegen() -> basePowerRegen, castingPowerRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : basePowerRegen: number; castingPowerRegen: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPowerRegenForPowerType(powerType) -> basePowerRegen, castingPowerRegen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : powerType: number
- Retours : basePowerRegen: number; castingPowerRegen: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetPvpPowerDamage() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetPvpPowerHealing() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetRangedAttackPowerForStat(stat, value) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : stat: luaIndex; value: number
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetRangedCritChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetRangedHaste() -> result, quiverHaste`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number; quiverHaste: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetRangedHitModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetReleaseTimeRemaining() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 21 appels (Game, StaticPopup_Game)
- Retours : result: number

### `GetResSicknessDuration() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Game)
- Retours : result: string?

### `GetRestState() -> exhaustionID, name, factor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StatusTrackingBar)
- Retours : exhaustionID: number; name: cstring; factor: number
- Restrictions : MayReturnNothing

### `GetRestrictedAccountData() -> maxLevel, maxMoney, professionCap`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (StatusTrackingBar, UIPanels_Game, SharedXML)
- Retours : maxLevel: number; maxMoney: WOWMONEY; professionCap: number

### `GetRuneCooldown(runeIndex) -> startTime, duration, isRuneReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, UnitFrame)
- Arguments : runeIndex: luaIndex
- Retours : startTime: number; duration: number; isRuneReady: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetRuneCount(runeIndex) -> result`
- Statut : **verifie en jeu : present**
- Arguments : runeIndex: luaIndex
- Retours : result: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetSheathState() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Retours : result: number?

### `GetShieldBlock() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSpeed() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSpellBonusDamage(school) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UIPanels_Game)
- Arguments : school: luaIndex
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetSpellBonusHealing() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSpellCritChance() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSpellCritChanceFromStat(stat, value) -> spellCritChance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : stat: luaIndex; value: number
- Retours : spellCritChance: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetSpellHitModifier() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSpellPenetration() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetSturdiness() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number
- Restrictions : SecretWhenUnitStatsRestricted

### `GetTaxiBenchmarkMode() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `GetVersatilityBonus(combatRating) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : combatRating: luaIndex
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetXPExhaustion() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (StatusTrackingBar)
- Retours : result: number?

### `HasAPEffectsSpellPower() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: bool

### `HasDualWieldPenalty() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `HasFullControl() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, UnitPopup)
- Retours : result: bool

### `HasIgnoreDualWieldWeapon() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `HasKey() -> hasKey`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MainMenuBarBagButtons)
- Retours : hasKey: bool

### `HasNoReleaseAura() -> hasCannotReleaseEffect, longestDuration, hasUntilCancelledDuration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : hasCannotReleaseEffect: bool; longestDuration: number; hasUntilCancelledDuration: bool

### `HasSPEffectsAttackPower() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: bool

### `InitiateTrade(guid)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, ChatFrameBase)
- Arguments : guid: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsAccountSecured() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Retours : result: bool

### `IsAdvancedFlyableArea() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsCemeterySelectionAvailable() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Retours : result: bool

### `IsCharacterNewlyBoosted() -> newlyBoosted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (PlayerSpells, UIPanels_Game, SharedXML)
- Retours : newlyBoosted: bool

### `IsDrivableArea() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsDualWielding() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UIPanels_Game)
- Retours : result: bool

### `IsFlyableArea() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsGuildLeader() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 31 appels (Communities, UnitPopup, GuildBankUI)
- Retours : result: bool

### `IsInGuild() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 24 appels (Communities, MicroMenu, Professions)
- Retours : result: bool

### `IsInJailersTower() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, MawBuffs)
- Retours : result: bool

### `IsIndoors() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsInsane() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Retours : result: bool

### `IsItemPreferredArmorType(itemLocation) -> isItemPreferredArmorType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : itemLocation: ItemLocation
- Retours : isItemPreferredArmorType: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsJailersTowerLayerTimeLocked(layerLevel) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TorghastLevelPicker)
- Arguments : layerLevel: number
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsLoggedIn() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, AuraContainer)
- Retours : result: bool

### `IsMounted() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (NewPlayerExperience)
- Retours : result: bool

### `IsOnGroundFloorInJailersTower() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : result: bool

### `IsOutOfBounds() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Retours : result: bool

### `IsOutdoors() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsPVPTimerRunning() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Retours : result: bool

### `IsPlayerInWorld() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (MicroMenu, PlayerSpells)
- Retours : result: bool

### `IsPlayerMoving() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLBase, BoostTutorial)
- Retours : result: bool

### `IsRangedWeapon() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game)
- Retours : result: bool

### `IsResting() -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells, StatusTrackingBar, UnitFrame)
- Retours : result: bool

### `IsRestrictedAccount() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GroupFinder, MicroMenu, StatusTrackingBar)
- Retours : result: bool

### `IsStealthed() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `IsXPUserDisabled() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXML, OverrideActionBar, StatusTrackingBar)
- Retours : result: bool

### `NoPlayTime() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions, UnitFrame)
- Retours : result: bool?

### `NotifyInspect(targetGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (InspectUI, UnitPopupShared)
- Arguments : targetGUID: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `PartialPlayTime() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions, UnitFrame)
- Retours : result: bool?

### `PlayerCanTeleport() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Retours : result: bool

### `PlayerEffectiveAttackPower() -> mainHandAttackPower, offHandAttackPower, rangedAttackPower, baseAttackPower, baseRangedAttackPower`
- Statut : **verifie en jeu : present**
- Retours : mainHandAttackPower: number; offHandAttackPower: number; rangedAttackPower: number; baseAttackPower: number; baseRangedAttackPower: number
- Restrictions : MayReturnNothing, SecretWhenUnitStatsRestricted

### `PlayerGetTimerunningSeasonID() -> timerunningSeasonID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ScrappingMachineUI, SharedXML)
- Retours : timerunningSeasonID: number?

### `PlayerIsInCombat() -> playerIsInCombat`
- Statut : **verifie en jeu : present**
- Retours : playerIsInCombat: bool

### `PlayerIsTimerunning() -> playerIsTimerunning`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 26 appels (SharedXML, GroupFinder, UIPanels_Game)
- Retours : playerIsTimerunning: bool

### `PortGraveyard()`
- Statut : **verifie en jeu : present**

### `RandomRoll(min, max)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase)
- Arguments : min: number; max: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ReagentsFromBankAllowed() -> allowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : allowed: bool

### `RepopMe()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (StaticPopup_Game)

### `RequestTimePlayed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `RespondInstanceLock(acceptLock)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Arguments : acceptLock: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ResurrectGetOfferer() -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Game)
- Retours : name: cstring

### `ResurrectHasSickness() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Game)
- Retours : result: bool

### `ResurrectHasTimer() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Game)
- Retours : result: bool

### `RetrieveCorpse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `SetAllowLowLevelRaid(allow)`
- Statut : **verifie en jeu : present**
- Arguments : allow: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAllowRecentAlliesSeeLocation(allowRecentAlliesSeeLocation)`
- Statut : **verifie en jeu : present**
- Arguments : allowRecentAlliesSeeLocation: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAutoDeclineGuildInvites(allow)`
- Statut : **verifie en jeu : present**
- Arguments : allow: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAutoDeclineNeighborhoodInvites(allow)`
- Statut : **verifie en jeu : present**
- Arguments : allow: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCemeteryPreference(cemetaryID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : cemetaryID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetLootSpecialization(specializationID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Arguments : specializationID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTaxiBenchmarkMode(enable)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : enable: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ShouldDisplayRaidRolesInSocialFrame() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RaidFrame)
- Retours : result: bool

### `ShouldDisplayStoryModeTooltipInSocialFrame() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FriendsFrame)
- Retours : result: bool

### `ShouldShowIslandsWeeklyPOI() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : result: bool

### `ShouldShowSpecialSplashScreen() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `ShowCloak(show)`
- Statut : **verifie en jeu : present**
- Arguments : show: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ShowHelm(show)`
- Statut : **verifie en jeu : present**
- Arguments : show: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ShowingCloak() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `ShowingHelm() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `SitStandOrDescendStart()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Restrictions : HasRestrictions

### `SplashFrameCanBeShown() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `StartAttack(name, exactMatch)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : name: cstring = 0; exactMatch: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StopAttack()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `Stuck()`
- Statut : **verifie en jeu : present**

### `TimeoutResurrect()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)

### `ToggleSelfHighlight() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `ToggleSheath()`
- Statut : **verifie en jeu : present**

### `ToggleSit()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

## Evenements

### `PLAYER_IN_COMBAT_CHANGED`
- Arguments : inCombat: bool

### `PLAYER_TARGET_DIED`
- Arguments : aucun documente

## Types

### `PlayerAttackPowerInfo` (Structure)
- Champs : mainHandAttackPower: number; offHandAttackPower: number; rangedAttackPower: number; baseAttackPower: number; baseRangedAttackPower: number

