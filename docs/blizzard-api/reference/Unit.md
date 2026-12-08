---
title: Ref API - Unit
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Unit` (fonctions globales) : 218 fonctions, 142 evenements, 8 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanEjectPassengerFromSeat(virtualSeatIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : virtualSeatIndex: luaIndex
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CanSwitchVehicleSeat() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : result: bool

### `ClosestGameObjectPosition(gameObjectID) -> xPos, yPos, distance`
- Statut : **verifie en jeu : present**
- Arguments : gameObjectID: number
- Retours : xPos: number; yPos: number; distance: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `ClosestUnitPosition(creatureID) -> xPos, yPos, distance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DelvesCompanionConfiguration)
- Arguments : creatureID: number
- Retours : xPos: number; yPos: number; distance: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `CreateUnitHealPredictionCalculator() -> healPredictionCalculator`
- Statut : **verifie en jeu : present**
- Retours : healPredictionCalculator: UnitHealPredictionCalculator

### `EjectPassengerFromSeat(virtualSeatIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : virtualSeatIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetComboPoints(unit, target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, CombatText)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; target: UnitTokenPvPRestrictedForAddOns
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerRestricted

### `GetNegativeCorruptionEffectInfo() -> corruptionEffects`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : corruptionEffects: table<CorruptionEffectInfo>

### `GetUnitChargedPowerPoints(unit) -> pointIndices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : pointIndices: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerRestricted

### `GetUnitEmpowerHoldAtMaxTime(unit) -> holdAtMaxTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : holdAtMaxTime: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitSpellCastRestricted

### `GetUnitEmpowerMinHoldTime(unit) -> minHoldTime`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : minHoldTime: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitSpellCastRestricted

### `GetUnitEmpowerStageDuration(unit, index) -> duration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken; index: number
- Retours : duration: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitSpellCastRestricted

