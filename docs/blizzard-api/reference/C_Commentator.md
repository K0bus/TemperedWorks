---
title: Ref API - C_Commentator
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CommentatorFrame` (namespace `C_Commentator`) : 144 fonctions, 10 evenements, 12 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Commentator.AddPlayerOverrideName(playerName, overrideName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Arguments : playerName: string; overrideName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.AddTrackedDefensiveAuras(spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : spellIDs: table<number>
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.AddTrackedOffensiveAuras(spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : spellIDs: table<number>
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.AreTeamsSwapped() -> teamsAreSwapped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Retours : teamsAreSwapped: bool

### `C_Commentator.AssignPlayerToTeam(playerName, teamName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : playerName: string; teamName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.AssignPlayersToTeam(playerName, teamName)`
- Statut : **verifie en jeu : present**
- Arguments : playerName: table<string>; teamName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.AssignPlayersToTeamInCurrentInstance(teamIndex, teamName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : teamIndex: luaIndex; teamName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.CanUseCommentatorCheats() -> canUseCommentatorCheats`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Retours : canUseCommentatorCheats: bool

### `C_Commentator.ClearCameraTarget()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresActiveCommentator

### `C_Commentator.ClearFollowTarget()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresActiveCommentator

### `C_Commentator.ClearLookAtTarget(lookAtIndex)`
- Statut : **verifie en jeu : present**
- Arguments : lookAtIndex: luaIndex?
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.EnterInstance()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresCommentator

### `C_Commentator.ExitInstance()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Commentator)
- Restrictions : RequiresCommentator

### `C_Commentator.FindSpectatedUnit(unitToken) -> playerIndex, teamIndex, isPet`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitToken
- Retours : playerIndex: luaIndex; teamIndex: luaIndex; isPet: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.FindTeamNameInCurrentInstance(teamIndex) -> teamName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : teamIndex: luaIndex
- Retours : teamName: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.FindTeamNameInDirectory(playerNames) -> teamName`
- Statut : **verifie en jeu : present**
- Arguments : playerNames: table<string>
- Retours : teamName: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.FlushCommentatorHistory()`
- Statut : **verifie en jeu : present**

### `C_Commentator.FollowPlayer(factionIndex, playerIndex, forceInstantTransition)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Arguments : factionIndex: luaIndex; playerIndex: luaIndex; forceInstantTransition: bool?
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.FollowUnit(token)`
- Statut : **verifie en jeu : present**
- Arguments : token: string
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.ForceFollowTransition()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetAdditionalCameraWeight() -> teamIndex, playerIndex`
- Statut : **verifie en jeu : present**
- Retours : teamIndex: luaIndex; playerIndex: luaIndex
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetAdditionalCameraWeightByToken(unitToken) -> weight`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitToken
- Retours : weight: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetAllPlayerOverrideNames() -> nameEntries`
- Statut : **verifie en jeu : present**
- Retours : nameEntries: table<NameOverrideEntry>
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetCamera() -> xPos, yPos, zPos, yaw, pitch, roll, fov`
- Statut : **verifie en jeu : present**
- Retours : xPos: number; yPos: number; zPos: number; yaw: number; pitch: number; roll: number; fov: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator

### `C_Commentator.GetCameraCollision() -> isColliding`
- Statut : **verifie en jeu : present**
- Retours : isColliding: bool

### `C_Commentator.GetCameraPosition() -> xPos, yPos, zPos`
- Statut : **verifie en jeu : present**
- Retours : xPos: number; yPos: number; zPos: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator

### `C_Commentator.GetCombatEventInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetCommentatorHistory() -> history`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Retours : history: CommentatorHistory

### `C_Commentator.GetCommentatorMatchDataState() -> state`
- Statut : **verifie en jeu : present**
- Retours : state: CommentatorMatchDataState
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetCurrentMapID() -> mapID`
- Statut : **verifie en jeu : present**
- Retours : mapID: number?
- Restrictions : RequiresCommentator

### `C_Commentator.GetDampeningPercent() -> percentage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Retours : percentage: number

### `C_Commentator.GetDistanceBeforeForcedHorizontalConvergence() -> distance`
- Statut : **verifie en jeu : present**
- Retours : distance: number

### `C_Commentator.GetDurationToForceHorizontalConvergence() -> ms`
- Statut : **verifie en jeu : present**
- Retours : ms: number

### `C_Commentator.GetExcludeDistance() -> excludeDistance`
- Statut : **verifie en jeu : present**
- Retours : excludeDistance: number

### `C_Commentator.GetHardlockWeight() -> weight`
- Statut : **verifie en jeu : present**
- Retours : weight: number

### `C_Commentator.GetHorizontalAngleThresholdToSmooth() -> angle`
- Statut : **verifie en jeu : present**
- Retours : angle: number

### `C_Commentator.GetIndirectSpellID(trackedSpellID) -> indirectSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : trackedSpellID: number
- Retours : indirectSpellID: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetInstanceInfo(mapIndex, instanceIndex) -> mapID, mapName, status, instanceIDLow, instanceIDHigh`
- Statut : **verifie en jeu : present**
- Arguments : mapIndex: luaIndex; instanceIndex: luaIndex
- Retours : mapID: number; mapName: string?; status: number; instanceIDLow: number; instanceIDHigh: number
- Restrictions : MayReturnNothing, RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetLookAtLerpAmount() -> amount`
- Statut : **verifie en jeu : present**
- Retours : amount: number

### `C_Commentator.GetMapInfo(mapIndex) -> teamSize, minLevel, maxLevel, numInstances`
- Statut : **verifie en jeu : present**
- Arguments : mapIndex: luaIndex
- Retours : teamSize: number; minLevel: number; maxLevel: number; numInstances: number
- Restrictions : MayReturnNothing, RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetMatchDuration() -> seconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Retours : seconds: time_t

### `C_Commentator.GetMaxNumPlayersPerTeam() -> maxNumPlayersPerTeam`
- Statut : **verifie en jeu : present**
- Retours : maxNumPlayersPerTeam: number

### `C_Commentator.GetMaxNumTeams() -> maxNumTeams`
- Statut : **verifie en jeu : present**
- Retours : maxNumTeams: number

### `C_Commentator.GetMode() -> commentatorMode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Retours : commentatorMode: number

### `C_Commentator.GetMsToHoldForHorizontalMovement() -> ms`
- Statut : **verifie en jeu : present**
- Retours : ms: number

### `C_Commentator.GetMsToHoldForVerticalMovement() -> ms`
- Statut : **verifie en jeu : present**
- Retours : ms: number

### `C_Commentator.GetMsToSmoothHorizontalChange() -> ms`
- Statut : **verifie en jeu : present**
- Retours : ms: number

### `C_Commentator.GetMsToSmoothVerticalChange() -> ms`
- Statut : **verifie en jeu : present**
- Retours : ms: number

### `C_Commentator.GetNumMaps() -> numMaps`
- Statut : **verifie en jeu : present**
- Retours : numMaps: number

### `C_Commentator.GetNumPlayers(factionIndex) -> numPlayers`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : factionIndex: luaIndex
- Retours : numPlayers: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetOrCreateSeries(teamName1, teamName2) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : teamName1: string; teamName2: string
- Retours : data: CommentatorSeries
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerAuraInfo(teamIndex, playerIndex, spellID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; spellID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerAuraInfoByUnit(token, spellID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : token: UnitToken; spellID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerCooldownInfo(teamIndex, playerIndex, spellID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; spellID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerCooldownInfoByUnit(unitToken, spellID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Commentator)
- Arguments : unitToken: UnitToken; spellID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerCrowdControlInfo(teamIndex, playerIndex) -> spellID, expiration, duration`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex
- Retours : spellID: number; expiration: number; duration: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerCrowdControlInfoByUnit(token) -> spellID, expiration, duration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Commentator)
- Arguments : token: UnitToken
- Retours : spellID: number; expiration: number; duration: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerData(teamIndex, playerIndex) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex
- Retours : info: CommentatorPlayerData?
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerFlagInfo(teamIndex, playerIndex) -> hasFlag`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex
- Retours : hasFlag: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerFlagInfoByUnit(unitToken) -> hasFlag`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : unitToken: UnitToken
- Retours : hasFlag: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerItemCooldownInfo(teamIndex, playerIndex, itemID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; itemID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerItemCooldownInfoByUnit(unitToken, itemID) -> startTime, duration, enable`
- Statut : **verifie en jeu : present**
- Arguments : unitToken: UnitToken; itemID: number
- Retours : startTime: number; duration: number; enable: bool
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerOverrideName(originalName) -> overrideName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator, UnitFrame)
- Arguments : originalName: string
- Retours : overrideName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerSpellCharges(teamIndex, playerIndex, spellID) -> charges, maxCharges, startTime, duration`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; spellID: number
- Retours : charges: number; maxCharges: number; startTime: number; duration: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPlayerSpellChargesByUnit(unitToken, spellID) -> charges, maxCharges, startTime, duration`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : unitToken: UnitToken; spellID: number
- Retours : charges: number; maxCharges: number; startTime: number; duration: number
- Restrictions : MayReturnNothing, RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetPositionLerpAmount() -> amount`
- Statut : **verifie en jeu : present**
- Retours : amount: number

### `C_Commentator.GetSmoothFollowTransitioning() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool
- Restrictions : RequiresActiveCommentator

### `C_Commentator.GetSoftlockWeight() -> weight`
- Statut : **verifie en jeu : present**
- Retours : weight: number

### `C_Commentator.GetSpeedFactor() -> factor`
- Statut : **verifie en jeu : present**
- Retours : factor: number

### `C_Commentator.GetStartLocation(mapID) -> pos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : mapID: number
- Retours : pos: vector3
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetTeamColor(teamIndex) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Arguments : teamIndex: luaIndex
- Retours : color: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetTeamColorByUnit(unitToken) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : unitToken: UnitToken
- Retours : color: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetTimeLeftInMatch() -> timeLeft`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Commentator)
- Retours : timeLeft: number?

### `C_Commentator.GetTrackedSpellID(indirectSpellID) -> trackedSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : indirectSpellID: number
- Retours : trackedSpellID: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetTrackedSpells(teamIndex, playerIndex, category) -> spells, result`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; category: TrackedSpellCategory
- Retours : spells: table<number>?; result: TrackedSpellsResult
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetTrackedSpellsByUnit(unitToken, category) -> spells, result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Arguments : unitToken: UnitToken; category: TrackedSpellCategory
- Retours : spells: table<number>?; result: TrackedSpellsResult
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetUnitData(unitToken) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : unitToken: UnitToken
- Retours : data: CommentatorUnitData
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.GetWargameInfo(listID) -> name, minPlayers, maxPlayers, isArena`
- Statut : **verifie en jeu : present**
- Arguments : listID: number
- Retours : name: string; minPlayers: number; maxPlayers: number; isArena: bool
- Restrictions : MayReturnNothing, RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.HasTrackedAuras(token) -> hasOffensiveAura, hasDefensiveAura`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : token: UnitToken
- Retours : hasOffensiveAura: bool; hasDefensiveAura: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.IsSmartCameraLocked() -> isSmartCameraLocked`
- Statut : **verifie en jeu : present**
- Retours : isSmartCameraLocked: bool

### `C_Commentator.IsSpectating() -> isSpectating`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 27 appels (Commentator, FrameXML, PVPMatch)
- Retours : isSpectating: bool

### `C_Commentator.IsTrackedDefensiveAura(spellID) -> isDefensiveTrigger`
- Statut : **verifie en jeu : present**
- Arguments : spellID: number
- Retours : isDefensiveTrigger: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.IsTrackedOffensiveAura(spellID) -> isOffensiveTrigger`
- Statut : **verifie en jeu : present**
- Arguments : spellID: number
- Retours : isOffensiveTrigger: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.IsTrackedSpell(teamIndex, playerIndex, spellID, category) -> isTracked`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; spellID: number; category: TrackedSpellCategory
- Retours : isTracked: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.IsTrackedSpellByUnit(unitToken, spellID, category) -> isTracked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : unitToken: UnitToken; spellID: number; category: TrackedSpellCategory
- Retours : isTracked: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.IsUsingSmartCamera() -> isUsingSmartCamera`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Retours : isUsingSmartCamera: bool

### `C_Commentator.LookAtPlayer(factionIndex, playerIndex, lookAtIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Commentator)
- Arguments : factionIndex: luaIndex; playerIndex: luaIndex; lookAtIndex: luaIndex?
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.RemoveAllOverrideNames()`
- Statut : **verifie en jeu : present**

### `C_Commentator.RemovePlayerOverrideName(originalPlayerName)`
- Statut : **verifie en jeu : present**
- Arguments : originalPlayerName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.RequestPlayerCooldownInfo(teamIndex, playerIndex)`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.ResetFoVTarget()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)

### `C_Commentator.ResetSeriesScores(teamName1, teamName2)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : teamName1: string; teamName2: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.ResetSettings()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `C_Commentator.ResetTrackedAuras()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresActiveCommentator

### `C_Commentator.SendAddonMessage(prefix, message, chatType, target) -> result`
- Statut : **verifie en jeu : present**
- Role : Works the same as C_ChatInfo.SendAddonMessage but accepts secrets and is only allowed when outgoing addon comms are allowed (i.e. on tournament realms)
- Usage dans l'UI Blizzard : 1 appels (CooldownBroadcaster)
- Arguments : prefix: cstring; message: cstring; chatType: cstring?; target: cstring?
- Retours : result: SendAddonMessageResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SendAddonMessageLogged(prefix, message, chatType, target) -> result`
- Statut : **verifie en jeu : present**
- Role : Works the same as C_ChatInfo.SendAddonMessageLogged but accepts secrets and is only allowed when outgoing addon comms are allowed (i.e. on tournament realms)
- Arguments : prefix: cstring; message: cstring; chatType: cstring?; target: cstring?
- Retours : result: SendAddonMessageResult?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetAdditionalCameraWeight(teamIndex, playerIndex, weight)`
- Statut : **verifie en jeu : present**
- Arguments : teamIndex: luaIndex; playerIndex: luaIndex; weight: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetAdditionalCameraWeightByToken(unitToken, weight)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Arguments : unitToken: UnitToken; weight: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetBlocklistedAuras(spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetBlocklistedCooldowns(specID, spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : specID: number; spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetBlocklistedItemCooldowns(itemIDs)`
- Statut : **verifie en jeu : present**
- Arguments : itemIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetCamera(xPos, yPos, zPos, yaw, pitch, roll, fov)`
- Statut : **verifie en jeu : present**
- Arguments : xPos: number; yPos: number; zPos: number; yaw: number; pitch: number; roll: number; fov: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetCameraCollision(collide)`
- Statut : **verifie en jeu : present**
- Arguments : collide: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetCameraPosition(xPos, yPos, zPos, snapToLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : xPos: number; yPos: number; zPos: number; snapToLocation: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetCheatsEnabled(enableCheats)`
- Statut : **verifie en jeu : present**
- Arguments : enableCheats: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetCommentatorHistory(history)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : history: CommentatorHistory
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetDistanceBeforeForcedHorizontalConvergence(distance)`
- Statut : **verifie en jeu : present**
- Arguments : distance: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetDurationToForceHorizontalConvergence(ms)`
- Statut : **verifie en jeu : present**
- Arguments : ms: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetExcludeDistance(excludeDistance)`
- Statut : **verifie en jeu : present**
- Arguments : excludeDistance: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetFollowCameraSpeeds(elasticSpeed, minSpeed)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Commentator)
- Arguments : elasticSpeed: number; minSpeed: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetHardlockWeight(weight)`
- Statut : **verifie en jeu : present**
- Arguments : weight: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetHorizontalAngleThresholdToSmooth(angle)`
- Statut : **verifie en jeu : present**
- Arguments : angle: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetLookAtLerpAmount(amount)`
- Statut : **verifie en jeu : present**
- Arguments : amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMapAndInstanceIndex(mapIndex, instanceIndex)`
- Statut : **verifie en jeu : present**
- Arguments : mapIndex: luaIndex; instanceIndex: luaIndex
- Restrictions : RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMouseDisabled(disabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : disabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMoveSpeed(newSpeed)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : newSpeed: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMsToHoldForHorizontalMovement(ms)`
- Statut : **verifie en jeu : present**
- Arguments : ms: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMsToHoldForVerticalMovement(ms)`
- Statut : **verifie en jeu : present**
- Arguments : ms: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMsToSmoothHorizontalChange(ms)`
- Statut : **verifie en jeu : present**
- Arguments : ms: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetMsToSmoothVerticalChange(ms)`
- Statut : **verifie en jeu : present**
- Arguments : ms: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetPositionLerpAmount(amount)`
- Statut : **verifie en jeu : present**
- Arguments : amount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetRequestedDebuffCooldowns(specID, spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : specID: number; spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetRequestedDefensiveCooldowns(specID, spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : specID: number; spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetRequestedItemCooldowns(itemIDs)`
- Statut : **verifie en jeu : present**
- Arguments : itemIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetRequestedOffensiveCooldowns(specID, spellIDs)`
- Statut : **verifie en jeu : present**
- Arguments : specID: number; spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSeriesScore(teamName1, teamName2, scoringTeamName, score)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : teamName1: string; teamName2: string; scoringTeamName: string; score: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSeriesScores(teamName1, teamName2, score1, score2)`
- Statut : **verifie en jeu : present**
- Arguments : teamName1: string; teamName2: string; score1: number; score2: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSmartCameraLocked(locked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : locked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSmoothFollowTransitioning(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSoftlockWeight(weight)`
- Statut : **verifie en jeu : present**
- Arguments : weight: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetSpeedFactor(factor)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : factor: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetTargetHeightOffset(offset)`
- Statut : **verifie en jeu : present**
- Arguments : offset: number
- Restrictions : RequiresActiveCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SetUseSmartCamera(useSmartCamera)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : useSmartCamera: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.SnapCameraLookAtPoint()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Restrictions : RequiresActiveCommentator

### `C_Commentator.SpellUsesItemCharges(spellID) -> spellUsesItemCharges`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Commentator)
- Arguments : spellID: number
- Retours : spellUsesItemCharges: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.StartWargame(listID, teamSize, tournamentRules, teamOneCaptain, teamTwoCaptain)`
- Statut : **verifie en jeu : present**
- Arguments : listID: number; teamSize: number; tournamentRules: bool; teamOneCaptain: string; teamTwoCaptain: string
- Restrictions : RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.SwapTeamSides()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)

### `C_Commentator.ToggleCheats()`
- Statut : **verifie en jeu : present**

### `C_Commentator.UpdateMapInfo(targetPlayer)`
- Statut : **verifie en jeu : present**
- Arguments : targetPlayer: string?
- Restrictions : RequiresCommentator, SecretArguments=AllowedWhenUntainted

### `C_Commentator.UpdatePlayerInfo()`
- Statut : **verifie en jeu : present**
- Restrictions : RequiresCommentator

### `C_Commentator.ZoomIn()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SpectateFrame)

### `C_Commentator.ZoomIn_Position(zoomAmount)`
- Statut : **verifie en jeu : present**
- Arguments : zoomAmount: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Commentator.ZoomOut()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SpectateFrame)

### `C_Commentator.ZoomOut_Position(zoomAmount)`
- Statut : **verifie en jeu : present**
- Arguments : zoomAmount: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `COMMENTATOR_COMBAT_EVENT`
- Arguments : aucun documente

### `COMMENTATOR_ENTER_WORLD`
- Arguments : aucun documente

### `COMMENTATOR_HISTORY_FLUSHED`
- Arguments : aucun documente

### `COMMENTATOR_IMMEDIATE_FOV_UPDATE`
- Arguments : fov: number

### `COMMENTATOR_MAP_UPDATE`
- Arguments : aucun documente

### `COMMENTATOR_PLAYER_NAME_OVERRIDE_UPDATE`
- Arguments : nameToOverride: cstring; overrideName: cstring?

### `COMMENTATOR_PLAYER_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `COMMENTATOR_RESET_SETTINGS`
- Arguments : aucun documente

### `COMMENTATOR_TEAM_NAME_UPDATE`
- Arguments : teamName: string

### `COMMENTATOR_TEAMS_SWAPPED`
- Arguments : swapped: bool

## Types

### `TrackedSpellsResult` (Enumeration)
- Valeurs : Success=0, PlayerNotFound=1, NoCooldownInfo=2, MismatchedCooldownInfo=3

### `CommentatorHistory` (Structure)
- Champs : series: table<CommentatorSeries>; teamDirectory: table<CommentatorTeamDirectoryEntry>; overrideNameDirectory: table<CommentatorOverrideNameEntry>

### `CommentatorMatchDataState` (Structure)
- Champs : receivedPlayerInfo: bool; setInstancePlayers: bool; requestedCooldownInfo: bool; requestedPlayerCooldowns: table<TeamPlayerRequestedCooldownInfo>

### `CommentatorOverrideNameEntry` (Structure)
- Champs : originalName: string; newName: string

### `CommentatorPlayerData` (Structure)
- Champs : unitToken: string; name: string; faction: number; specialization: number; damageDone: number; damageTaken: number; healingDone: number; healingTaken: number; kills: number; deaths: number; soloShuffleRoundWins: number; soloShuffleRoundLosses: number

### `CommentatorSeries` (Structure)
- Champs : teams: table<CommentatorSeriesTeam>

### `CommentatorSeriesTeam` (Structure)
- Champs : name: string; score: number

### `CommentatorTeamDirectoryEntry` (Structure)
- Champs : playerName: string; teamName: string

### `CommentatorTrackedItemCooldown` (Structure)
- Champs : spellID: number; category: TrackedSpellCategory

### `CommentatorUnitData` (Structure)
- Champs : healthMax: number; health: number; absorbTotal: number; isDeadOrGhost: bool; isFeignDeath: bool; powerTypeToken: string; power: number; powerMax: number

### `NameOverrideEntry` (Structure)
- Champs : originalName: string; overrideName: string

### `TeamPlayerRequestedCooldownInfo` (Structure)
- Champs : teamIndex: number; playerIndex: number; cooldownsRequested: number