### `GetUnitHealthModifier(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitMaxHealthModifier(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarInfo(unitToken) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UnitFrame)
- Arguments : unitToken: UnitToken
- Retours : info: UnitPowerBarInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarInfoByID(barID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : barID: number
- Retours : info: UnitPowerBarInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarStrings(unitToken) -> name, tooltip, cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unitToken: UnitToken
- Retours : name: cstring?; tooltip: cstring?; cost: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarStringsByID(barID) -> name, tooltip, cost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatLogBase)
- Arguments : barID: number
- Retours : name: cstring?; tooltip: cstring?; cost: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarTextureInfo(unitToken, textureIndex, timerIndex) -> texture, colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame)
- Arguments : unitToken: UnitToken; textureIndex: luaIndex; timerIndex: luaIndex?
- Retours : texture: fileID; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitPowerBarTextureInfoByID(barID, textureIndex) -> texture, colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Arguments : barID: number; textureIndex: luaIndex
- Retours : texture: fileID; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitPowerModifier(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetUnitSpeed(unit) -> currentSpeed, runSpeed, flightSpeed, swimSpeed`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : currentSpeed: number; runSpeed: number; flightSpeed: number; swimSpeed: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `GetUnitTotalModifiedMaxHealthPercent(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetVehicleUIIndicator(vehicleIndicatorID) -> backgroundTextureID, numSeatIndicators`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : vehicleIndicatorID: number
- Retours : backgroundTextureID: fileID; numSeatIndicators: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetVehicleUIIndicatorSeat(vehicleIndicatorID, indicatorSeatIndex) -> virtualSeatIndex, xPos, yPos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : vehicleIndicatorID: number; indicatorSeatIndex: luaIndex
- Retours : virtualSeatIndex: number; xPos: number; yPos: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `IsFalling(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (StaticPopup_Game, UIPanels_Game, QueueStatusFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsFlying(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsPlayerInGuildFromGUID(playerGUID) -> IsInGuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrame)
- Arguments : playerGUID: WOWGUID
- Retours : IsInGuild: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsSubmerged(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsSwimming(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsUnitModelReadyForUI(unitToken) -> isReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (Collections, Transmog, TransmogShared)
- Arguments : unitToken: UnitToken
- Retours : isReady: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `PlayerIsPVPInactive(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `PlayerIsSpellTarget(unit) -> result`
- Statut : **verifie en jeu : present**
- Role : If the unit is currently casting a spell, returns whether spell's target unit is the player. Returns false if the unit is not casting a spell or the spell has no target.
- Usage dans l'UI Blizzard : 2 appels (Deprecated, UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `PlayerVehicleHasComboPoints() -> vehicleHasComboPoints`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Retours : vehicleHasComboPoints: bool

### `RegionalUniqueNamesEnabled() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (UnitPopupShared, FrameXMLUtil, ChatFrameBase)
- Retours : result: bool

### `ReportPlayerIsPVPAFK(unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders, ReportFrameShared)
- Arguments : unit: UnitToken
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `ResistancePercent(resistance, casterLevel) -> result`
- Statut : **verifie en jeu : present**
- Arguments : resistance: number; casterLevel: number
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPortraitTexture(textureObject, unitToken, disableMasking)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 42 appels (UIPanels_Game, GamepadActionBars, InspectUI)
- Arguments : textureObject: SimpleTexture; unitToken: UnitToken; disableMasking: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPortraitTextureFromCreatureDisplayID(textureObject, creatureDisplayID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (EncounterJournal, DelvesCompanionConfiguration, SharedMapDataProviders)
- Arguments : textureObject: SimpleTexture; creatureDisplayID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUnitCursorTexture(textureObject, unit, style, includeLowPriority, preferGamepadIcon) -> hasCursor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NamePlates, GamepadActionBars)
- Arguments : textureObject: SimpleTexture; unit: UnitToken; style: CursorStyle?; includeLowPriority: bool?; preferGamepadIcon: bool?
- Retours : hasCursor: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitAffectingCombat(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 45 appels (StaticPopup_Game, UIPanels_Game, FrameXML)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitAlliedRaceInfo(unit) -> isAlliedRace, hasHeritageArmorUnlocked`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : isAlliedRace: bool; hasHeritageArmorUnlocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitArmor(unit) -> base, effective, real, bonus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : base: number; effective: number; real: number; bonus: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitAttackPower(unit) -> attackPower, posBuff, negBuff`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : attackPower: number; posBuff: number; negBuff: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitAttackSpeed(unit) -> attackSpeed, offhandAttackSpeed, rangedAttackSpeed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game, SwingTimer, Gamepad)
- Arguments : unit: UnitToken
- Retours : attackSpeed: number; offhandAttackSpeed: number?; rangedAttackSpeed: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitBattlePetLevel(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitBattlePetSpeciesID(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unit: UnitToken
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitBattlePetType(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCanAssist(unit, target, canAssistImmunePC, canAssistUninteractable) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (RestrictedAddOnEnvironment, FrameXMLUtil, AuraContainer)
- Arguments : unit: UnitToken; target: UnitToken; canAssistImmunePC: bool = False; canAssistUninteractable: bool = False
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCanAttack(unit, target) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 27 appels (UnitFrame, UnitPopup, UnitPopupShared)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCanCooperate(unit, target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UnitPopupShared, FriendsFrame, AddFriend)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCanPetBattle(unit, target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCastingDuration(unit) -> duration`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitCastingInfo(unit) -> name, displayName, textureID, startTimeMs, endTimeMs, isTradeskill, castID, notInterruptible, castingSpellID, castBarID, delayTimeMs`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 15 appels (UIPanels_Game, UnitFrame, ActionBar)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : name: cstring; displayName: string; textureID: fileID; startTimeMs: number; endTimeMs: number; isTradeskill: bool; castID: WOWGUID; notInterruptible: bool?; castingSpellID: number; castBarID: UnitCastBarID?; delayTimeMs: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitSpellCastRestricted

### `UnitChannelDuration(unit) -> duration`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitChannelInfo(unit) -> name, displayName, textureID, startTimeMs, endTimeMs, isTradeskill, notInterruptible, spellID, isEmpowered, numEmpowerStages, castBarID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game, ActionBar, RestrictedAddOnEnvironment)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : name: cstring; displayName: cstring; textureID: fileID; startTimeMs: number; endTimeMs: number; isTradeskill: bool; notInterruptible: bool?; spellID: number; isEmpowered: bool; numEmpowerStages: number; castBarID: UnitCastBarID?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitSpellCastRestricted

### `UnitChromieTimeID(unit) -> ID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : unit: UnitToken
- Retours : ID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitClass(unit) -> className, classFilename, classID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 123 appels (UIPanels_Game, UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitToken
- Retours : className: cstring; classFilename: cstring; classID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitClassBase(unit) -> classFilename, classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GamepadActionBars, RaidUI, UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : classFilename: cstring; classID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitClassFromGUID(unitGUID) -> className, classFilename, classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuraContainer, UIPanels_Game)
- Arguments : unitGUID: WOWGUID
- Retours : className: cstring; classFilename: cstring; classID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `UnitClassification(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (NamePlates, UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitControllingVehicle(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitCreatureFamily(unit) -> name, id`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, RestrictedAddOnEnvironment)
- Arguments : unit: UnitToken
- Retours : name: cstring; id: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitCreatureID(unit) -> creatureID`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : creatureID: number?
- Restrictions : RequiresUnitIdentityAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitCreatureType(unit) -> name, id`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : name: cstring; id: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitDamage(unit) -> minDamage, maxDamage, offhandMinDamage, offhandMaxDamage, posBuff, negBuff, percent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : minDamage: number; maxDamage: number; offhandMinDamage: number; offhandMaxDamage: number; posBuff: number; negBuff: number; percent: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitDefenseSkill(unit) -> base, modifier`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : base: number; modifier: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitDetailedThreatSituation(unit, mobGUID) -> isTanking, status, scaledPercentage, rawPercentage, rawThreat`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UnitFrame)
- Arguments : unit: UnitToken; mobGUID: UnitToken
- Retours : isTanking: bool; status: number; scaledPercentage: number; rawPercentage: number; rawThreat: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitThreatValuesRestricted

### `UnitDistanceSquared(unit) -> distance, checkedDistance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : distance: number; checkedDistance: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitEffectiveLevel(name) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (UIPanels_Game, UnitFrame, FrameXMLUtil)
- Arguments : name: cstring
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitEmpoweredChannelDuration(unit, includeHoldAtMaxTime) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object that includes the duration of an empowered cast channel.
- Arguments : unit: UnitToken; includeHoldAtMaxTime: bool = True
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitEmpoweredStageDurations(unit) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a vector of duration objects that measure the time spans for each individual stage in an empowered channel, with hold-at-max time included as the last element.
- Arguments : unit: UnitToken
- Retours : duration: table<LuaDurationObject>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitEmpoweredStagePercentages(unit, includeHoldAtMaxTime) -> percentages`
- Statut : **verifie en jeu : present**
- Role : Returns a vector of percentages that describe how much of the total duration of an empowered channel is occupied by a stage.
- Arguments : unit: UnitToken; includeHoldAtMaxTime: bool = True
- Retours : percentages: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitExists(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 87 appels (GamepadActionBars, UnitFrame, UIPanels_Game)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitFactionGroup(unitName, checkDisplayRace) -> factionGroupTag, localized`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 104 appels (GarrisonUI, FriendsFrame, UIPanels_Game)
- Arguments : unitName: cstring; checkDisplayRace: bool = False
- Retours : factionGroupTag: cstring; localized: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitFullName(unit) -> unitName, unitServer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unit: UnitToken
- Retours : unitName: cstring; unitServer: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitGUID(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 68 appels (NewPlayerExperience, UnitFrame, InspectUI)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : result: WOWGUID?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitGetDetailedHealPrediction(unit, healerUnit, healPredictionCalculator)`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; healerUnit: UnitTokenPvPRestrictedForAddOns?; healPredictionCalculator: UnitHealPredictionCalculator
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitGetIncomingHeals(unit, healerGUID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; healerGUID: UnitTokenPvPRestrictedForAddOns?
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitGetTotalAbsorbs(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitGetTotalHealAbsorbs(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitGroupRolesAssigned(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 17 appels (CompactRaidFrames, UnitFrame, GroupFinder_VanillaStyle)
- Arguments : unit: UnitToken?
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitGroupRolesAssignedEnum(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ChallengesUI, UnitFrame, UnitPopupShared)
- Arguments : unit: UnitToken?
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitHPPerStamina(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasEffectivelyTankAura(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitHasLootInteraction(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadActionBars)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasMouseoverHighlight(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasPowerType(unitToken, powerType) -> hasPower`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType
- Retours : hasPower: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasRelicSlot(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (UIPanels_Game, FrameXML, InspectUI)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasVehiclePlayerFrameUI(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHasVehicleUI(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (UnitFrame, RaidUI, RestrictedAddOnEnvironment)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHealthMax(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 17 appels (UnitFrame, PersonalResourceDisplay, NewPlayerExperience)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitHealthMaxRestricted

### `UnitHealthMissing(unit, usePredicted) -> result`
- Statut : **verifie en jeu : present**
- Role : Result of UnitHealthMax() - UnitHealth()
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; usePredicted: bool = True
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitHealthPercent(unit, usePredicted, curve) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns percent of health remaining - can be scaled via a curve for display purposes
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; usePredicted: bool = True; curve: LuaCurveObjectBase?
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns, SecretWhenCurveSecret

### `UnitHealth(unit, usePredicted) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 16 appels (UnitFrame, NewPlayerExperience, Tutorials)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; usePredicted: bool = True
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitHonor(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FrameXML, PVPUI, StatusTrackingBar)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitHonorLevel(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (FrameXML, QuickJoin, UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitHonorMax(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FrameXML, PVPUI, StatusTrackingBar)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInAnyGroup(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UnitPopup, GamepadTargeting)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInBattleground(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 16 appels (UnitPopup, UnitPopupShared, CompactRaidFrames)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInOtherParty(unit) -> inOtherParty`
- Statut : **verifie en jeu : present**
- Role : Checks whether this unit cannot see your party chat because it is in an instance group
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : inOtherParty: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInParty(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 28 appels (DelvesDifficultyPicker, UnitFrame, TorghastLevelPicker)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInPartyIsAI(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, UnitPopupShared)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInPartyShard(unit) -> inPartyShard`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Arguments : unit: UnitToken
- Retours : inPartyShard: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInRaid(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 21 appels (CompactRaidFrames, UnitFrame, Calendar)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitInRange(unit) -> inRange, checkedRange`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (RaidUI, UnitFrame)
- Arguments : unit: UnitToken
- Retours : inRange: bool; checkedRange: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitInSubgroup(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInVehicle(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInVehicleControlSeat(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitInVehicleHidesPetFrame(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsAFK(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `UnitIsBattlePet(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsBattlePetCompanion(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsBossMob(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsCharmed(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (GamepadActionBars, Game)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPossessionRestricted

### `UnitIsConnected(unit) -> isConnected`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 22 appels (UnitFrame, UnitPopupShared, CooldownBroadcaster)
- Arguments : unit: UnitToken
- Retours : isConnected: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsControlling(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StaticPopup_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsCorpse(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsDND(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `UnitIsDead(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 29 appels (UnitFrame, Game, StaticPopup_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsDeadOrGhost(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 20 appels (UnitPopupShared, CompactRaidFrames, SpectateFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsEnemy(unit, target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsFeignDeath(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsFriend(unit, target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (UnitFrame, NamePlates, FrameXML)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsGameObject(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (UnitFrame, NamePlates, GamepadActionBars)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsGhost(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 23 appels (Game, UnitFrame, NewPlayerExperience)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsGroupAssistant(unit) -> isAssistant`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 28 appels (UnitPopupShared, CompactRaidFrames, GroupFinder_VanillaStyle)
- Arguments : unit: UnitToken
- Retours : isAssistant: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitIsGroupLeader(unit, partyCategory) -> isLeader`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 99 appels (UnitPopupShared, GroupFinder, CompactRaidFrames)
- Arguments : unit: UnitToken; partyCategory: luaIndex?
- Retours : isLeader: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitIsHumanPlayer(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 21 appels (ChatFrameBase, UnitFrame, UnitPopupShared)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsInInteractRange(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GamepadActionBars, UnitPopupShared)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsInMyGuild(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: cstring
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsInteractable(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsLieutenant(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsMercenary(name) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : name: cstring
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsMinion(unit) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns whether the unit is considered a minion of a player, such as a pet, totem, or guardian.
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsNPCAsPlayer(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsOtherPlayersBattlePet(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsOtherPlayersPet(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, FrameXML)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsOwnerOrControllerOfUnit(controllingUnit, controlledUnit) -> unitIsOwnerOrControllerOfUnit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : controllingUnit: UnitToken; controlledUnit: UnitToken
- Retours : unitIsOwnerOrControllerOfUnit: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitIsPVP(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, GameTooltip)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitIsPVPFreeForAll(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsPVPSanctuary(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsPlayer(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 16 appels (UnitFrame, NamePlates, UIPanels_Game)
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsPlayerControlledOrGroupMember(unit) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns true for 'player', 'pet', 'vehicle', or any of 'partyn', 'partypetn', 'raidn', 'raidpetn'
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsPossessed(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPossessionRestricted

### `UnitIsQuestBoss(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsRaidOfficer(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitIsSameServer(unitName) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : unitName: cstring
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsTapDenied(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsTrivial(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsUnconscious(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsUnit(unit1, unit2) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 72 appels (UnitFrame, NamePlates, UnitPopup)
- Arguments : unit1: UnitToken; unit2: UnitToken
- Retours : result: bool
- Restrictions : RequiresComparableUnitTokens, SecretArguments=AllowedWhenUntainted, SecretWhenUnitComparisonRestricted

### `UnitIsVisible(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (UnitFrame, RestrictedAddOnEnvironment, DeprecatedUnitScript)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitIsWildBattlePet(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitLeadsAnyGroup(unit) -> isLeader`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game, UnitFrame)
- Arguments : unit: UnitToken
- Retours : isLeader: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitLevel(name) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 123 appels (UIPanels_Game, NewPlayerExperience, MicroMenu)
- Arguments : name: cstring
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitName(unit) -> unitName, unitServer`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 89 appels (UIPanels_Game, TokenUI, Gamepad)
- Arguments : unit: UnitToken
- Retours : unitName: cstring; unitServer: cstring
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenUnitNameIdentityRestricted

### `UnitNameFromGUID(unitGUID) -> unitName, unitServer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuraContainer, UIPanels_Game)
- Arguments : unitGUID: WOWGUID
- Retours : unitName: cstring; unitServer: cstring
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenUnitIdentityRestricted

### `UnitNameUnmodified(unit) -> unitName, unitServer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 19 appels (UnitPopupShared, FrameXMLUtil, UnitPopup)
- Arguments : unit: UnitToken
- Retours : unitName: cstring; unitServer: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitNameplateShowsWidgetsOnly(unit) -> nameplateShowsWidgetsOnly`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : unit: UnitToken
- Retours : nameplateShowsWidgetsOnly: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitNumPowerBarTimers(unit) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitOnTaxi(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 9 appels (GamepadActionBars, ActionBar, SharedXMLBase)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitOwnerGUID(unit) -> ownerGUID`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : ownerGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitPVPName(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitPartialPower(unitToken, powerType, unmodified) -> partialPower`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType?; unmodified: bool = False
- Retours : partialPower: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerRestricted

### `UnitPercentHealthFromGUID(unitGUID) -> percentHealth`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Arguments : unitGUID: WOWGUID
- Retours : percentHealth: number?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretReturns

### `UnitPhaseReason(unit) -> reason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : reason: PhaseReason?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitPlayerControlled(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (UnitFrame, PTRFeedback, GameTooltip)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPlayerOrPetInParty(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPlayerOrPetInRaid(unit, partyIndex) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken?; partyIndex: luaIndex?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPosition(unit) -> positionX, positionY, positionZ, mapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (NewPlayerExperience, BoostTutorial, PTRFeedback)
- Arguments : unit: UnitToken
- Retours : positionX: number; positionY: number; positionZ: number; mapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPower(unitToken, powerType, unmodified) -> power`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 34 appels (UnitFrame, PersonalResourceDisplay, NewPlayerExperience)
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType?; unmodified: bool = False
- Retours : power: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerRestricted

### `UnitPowerBarID(unitToken) -> barID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unitToken: UnitToken
- Retours : barID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPowerBarTimerInfo(unit, index) -> duration, expiration, barID, auraID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken; index: luaIndex = 0
- Retours : duration: number; expiration: number; barID: number; auraID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitPowerDisplayMod(powerType) -> displayMod`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : powerType: PowerType
- Retours : displayMod: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitPowerMax(unitToken, powerType, unmodified) -> maxPower`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 28 appels (UnitFrame, UIPanels_Game, PersonalResourceDisplay)
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType?; unmodified: bool = False
- Retours : maxPower: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerMaxRestricted

### `UnitPowerMissing(unitToken, powerType, unmodified) -> result`
- Statut : **verifie en jeu : present**
- Role : Result of UnitPowerMax() - UnitPower()
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType?; unmodified: bool = False
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitPowerRestricted

### `UnitPowerPercent(unitToken, powerType, unmodified, curve) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Queries the percent of power remaining, optionally evaluating it against a supplied curve.
- Arguments : unitToken: UnitTokenPvPRestrictedForAddOns; powerType: PowerType?; unmodified: bool = False; curve: LuaCurveObjectBase?
- Retours : result: LuaCurveEvaluatedResult
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret, SecretWhenUnitPowerRestricted

### `UnitPowerType(unit, index) -> powerType, powerTypeToken, rgbX, rgbY, rgbZ`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 23 appels (UIPanels_Game, UnitFrame, PersonalResourceDisplay)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns; index: number = 0
- Retours : powerType: PowerType; powerTypeToken: string; rgbX: number; rgbY: number; rgbZ: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitPvpClassification(unit) -> classification`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : classification: PvPUnitClassification?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitQuestTrivialLevelRange(unit) -> levelRange`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : unit: UnitToken
- Retours : levelRange: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitQuestTrivialLevelRangeScaling(unit) -> levelRange`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : unit: UnitToken
- Retours : levelRange: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitRace(unit) -> localizedRaceName, englishRaceName, raceID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 31 appels (UIPanels_Game, SharedXML, PTRFeedback)
- Arguments : unit: UnitToken
- Retours : localizedRaceName: cstring; englishRaceName: cstring; raceID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitRangedAttackPower(unit) -> attackPower, posBuff, negBuff`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : attackPower: number; posBuff: number; negBuff: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitRangedDamage(unit) -> speed, minDamage, maxDamage, posBuff, negBuff, percent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : speed: number; minDamage: number; maxDamage: number; posBuff: number; negBuff: number; percent: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitReaction(unit, target) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Arguments : unit: UnitToken; target: UnitToken
- Retours : result: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitRealmRelationship(unit) -> realmRelationship`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FrameXMLUtil, FriendsFrame, UnitPopup)
- Arguments : unit: UnitToken
- Retours : realmRelationship: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitResistance(unit, damageClass) -> baseResistance, realResistance, effectiveResistance, bonusResistance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : unit: UnitToken; damageClass: Damageclass
- Retours : baseResistance: number; realResistance: number; effectiveResistance: number; bonusResistance: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitSelectionColor(unit, useExtendedColors) -> resultR, resultG, resultB, resultA`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (UnitFrame, RaidUI)
- Arguments : unit: UnitToken; useExtendedColors: bool = False
- Retours : resultR: number; resultG: number; resultB: number; resultA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitSelectionType(unit, useExtendedColors) -> result`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken; useExtendedColors: bool = False
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitSex(unit) -> sex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 61 appels (UIPanels_Game, Communities, SharedXML)
- Arguments : unit: UnitToken
- Retours : sex: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitSexBase(unit) -> sex`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : sex: UnitSex?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `UnitShouldDisplayName(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitShouldDisplaySpellTargetName(unit) -> result`
- Statut : **verifie en jeu : present**
- Role : If the unit is currently casting a spell, returns whether the target's name should be displayed. Returns false if the unit is not casting a spell or the spell has no target.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitSpellHaste(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitSpellTargetClass(unit) -> classFilename`
- Statut : **verifie en jeu : present**
- Role : If the unit is currently casting a spell, returns the class of the spell's target unit. Returns nil if the unit is not casting a spell or the spell has no target.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : classFilename: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitSpellTargetName(unit) -> targetName`
- Statut : **verifie en jeu : present**
- Role : If the unit is currently casting a spell, returns the name of the spell's target unit. Returns nil if the unit is not casting a spell or the spell has no target.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : targetName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretReturns

### `UnitStagger(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PersonalResourceDisplay, UnitFrame)
- Arguments : unit: UnitTokenPvPRestrictedForAddOns
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitStat(unit, index) -> currentStat, effectiveStat, statPositiveBuff, statNegativeBuff`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : unit: UnitToken; index: luaIndex
- Retours : currentStat: number; effectiveStat: number; statPositiveBuff: number; statNegativeBuff: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitSwitchToVehicleSeat(unit, virtualSeatIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken; virtualSeatIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitTargetsVehicleInRaidUI(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RaidUI, UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitThreatLeadSituation(unit, mobGUID) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns a threat state (0-3; representing none, yellow, orange, red) that indicates how far the provided unit is above the secondmost threat on the provided mob. If the unit is not first on threat, will always return red. Can return nil if the provided mob does not exist.
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken; mobGUID: UnitToken
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitThreatStateRestricted

### `UnitThreatPercentageOfLead(unit, mobGUID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken; mobGUID: UnitToken
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitThreatValuesRestricted

### `UnitThreatSituation(unit, mobGUID) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (UnitFrame)
- Arguments : unit: UnitToken; mobGUID: UnitToken?
- Retours : result: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitThreatStateRestricted

### `UnitTokenFromGUID(unitGUID) -> unitToken`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : unitGUID: WOWGUID
- Retours : unitToken: string?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenUnitIdentityRestricted

### `UnitTreatAsPlayerForDisplay(unit) -> treatAsPlayer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (NamePlates, Channels, UnitFrame)
- Arguments : unit: UnitToken
- Retours : treatAsPlayer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitTrialBankedLevels(unit) -> bankedLevels, xpIntoCurrentLevel, xpForNextLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StatusTrackingBar, ExpansionTrial)
- Arguments : unit: UnitToken
- Retours : bankedLevels: number; xpIntoCurrentLevel: number; xpForNextLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitTrialXP(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (StatusTrackingBar)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitUsesAmmo(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, InspectUI)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitUsingVehicle(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitVehicleSeatCount(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitVehicleSeatInfo(unit, virtualSeatIndex) -> controlType, occupantName, serverName, ejectable, canSwitchSeats`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : unit: UnitToken; virtualSeatIndex: luaIndex
- Retours : controlType: cstring; occupantName: cstring; serverName: cstring; ejectable: bool; canSwitchSeats: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitVehicleSkin(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBarController, OverrideActionBar)
- Arguments : unit: UnitToken?
- Retours : result: fileID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitWeaponAttackPower(unit) -> mainHandWeaponAttackPower, offHandWeaponAttackPower, rangedWeaponAttackPower`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : mainHandWeaponAttackPower: number; offHandWeaponAttackPower: number; rangedWeaponAttackPower: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitStatsRestricted

### `UnitWidgetSet(unit) -> uiWidgetSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : uiWidgetSet: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `UnitXP(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StatusTrackingBar, OverrideActionBar)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UnitXPMax(unit) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (StatusTrackingBar, OverrideActionBar)
- Arguments : unit: UnitToken
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `WorldLootObjectExists(unit) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitToken?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTIVE_PLAYER_SPECIALIZATION_CHANGED`
- Arguments : aucun documente

### `ARENA_COOLDOWNS_UPDATE`
- Arguments : aucun documente

### `ARENA_CROWD_CONTROL_SPELL_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; spellID: number
- Restrictions : SecretWhenLossOfControlInfoRestricted

### `AUTOFOLLOW_BEGIN`
- Arguments : name: cstring

### `AUTOFOLLOW_END`
- Arguments : aucun documente

### `CANCEL_SUMMON`
- Arguments : aucun documente

### `COMBO_TARGET_CHANGED`
- Arguments : aucun documente

### `CONFIRM_BINDER`
- Arguments : areaName: cstring

### `CONFIRM_SUMMON`
- Arguments : summonReason: number; skippingStartExperience: bool

### `ECLIPSE_DIRECTION_CHANGE`
- Arguments : direction: cstring

### `HEARTHSTONE_BOUND`
- Arguments : aucun documente

### `HONOR_XP_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `INCOMING_RESURRECT_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `INCOMING_SUMMON_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `KNOWN_TITLES_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `LOCALPLAYER_PET_RENAMED`
- Arguments : aucun documente

### `MIRROR_TIMER_PAUSE`
- Arguments : timerName: cstring; paused: number

### `MIRROR_TIMER_START`
- Arguments : timerName: cstring; value: number; maxValue: number; scale: number; paused: number; timerLabel: cstring

### `MIRROR_TIMER_STOP`
- Arguments : timerName: cstring

### `NEUTRAL_FACTION_SELECT_RESULT`
- Arguments : success: bool

### `OBJECT_ENTERED_AOI`
- Arguments : guid: WOWGUID

### `OBJECT_LEFT_AOI`
- Arguments : guid: WOWGUID

### `PARTY_KILL`
- Arguments : attackerGUID: WOWGUID; targetGUID: WOWGUID
- Restrictions : SecretWhenUnitIdentityRestricted

### `PET_BAR_UPDATE_USABLE`
- Arguments : aucun documente

### `PET_UI_UPDATE`
- Arguments : aucun documente

### `PLAYER_CAN_GLIDE_CHANGED`
- Arguments : canGlide: bool

### `PLAYER_DAMAGE_DONE_MODS`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_ENTER_COMBAT`
- Arguments : aucun documente

### `PLAYER_FARSIGHT_FOCUS_CHANGED`
- Arguments : aucun documente

### `PLAYER_FLAGS_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_FOCUS_CHANGED`
- Arguments : aucun documente

### `PLAYER_IMPULSE_APPLIED`
- Arguments : aucun documente

### `PLAYER_IS_GLIDING_CHANGED`
- Arguments : isGliding: bool

### `PLAYER_LEAVE_COMBAT`
- Arguments : aucun documente

### `PLAYER_LEVEL_CHANGED`
- Arguments : oldLevel: number; newLevel: number; real: bool

### `PLAYER_LEVEL_UP`
- Arguments : level: number; healthDelta: number; powerDelta: number; numNewTalents: number; numNewPvpTalentSlots: number; strengthDelta: number; agilityDelta: number; staminaDelta: number; intellectDelta: number; spiritDelta: number

### `PLAYER_MAX_LEVEL_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_MOUNT_DISPLAY_CHANGED`
- Arguments : aucun documente

### `PLAYER_PVP_KILLS_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_PVP_RANK_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_REGEN_DISABLED`
- Arguments : aucun documente

### `PLAYER_REGEN_ENABLED`
- Arguments : aucun documente

### `PLAYER_SOFT_ENEMY_CHANGED`
- Arguments : aucun documente

### `PLAYER_SOFT_FRIEND_CHANGED`
- Arguments : aucun documente

### `PLAYER_SOFT_INTERACT_CHANGED`
- Arguments : oldTarget: WOWGUID; newTarget: WOWGUID
- Restrictions : SecretWhenUnitIdentityRestricted

### `PLAYER_SOFT_TARGET_INTERACTION`
- Arguments : aucun documente

### `PLAYER_SPECIALIZATION_CHANGED`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `PLAYER_STARTED_LOOKING`
- Arguments : aucun documente

### `PLAYER_STARTED_MOVING`
- Arguments : aucun documente

### `PLAYER_STARTED_TURNING`
- Arguments : aucun documente

### `PLAYER_STOPPED_LOOKING`
- Arguments : aucun documente

### `PLAYER_STOPPED_MOVING`
- Arguments : aucun documente

### `PLAYER_STOPPED_TURNING`
- Arguments : aucun documente

### `PLAYER_TARGET_CHANGED`
- Arguments : aucun documente

### `PLAYER_TRIAL_XP_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `PLAYER_UPDATE_RESTING`
- Arguments : aucun documente

### `PLAYER_XP_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `PORTRAITS_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PROVING_GROUNDS_SCORE_UPDATE`
- Arguments : points: number

### `PVP_TIMER_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `RUNE_POWER_UPDATE`
- Arguments : runeIndex: number; added: bool?
- Restrictions : SecretPayloads

### `RUNE_TYPE_UPDATE`
- Arguments : runeIndex: number
- Restrictions : SecretPayloads

### `SHOW_FACTION_SELECT_UI`
- Arguments : aucun documente

### `SPELL_CONFIRMATION_PROMPT`
- Arguments : spellID: number; effectValue: number; message: cstring; duration: number; currencyTypesID: number; currencyCost: number; currentDifficulty: number; displayItemID: number; itemContext: number; treasureContextLevel: number

### `SPELL_CONFIRMATION_TIMEOUT`
- Arguments : spellID: number; effectValue: number

### `UNIT_ABSORB_AMOUNT_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_AREA_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_ARENA_COOLDOWNS_UPDATE`
- Role : Only signaled when the active player is a commentator or spectator.
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_ATTACK`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_ATTACK_POWER`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_ATTACK_SPEED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_CHEAT_TOGGLE_EVENT`
- Arguments : aucun documente

### `UNIT_CLASSIFICATION_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_COMBAT`
- Arguments : unitTarget: UnitTokenVariant; event: cstring; flagText: cstring; amount: number; schoolMask: number

### `UNIT_CONNECTION`
- Arguments : unitTarget: UnitTokenVariant; isConnected: bool

### `UNIT_CTR_OPTIONS`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_DAMAGE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_DEFENSE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_DIED`
- Arguments : unitGUID: WOWGUID
- Restrictions : SecretWhenUnitIdentityRestricted

### `UNIT_DISPLAYPOWER`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_DISTANCE_CHECK_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; isInDistance: bool
- Restrictions : SecretPayloads

### `UNIT_FACTION`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_FLAGS`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_FORM_CHANGED`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_HAPPINESS`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_HEAL_ABSORB_AMOUNT_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_HEAL_PREDICTION`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_HEALTH`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_IN_RANGE_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; isInRange: bool
- Restrictions : SecretPayloads

### `UNIT_INVENTORY_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_LEVEL`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_LOOT`
- Arguments : unitGUID: WOWGUID; hasLoot: bool

### `UNIT_MANA`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_MAX_HEALTH_MODIFIERS_CHANGED`
- Arguments : unitTarget: UnitTokenVariant; percentMaxHealthAdjusted: number
- Restrictions : SecretPayloads, UniqueEvent

### `UNIT_MAXHEALTH`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_MAXPOWER`
- Arguments : unitTarget: UnitTokenVariant; powerType: cstring

### `UNIT_MODEL_CHANGED`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_NAME_UPDATE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_OTHER_PARTY_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_PET`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_PET_EXPERIENCE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_PET_TRAINING_POINTS`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_PHASE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_PORTRAIT_UPDATE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_POWER_BAR_HIDE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_POWER_BAR_SHOW`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_POWER_BAR_TIMER_UPDATE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_POWER_FREQUENT`
- Arguments : unitTarget: UnitTokenVariant; powerType: cstring

### `UNIT_POWER_POINT_CHARGE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : SecretWhenUnitPowerRestricted, UniqueEvent

### `UNIT_POWER_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; powerType: cstring

### `UNIT_QUEST_LOG_CHANGED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_RANGED_ATTACK_POWER`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_RANGEDDAMAGE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_RESISTANCES`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_SPELL_HASTE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_SPELLCAST_CHANNEL_START`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_CHANNEL_STOP`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; interruptedBy: WOWGUID; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_CHANNEL_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_DELAYED`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_EMPOWER_START`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_EMPOWER_STOP`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; complete: bool; interruptedBy: WOWGUID; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_EMPOWER_UPDATE`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_FAILED`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_FAILED_QUIET`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_INTERRUPTED`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; interruptedBy: WOWGUID; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_INTERRUPTIBLE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_SPELLCAST_NOT_INTERRUPTIBLE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_SPELLCAST_RETICLE_CLEAR`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_RETICLE_TARGET`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_SENT`
- Arguments : unitTarget: UnitTokenVariant; target: cstring; castGUID: WOWGUID; spellID: number
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_START`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_STOP`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_SPELLCAST_SUCCEEDED`
- Arguments : unitTarget: UnitTokenVariant; castGUID: WOWGUID; spellID: number; castBarID: UnitCastBarID?
- Restrictions : SecretWhenUnitSpellCastRestricted

### `UNIT_STATS`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_TARGET`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_TARGETABLE_CHANGED`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_THREAT_LIST_UPDATE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UNIT_THREAT_SITUATION_UPDATE`
- Arguments : unitTarget: UnitTokenVariant
- Restrictions : UniqueEvent

### `UPDATE_EXHAUSTION`
- Arguments : aucun documente

### `UPDATE_MOUSEOVER_UNIT`
- Arguments : aucun documente

### `UPDATE_STEALTH`
- Arguments : aucun documente

### `VEHICLE_ANGLE_UPDATE`
- Arguments : normalizedPitch: number; radians: number

## Types

### `PhaseReason` (Enumeration)
- Valeurs : Phasing=0, Sharding=1, WarMode=2, ChromieTime=3, TimerunningHwt=4, RuleSet=5

### `PvPUnitClassification` (Enumeration)
- Valeurs : FlagCarrierHorde=0, FlagCarrierAlliance=1, FlagCarrierNeutral=2, CartRunnerHorde=3, CartRunnerAlliance=4, AssassinHorde=5, AssassinAlliance=6, OrbCarrierBlue=7, OrbCarrierGreen=8, OrbCarrierOrange=9, OrbCarrierPurple=10

### `CorruptionEffectInfo` (Structure)
- Champs : name: string; description: string; minCorruption: number

### `UnitCastingInfoResult` (Structure)
- Champs : name: cstring; displayName: string; textureID: fileID; startTimeMs: number; endTimeMs: number; isTradeskill: bool; castID: WOWGUID; notInterruptible: bool?; castingSpellID: number; castBarID: UnitCastBarID?; delayTimeMs: number

### `UnitChannelInfoResult` (Structure)
- Champs : name: cstring; displayName: cstring; textureID: fileID; startTimeMs: number; endTimeMs: number; isTradeskill: bool; notInterruptible: bool?; spellID: number; isEmpowered: bool; numEmpowerStages: number; castBarID: UnitCastBarID?

### `UnitCreatureFamilyResult` (Structure)
- Champs : name: cstring; id: number

### `UnitCreatureTypeResult` (Structure)
- Champs : name: cstring; id: number

### `UnitPowerBarInfo` (Structure)
- Champs : ID: number; barType: number; minPower: number; startInset: number; endInset: number; smooth: bool; hideFromOthers: bool; showOnRaid: bool; opaqueSpark: bool; opaqueFlash: bool; anchorTop: bool; forcePercentage: bool; sparkUnderFrame: bool; flashAtMinPower: bool; fractionalCounter: bool; animateNumbers: bool; attachTooltipToBar: bool

