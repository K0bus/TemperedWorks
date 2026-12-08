---
title: Ref API - Types D-G
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `Damageclass` (Enumeration)
- Valeurs : Physical=0, Holy=1, Fire=2, Nature=3, Frost=4, Shadow=5, Arcane=6, FirstResist=2, LastResist=6, MaskNone=0, MaskPhysical=1, MaskHoly=2, MaskFire=4, MaskNature=8, MaskFrost=16, MaskShadow=32, MaskArcane=64, AllPhysical=1, AllMagical=126, All=127, MaskFlamestrike=5, MaskFroststrike=17, MaskSpellstrike=65, MaskShadowstrike=33, MaskStormstrike=9, MaskHolystrike=3, MaskFrostfire=20, MaskSpellfire=68, MaskFirestorm=12, MaskShadowflame=36, MaskHolyfire=6, MaskSpellfrost=80, MaskFroststorm=24, MaskShadowfrost=48, MaskHolyfrost=18, MaskSpellstorm=72, MaskSpellshadow=96, MaskDivine=66, MaskShadowstorm=40, MaskHolystorm=10, MaskTwilight=34, MaskElemental=28, MaskChromatic=62, MaskMagical=126, MaskChaos=124, MaskCosmic=106

### `DamageclassType` (Enumeration)
- Valeurs : Physical=0, Magical=1

### `DamageMeterCombineSessionType` (Enumeration)
- Valeurs : None=0, ChallengeMode=1, Arena=2, ArenaMultiRound=3

### `DamageMeterNumbers` (Enumeration)
- Valeurs : Minimal=0, Compact=1, Complete=2

### `DamageMeterOverrideType` (Enumeration)
- Valeurs : Ignore=0, AllowFriendlyFire=1, RedirectSourceToOwner=2, RedirectSourceToAuraCaster=3, IgnoreForAbsorbSpell=4

### `DamageMeterSessionType` (Enumeration)
- Valeurs : Overall=0, Current=1, Expired=2

### `DamageMeterSourceDisplayType` (Enumeration)
- Valeurs : None=0, Ally=1, Enemy=2

### `DamageMeterSpellDetailsDisplayType` (Enumeration)
- Valeurs : SpellCasted=0, UnitSpecificSpellCasted=1, SpellAffected=2, Deaths=3, EnemyDamageTaken=4

### `DamageMeterStorageType` (Enumeration)
- Valeurs : Damage=0, HealingAndAbsorbs=1, Absorbs=2, Interrupts=3, Dispels=4, DamageTaken=5, AvoidableDamageTaken=6, Deaths=7, EnemyDamageTaken=8

### `DamageMeterStyle` (Enumeration)
- Valeurs : Default=0, Thin=1, Bordered=2, FullBackground=3

### `DamageMeterType` (Enumeration)
- Valeurs : DamageDone=0, Dps=1, HealingDone=2, Hps=3, Absorbs=4, Interrupts=5, Dispels=6, DamageTaken=7, AvoidableDamageTaken=8, Deaths=9, EnemyDamageTaken=10

### `DamageMeterVisibility` (Enumeration)
- Valeurs : Always=0, InCombat=1, Hidden=2, InGroup=3

### `DateTimeStyle` (Enumeration)
- Valeurs : None=0, Short=1, Medium=2, Long=3, Full=4

### `DBColorExport` (Structure)
- Champs : baseTag: cstring; color: colorRGBA

### `DeathRecapConsts` (Constants)
- Constantes : 

### `DelveAssistActionData` (Structure)
- Champs : assistedPlayer: string; mapName: cstring?; creatureName: cstring?; receivedSpellID: number?; assistAction: AssistActionType

### `DelvesConsts` (Constants)
- Constantes : 

### `DisableAccountProfilesFlags` (Enumeration)
- Valeurs : None=0, Document=1, SharedCollections=2, MountsCollections=4, PetsCollections=8, ItemsCollections=16, DecorsCollections=32

### `DiscordAccountType` (Enumeration)
- Valeurs : Normal=0, Provisional=1

### `DiscordChannelID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DiscordChatInfo` (Structure)
- Champs : userID: DiscordMemberOpaqueID; globalName: string; type: DiscordDisplayNameType = Default; lastOnlineGUID: WOWGUID; lastOnlineName: string; hasAttachment: bool; hasPoll: bool; hasEmbed: bool; hasSticker: bool; hasEmoji: bool; hasError: bool; hasForwardedMessage: bool; forwardedMessage: string; fromDiscord: bool

### `DiscordDisplayNameType` (Enumeration)
- Valeurs : Default=0, LastOnline=1, GlobalName=2

### `DiscordGuildID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DiscordGuildSettings` (Enumeration)
- Valeurs : SeparateStream=1

### `DiscordID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DiscordLobbyID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DiscordMemberID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DiscordMessageID` (Enumeration)
- Valeurs : InvalidDiscordID=0

### `DoorConnectionInfo` (Structure)
- Champs : doorID: number; connectionType: HousingRoomComponentType; doorFacing: number

### `DurationTextBindingColorOptions` (Structure)
- Champs : curve: LuaColorCurveObject; property: DurationTextBindingProperty

### `DurationTextBindingFormatComponent` (Structure)
- Champs : property: DurationTextBindingProperty; formatter: NumericFormatter

### `DurationTextBindingFormatOptions` (Structure)
- Champs : formatString: stringView; components: table<DurationTextBindingFormatComponent>

### `DurationTextBindingProperty` (Enumeration)
- Valeurs : RemainingDuration=0, RemainingPercent=1, ElapsedDuration=2, ElapsedPercent=3, TotalDuration=4, StartTime=5, EndTime=6

### `DurationTimeModifier` (Enumeration)
- Valeurs : RealTime=0, BaseTime=1

### `DyeColorCategoryDisplayInfo` (Structure)
- Champs : ID: number; name: cstring

### `DyeColorDisplayInfo` (Structure)
- Champs : ID: number; dyeColorCategoryID: number; name: cstring; sortOrder: number; swatchColorStart: colorRGB; swatchColorEnd: colorRGB; itemID: number?; numOwned: number

### `EditModeAccountSetting` (Enumeration)
- Valeurs : ShowGrid=0, GridSpacing=1, SettingsExpanded=2, ShowTargetAndFocus=3, ShowStanceBar=4, ShowPetActionBar=5, ShowPossessActionBar=6, ShowCastBar=7, ShowEncounterBar=8, ShowExtraAbilities=9, ShowBuffsAndDebuffs=10, DeprecatedShowDebuffFrame=11, ShowPartyFrames=12, ShowRaidFrames=13, ShowTalkingHeadFrame=14, ShowVehicleLeaveButton=15, ShowBossFrames=16, ShowArenaFrames=17, ShowLootFrame=18, ShowHudTooltip=19, ShowStatusTrackingBar2=20, ShowDurabilityFrame=21, EnableSnap=22, EnableAdvancedOptions=23, ShowPetFrame=24, ShowTimerBars=25, ShowVehicleSeatIndicator=26, ShowArchaeologyBar=27, ShowCooldownViewer=28, ShowPersonalResourceDisplay=29, ShowEncounterEvents=30, ShowDamageMeter=31, ShowExternalDefensives=32, ShowRaidWarning=33, ShowTotemActionBar=34, ShowGroupFinder=35, ShowLossOfControl=36, ShowSwingTimer=37

### `EditModeActionBarSetting` (Enumeration)
- Valeurs : Orientation=0, NumRows=1, NumIcons=2, IconSize=3, IconPadding=4, VisibleSetting=5, HideBarArt=6, DeprecatedSnapToSide=7, HideBarScrolling=8, AlwaysShowButtons=9

### `EditModeActionBarSystemIndices` (Enumeration)
- Valeurs : MainBar=1, Bar2=2, Bar3=3, RightBar1=4, RightBar2=5, ExtraBar1=6, ExtraBar2=7, ExtraBar3=8, StanceBar=11, PetActionBar=12, PossessActionBar=13

### `EditModeArchaeologyBarSetting` (Enumeration)
- Valeurs : Size=0

### `EditModeAuraFrameSetting` (Enumeration)
- Valeurs : Orientation=0, IconWrap=1, IconDirection=2, IconLimitBuffFrame=3, IconLimitDebuffFrame=4, IconSize=5, IconPadding=6, DeprecatedShowFull=7, VisibleSetting=8, Opacity=9, ShowDispelType=10

### `EditModeAuraFrameSystemIndices` (Enumeration)
- Valeurs : BuffFrame=1, DebuffFrame=2, ExternalDefensivesFrame=3

### `EditModeBagsSetting` (Enumeration)
- Valeurs : Orientation=0, Direction=1, Size=2, BagSlotPadding=3

### `EditModeCastBarSetting` (Enumeration)
- Valeurs : BarSize=0, LockToPlayerFrame=1, ShowCastTime=2

### `EditModeChatFrameSetting` (Enumeration)
- Valeurs : WidthHundreds=0, WidthTensAndOnes=1, HeightHundreds=2, HeightTensAndOnes=3

### `EditModeConsts` (Constants)
- Constantes : 

### `EditModeCooldownViewerSetting` (Enumeration)
- Valeurs : Orientation=0, IconLimit=1, IconDirection=2, IconSize=3, IconPadding=4, Opacity=5, VisibleSetting=6, BarContent=7, HideWhenInactive=8, ShowTimer=9, ShowTooltips=10, BarWidthScale=11

### `EditModeCooldownViewerSystemIndices` (Enumeration)
- Valeurs : Essential=1, Utility=2, BuffIcon=3, BuffBar=4

### `EditModeDamageMeterSetting` (Enumeration)
- Valeurs : Visibility=0, Style=1, Numbers=2, FrameWidth=3, FrameHeight=4, Padding=5, Transparency=6, ObsoleteReuse1=7, ShowSpecIcon=8, ShowClassColor=9, BarHeight=10, TextSize=11, BackgroundTransparency=12

### `EditModeDurabilityFrameSetting` (Enumeration)
- Valeurs : Size=0

### `EditModeEncounterEventsSetting` (Enumeration)
- Valeurs : Orientation=0, IconDirection=1, ShowSpellName=2, IconSize=3, OverallSize=4, BackgroundTransparency=5, Transparency=6, Visibility=7, TooltipAnchor=8, ShowTimer=9, ViewType=10, FlipHorizontally=11, BarWidth=12, Padding=13

### `EditModeEncounterEventsSystemIndices` (Enumeration)
- Valeurs : Timeline=1, CriticalWarnings=2, MediumWarnings=3, NormalWarnings=4

### `EditModeGamepadMainActionBarSetting` (Enumeration)
- Valeurs : Compact=0, ShowEmptyBars=1, ShowButtonPrompts=2, ShowHighlight=3, ShouldExpand=4

### `EditModeGroupFinderSetting` (Enumeration)
- Valeurs : Size=0

### `EditModeLayoutConsts_Mainline` (Constants)
- Constantes : 

### `EditModeLayoutType` (Enumeration)
- Valeurs : Preset=0, Account=1, Character=2, Override=3

### `EditModeLossOfControlSetting` (Enumeration)
- Valeurs : Size=0

### `EditModeMainActionBarEndCapSetting` (Enumeration)
- Valeurs : Hidden=0

### `EditModeMainActionBarEndCapSystemIndices` (Enumeration)
- Valeurs : EndCapLeft=1, EndCapRight=2

### `EditModeMicroMenuSetting` (Enumeration)
- Valeurs : Orientation=0, Order=1, Size=2, DeprecatedEyeSize=3

### `EditModeMinimapSetting` (Enumeration)
- Valeurs : HeaderUnderneath=0, RotateMinimap=1, Size=2, IconScale=3

### `EditModeObjectiveTrackerSetting` (Enumeration)
- Valeurs : Height=0, Opacity=1, TextSize=2

### `EditModePersonalResourceDisplaySetting` (Enumeration)
- Valeurs : HideHealth=0, DeprecatedOnlyShowInCombat=1, HidePower=2, HideClassInfo=3, HealthBarHeight=4, PowerBarHeight=5, Padding=6, Opacity=7, VisibleSetting=8, Size=9, HideClassInfoOnPlayerFrame=10, ShowClassColor=11, BarWidth=12, ShowBarText=13, HideAltPower=14

### `EditModePresetLayouts` (Enumeration)
- Valeurs : Modern=0, Classic=1, Gamepad=2

### `EditModeRaidWarningSetting` (Enumeration)
- Valeurs : None=0

### `EditModeSettingDisplayType` (Enumeration)
- Valeurs : Dropdown=0, Checkbox=1, Slider=2

### `EditModeStatusTrackingBarSetting` (Enumeration)
- Valeurs : Height=0, Width=1, TextSize=2, Size=3

### `EditModeStatusTrackingBarSystemIndices` (Enumeration)
- Valeurs : StatusTrackingBar1=1, StatusTrackingBar2=2

### `EditModeSwingTimerSetting` (Enumeration)
- Valeurs : Scale=0, Opacity=1, Visibility=2, Width=3, Height=4, ShowBarTitle=5, ShowTime=6

### `EditModeSwingTimerSystemIndices` (Enumeration)
- Valeurs : MainHand=1, OffHand=2, Ranged=3

### `EditModeSwingTimerVisibility` (Enumeration)
- Valeurs : Always=0, InCombat=1, Hidden=2

### `EditModeSystem` (Enumeration)
- Valeurs : ActionBar=0, CastBar=1, Minimap=2, UnitFrame=3, EncounterBar=4, ExtraAbilities=5, AuraFrame=6, TalkingHeadFrame=7, ChatFrame=8, VehicleLeaveButton=9, LootFrame=10, HudTooltip=11, ObjectiveTracker=12, MicroMenu=13, Bags=14, StatusTrackingBar=15, DurabilityFrame=16, TimerBars=17, VehicleSeatIndicator=18, ArchaeologyBar=19, CooldownViewer=20, PersonalResourceDisplay=21, EncounterEvents=22, DamageMeter=23, RaidWarning=24, TotemActionBar=25, MainActionBarEndCap=26, GroupFinder=27, LossOfControl=28, SwingTimer=29, GamepadMainActionBar=30

### `EditModeTimerBarsSetting` (Enumeration)
- Valeurs : Size=0

### `EditModeUnitFrameSetting` (Enumeration)
- Valeurs : HidePortrait=0, CastBarUnderneath=1, BuffsOnTop=2, UseLargerFrame=3, UseRaidStylePartyFrames=4, ShowPartyFrameBackground=5, UseHorizontalGroups=6, CastBarOnSide=7, ShowCastTime=8, ViewRaidSize=9, FrameWidth=10, FrameHeight=11, DisplayBorder=12, RaidGroupDisplayType=13, SortPlayersBy=14, RowSize=15, FrameSize=16, ViewArenaSize=17, AuraOrganizationType=18, DebuffIconSize=19, Opacity=20, BigDefensiveIconSize=21, BuffIconSize=22

### `EditModeUnitFrameSystemIndices` (Enumeration)
- Valeurs : Player=1, Target=2, Focus=3, Party=4, Raid=5, Boss=6, Arena=7, Pet=8

### `EditModeVehicleSeatIndicatorSetting` (Enumeration)
- Valeurs : Size=0

### `EncodingLimits` (Constants)
- Constantes : 

### `EncounterEventCastState` (Enumeration)
- Valeurs : Casting=1, NotCasting=2, Expired=3

### `EncounterEventColorTrigger` (Enumeration)
- Valeurs : TextWarning=0, TimelineEvent=1, TimelineEventHighlight=2

### `EncounterEventIconmask` (Enumeration)
- Valeurs : DeadlyEffect=1, EnrageEffect=2, BleedEffect=4, MagicEffect=8, DiseaseEffect=16, CurseEffect=32, PoisonEffect=64, TankRole=128, HealerRole=256, DpsRole=512

### `EncounterEventInfo` (Structure)
- Champs : encounterEventID: number; enabled: bool; spellID: number; iconFileID: number; severity: EncounterEventSeverity; icons: EncounterEventIconmask

### `EncounterEventSeverity` (Enumeration)
- Valeurs : Low=0, Medium=1, High=2

### `EncounterEventsIconDirection` (Enumeration)
- Valeurs : Left=0, Right=1, Top=0, Bottom=1

### `EncounterEventsOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `EncounterEventSoundInfo` (Structure)
- Champs : file: FileAsset; channel: UISoundSubType = g_defaultSI3UISoundSubTypeForLua; volume: number = 1

### `EncounterEventSoundTrigger` (Enumeration)
- Valeurs : OnTextWarningShown=0, OnTimelineEventFinished=1, OnTimelineEventHighlight=2

### `EncounterEventsTooltipAnchor` (Enumeration)
- Valeurs : Hidden=0, Default=1, Cursor=2

### `EncounterEventsViewType` (Enumeration)
- Valeurs : Timeline=0, Bars=1

### `EncounterEventsVisibility` (Enumeration)
- Valeurs : Always=0, InEncounter=1, DeprecatedHidden=2

### `EncounterTimelineEventConstants` (Constants)
- Constantes : 

### `EncounterTimelineEventSortDirection` (Enumeration)
- Valeurs : Descending=0, Ascending=1

### `EncounterTimelineEventSource` (Enumeration)
- Role : Enumeration of all encounter timeline event sources.
- Valeurs : Encounter=0, Script=1, EditMode=2

### `EncounterTimelineEventState` (Enumeration)
- Role : Enumeration of all encounter timeline event states.
- Valeurs : Active=0, Paused=1, Finished=2, Canceled=3

### `EncounterTimelineIconMasks` (Constants)
- Constantes : 

### `EncounterTimelineIconSet` (Enumeration)
- Valeurs : TankAlert=1, HealerAlert=2, DamageAlert=3, Deadly=4, Dispel=5, Enrage=6

### `EncounterTimelineTrack` (Enumeration)
- Role : Enumeration of all encounter timeline tracks., Tracks are not permitted to overlap (but may have a zero duration span), and are contiguously ordered from shortest maximum duration to longest.
- Valeurs : Queued=0, Short=1, Medium=2, Long=3, Indeterminate=4

### `EncounterTimelineTrackType` (Enumeration)
- Role : Enumeration of all encounter timeline track types. Track types infer behavioral aspects of the track, for example whether or not we associate sort orders to events in the track.
- Valeurs : Hidden=0, Sorted=1, Linear=2

### `EncounterTimelineViewType` (Enumeration)
- Role : Enumeration of view types for the timeline., View types control layout parameters for the timeline such as maximum track durations and event counts, and optimize event processing for expected display behaviors.
- Valeurs : None=0, Timeline=1, Bars=2

### `EncounterTrackingInfo` (Structure)
- Champs : encounterName: cstring; journalEncounterID: number?; journalInstanceID: number?; instanceName: cstring; subText: cstring?; difficultyID: number?; lfgDungeonID: number?; groupFinderActivityID: number?

### `EnvironmentalDamageFlags` (Enumeration)
- Valeurs : OneTime=1, DmgIsPct=2

### `Environmentaldamagetype` (Enumeration)
- Valeurs : Fatigue=0, Drowning=1, Falling=2, Lava=3, Slime=4, Fire=5

### `EventRealmQueues` (Enumeration)
- Valeurs : None=0, PlunderstormSolo=1, PlunderstormDuo=2, PlunderstormTrio=4, PlunderstormTraining=8

### `EventScheduler` (Constants)
- Constantes : 

### `EventToastDisplayType` (Enumeration)
- Valeurs : NormalSingleLine=0, NormalBlockText=1, NormalTitleAndSubTitle=2, NormalTextWithIcon=3, LargeTextWithIcon=4, NormalTextWithIconAndRarity=5, Scenario=6, ChallengeMode=7, ScenarioClickExpand=8, WeeklyRewardUnlock=9, WeeklyRewardUpgrade=10, FlightpointDiscovered=11, CapstoneUnlocked=12, SingleLineWithIcon=13, Scoreboard=14, HouseUpgradeAvailable=15

### `EventToastEventType` (Enumeration)
- Valeurs : LevelUp=0, LevelUpSpell=1, LevelUpDungeon=2, LevelUpRaid=3, LevelUpPvP=4, PetBattleNewAbility=5, PetBattleFinalRound=6, PetBattleCapture=7, BattlePetLevelChanged=8, BattlePetLevelUpAbility=9, QuestBossEmote=10, MythicPlusWeeklyRecord=11, QuestTurnedIn=12, WorldStateChange=13, Scenario=14, LevelUpOther=15, PlayerAuraAdded=16, PlayerAuraRemoved=17, SpellScript=18, CriteriaUpdated=19, PvPTierUpdate=20, SpellLearned=21, TreasureItem=22, WeeklyRewardUnlock=23, WeeklyRewardUpgrade=24, FlightpointDiscovered=25, HouseUpgradeAvailable=26, RenownFactionLeveledUp=27

### `EventToastFlags` (Enumeration)
- Valeurs : DisableRightClickDismiss=1

### `EvictionType` (Enumeration)
- Valeurs : Outsider=0, OutsiderParty=1, JoinParty=2, LeaveParty=3, ServerExpiryNormal=4, ServerExpiryAggressive=5, ServerExpiryParty=6

### `ExcludedCensorSources` (Enumeration)
- Valeurs : None=0, Friends=1, Guild=2, Reserve1=4, Reserve2=8, Reserve3=16, Reserve4=32, Reserve5=64, Reserve6=128, All=255

### `ExpansionLandingPageType` (Enumeration)
- Valeurs : None=0, Midnight=1

### `ExpansionLevel` (Enumeration)
- Valeurs : None=0, BurningCrusade=1, Northrend=2, Cataclysm=3, MistsOfPandaria=4, Draenor=5, Legion=6, BattleForAzeroth=7, Shadowlands=8, Dragonflight=9, WarWithin=10, Midnight=11, LastTitan=12

### `FollowerAbilityCastResult` (Enumeration)
- Valeurs : Success=0, Failure=1, NoPendingCast=2, InvalidTarget=3, InvalidFollowerSpell=4, RerollNotAllowed=5, SingleMissionDuration=6, MustTargetFollower=7, MustTargetTrait=8, InvalidFollowerType=9, MustBeUnique=10, CannotTargetLimitedUseFollower=11, MustTargetLimitedUseFollower=12, AlreadyAtMaxDurability=13, CannotTargetNonAutoMissionFollower=14

### `FontStringScaleAnimationMode` (Enumeration)
- Valeurs : FontSize=0, Vertex=1

### `ForbiddenAspect` (Enumeration)
- Valeurs : SetToDefaults=1, ScriptBindings=2, UntrustedScriptExecution=4, UntrustedLayoutScriptExecution=8, EventRegistrations=16, AlwaysPropagateInput=32, ScriptedInput=64, QueryFocus=128, ChangeAnimationTarget=256, RemoveSecretAspects=512, ChangeParent=1024, SetTexture=2048, QueryRotation=4096, QueryAnimationProgress=8192, AddAnimations=16384

### `FragmentID` (Enumeration)
- Valeurs : MirrorState=0, AuthMirrorState=1, EntityPosition=2, CgObject=3, JamDispatcher=4, HeartbeatData=5, FTransportLink=6, ClientObservablesData=7, TimerQueues=8, TransferSuspensionData=9, DeferredMessages=10, FPersistableJamServers=11, FPlayerJamServers=12, FLootObjectList=13, FPlayerOwnershipLink=14, FUnitAreaTriggerLink=15, Actor=16, FPhaseShiftData=17, FVendor=18, MirroredObjectC=19, FMeshObjectData=20, FHousingDecor=21, FHousingRoom=22, FHousingRoomComponentMesh=23, FHousingPlayerHouse=24, FHousingHouseDecorSet=25, FHousingHouseRoomSet=26, FHousingDecorProxy=27, FJamHousingCornerstone=28, FHousingDecorActor=29, FHousingPlotAreaTrigger=30, FNeighborhoodMirrorData=31, FMirroredPositionData=32, FPlayerHouseInfo=33, FHousingStorageMirrorData=34, FHousingFixture=35, FHousingHouseFixtureSet=36, Timer=37, FPlayerInitiativeInfo=38, FNeighborhoodStateData=39, FUnitAIGroupLink=40, FPathingDynamicLinks=41, FPathingDoor=42, FWorldStateListenerData=43, FMapObject=44, TagItem=200, TagContainer=201, TagAzeriteEmpoweredItem=202, TagAzeriteItem=203, TagUnit=204, TagPlayer=205, TagGameObject=206, TagDynamicObject=207, TagCorpse=208, TagAreaTrigger=209, TagSceneObject=210, TagConversation=211, TagAIGroup=212, TagScenario=213, TagLootObject=214, TagActivePlayer=215, TagActiveClientS=216, TagActiveObjectC=217, TagVisibleObjectC=218, TagUnitVehicle=219, TagHousingRoom=220, TagMeshObject=221, TagHousingSubdivisionObject=222, TagHousingPoolObject=223, TagHouseExteriorPiece=224, TagHouseExteriorRoot=225, TagHousingDecorProxyGameObject=226, TestFragment_1=250, TestFragment_2=251, TestFragment_3=252, TestFragment_4=253, TestFragment_5=254, ReservedArchetypeSeparator=255

### `GamePadPowerLevel` (Enumeration)
- Valeurs : Critical=0, Low=1, Medium=2, High=3, Wired=4, Unknown=5

### `GameRuleFlags` (Enumeration)
- Valeurs : None=0, AllowClient=1, RequiresDefault=2

### `GameRuleType` (Enumeration)
- Valeurs : Int=0, Float=1, Bool=2

### `GarrAutoBoardIndex` (Enumeration)
- Valeurs : None=-1, AllyLeftBack=0, AllyRightBack=1, AllyLeftFront=2, AllyCenterFront=3, AllyRightFront=4, EnemyLeftFront=5, EnemyCenterLeftFront=6, EnemyCenterRightFront=7, EnemyRightFront=8, EnemyLeftBack=9, EnemyCenterLeftBack=10, EnemyCenterRightBack=11, EnemyRightBack=12

### `GarrAutoCombatantRole` (Enumeration)
- Valeurs : None=0, Melee=1, RangedPhysical=2, RangedMagic=3, HealSupport=4, Tank=5

### `GarrAutoCombatSpellTutorialFlag` (Enumeration)
- Valeurs : None=0, Single=1, Column=2, Row=3, All=4

### `GarrAutoCombatTutorial` (Enumeration)
- Valeurs : SelectMission=1, PlaceCompanion=2, HealCompanion=4, LevelHeal=8, BeneficialEffect=16, AttackSingle=32, AttackColumn=64, AttackRow=128, AttackAll=256, TroopTutorial=512, EnvironmentalEffect=1024

### `GarrAutoEventFlags` (Enumeration)
- Valeurs : None=0, AutoAttack=1, Passive=2, Environment=4

### `GarrAutoMissionEventType` (Enumeration)
- Valeurs : MeleeDamage=0, RangeDamage=1, SpellMeleeDamage=2, SpellRangeDamage=3, Heal=4, PeriodicDamage=5, PeriodicHeal=6, ApplyAura=7, RemoveAura=8, Died=9

### `GarrAutoPreviewTargetType` (Enumeration)
- Valeurs : None=0, Damage=1, Heal=2, Buff=4, Debuff=8

### `GarrFollowerMissionCompleteState` (Enumeration)
- Valeurs : Alive=0, KilledByMissionFailure=1, SavedByPreventDeath=2, OutOfDurability=3

### `GarrFollowerQuality` (Enumeration)
- Valeurs : None=0, Common=1, Uncommon=2, Rare=3, Epic=4, Legendary=5, Title=6

### `GarrisonAbilityEffect` (Structure)
- Champs : name: cstring; description: cstring; icon: number; factor: number

### `GarrisonFollowerAbilityInfo` (Structure)
- Champs : id: number; name: cstring; description: string; icon: number; isTrait: bool; isSpecialization: bool; temporary: bool; category: cstring?; counters: table<GarrisonAbilityEffect>; isEmptySlot: bool

### `GarrisonFollowerType` (Enumeration)
- Valeurs : FollowerType_6_0_GarrisonFollower=1, FollowerType_6_0_Boat=2, FollowerType_7_0_GarrisonFollower=4, FollowerType_8_0_GarrisonFollower=22, FollowerType_9_0_GarrisonFollower=123

### `GarrisonTalentAvailability` (Enumeration)
- Valeurs : Available=0, Unavailable=1, UnavailableAnotherIsResearching=2, UnavailableNotEnoughResources=3, UnavailableNotEnoughGold=4, UnavailableTierUnavailable=5, UnavailablePlayerCondition=6, UnavailableAlreadyHave=7, UnavailableRequiresPrerequisiteTalent=8

### `GarrisonTalentCurrencyCostInfo` (Structure)
- Champs : currencyType: number; currencyQuantity: number

### `GarrisonTalentInfo` (Structure)
- Champs : id: number; ability: GarrisonFollowerAbilityInfo; name: string; icon: number; tier: number; uiOrder: number; type: number; prerequisiteTalentID: number?; selected: bool; researched: bool; ignoreTalent: bool; researchDuration: time_t; startTime: time_t; timeRemaining: time_t; researchGoldCost: number; researchCurrencyCosts: table<GarrisonTalentCurrencyCostInfo>; talentAvailability: GarrisonTalentAvailability; talentRank: number; talentMaxRank: number; isBeingResearched: bool; description: string; perkSpellID: number; researchDescription: string?; playerConditionReason: string?; socketInfo: GarrisonTalentSocketInfo; treeID: number

### `GarrisonTalentSocketInfo` (Structure)
- Champs : socketType: number; socketSubtype: number; misc0: number; misc1: number

### `GarrisonTalentTreeInfo` (Structure)
- Champs : treeID: number; title: cstring; textureKit: textureKit; talents: table<GarrisonTalentInfo>; isClassAgnostic: bool; isThemed: bool; featureType: number; featureSubtype: number

### `GarrisonType` (Enumeration)
- Valeurs : Type_6_0_Garrison=2, Type_7_0_Garrison=3, Type_8_0_Garrison=9, Type_9_0_Garrison=111

### `GarrTalentCostType` (Enumeration)
- Valeurs : Initial=0, Respec=1, MakePermanent=2, TreeReset=3

### `GarrTalentFeatureSubtype` (Enumeration)
- Valeurs : Generic=0, Bastion=1, Revendreth=2, Ardenweald=3, Maldraxxus=4

### `GarrTalentFeatureType` (Enumeration)
- Valeurs : Generic=0, AnimaDiversion=1, TravelPortals=2, Adventures=3, ReservoirUpgrades=4, SanctumUnique=5, SoulBinds=6, AnimaDiversionMap=7, Cyphers=8

### `GarrTalentResearchCostSource` (Enumeration)
- Valeurs : Talent=0, Tree=1

### `GarrTalentSocketType` (Enumeration)
- Valeurs : None=0, Spell=1, Conduit=2

### `GarrTalentTreeType` (Enumeration)
- Valeurs : Tiers=0, Classic=1

### `GarrTalentType` (Enumeration)
- Valeurs : Standard=0, Minor=1, Major=2, Socket=3

### `GarrTalentUI` (Enumeration)
- Valeurs : Generic=0, CovenantSanctum=1, SoulBinds=2, AnimaDiversionMap=3

### `GatheringOperationBonusStatInfo` (Structure)
- Champs : bonusStatName: string; bonusStatValue: number; ratingDescription: string; ratingPct: number; bonusRatingPct: number

### `GatheringOperationInfo` (Structure)
- Champs : spellID: number; maxDifficulty: number; baseSkill: number; bonusSkill: number; bonusStats: table<GatheringOperationBonusStatInfo>

### `GossipNpcOption` (Enumeration)
- Valeurs : None=0, Vendor=1, Taxinode=2, Trainer=3, SpiritHealer=4, Binder=5, Banker=6, PetitionVendor=7, GuildTabardVendor=8, Battlemaster=9, Auctioneer=10, TalentMaster=11, Stablemaster=12, PetSpecializationMaster=13, GuildBanker=14, Spellclick=15, DisableXPGain=16, EnableXPGain=17, Mailbox=18, WorldPvPQueue=19, LFGDungeon=20, ArtifactRespec=21, CemeterySelect=22, SpecializationMaster=23, GlyphMaster=24, QueueScenario=25, GarrisonArchitect=26, GarrisonMissionNpc=27, ShipmentCrafter=28, GarrisonTradeskillNpc=29, GarrisonRecruitment=30, AdventureMap=31, GarrisonTalent=32, ContributionCollector=33, Transmogrify=34, AzeriteRespec=35, IslandsMissionNpc=36, UIItemInteraction=37, WorldMap=38, Soulbind=39, ChromieTimeNpc=40, CovenantPreviewNpc=41, RuneforgeLegendaryCrafting=42, NewPlayerGuide=43, RuneforgeLegendaryUpgrade=44, CovenantRenownNpc=45, BlackMarketAuctionHouse=46, PerksProgramVendor=47, ProfessionsCraftingOrder=48, ProfessionsOpen=49, ProfessionsCustomerOrder=50, TraitSystem=51, BarbersChoice=52, MajorFactionRenown=53, PersonalTabardVendor=54, ForgeMaster=55, CharacterBanker=56, AccountBanker=57, ProfessionRespec=58, RenameNeighborhood=59, HousingCreateGuildNeighborhood=60, HousingGetNeighborhoodCharter=61, GuildRename=62, HousingOpenCharterConfirmation=63, ItemUpgrade=64, HouseFinder=65, TieredEntrance=66, PetUntrainer=67, TransmogOptIn=68, TransmogOptOut=69, RewardsShop=70

### `GossipNpcOptionDisplayFlags` (Enumeration)
- Valeurs : ForceInteractionOnSingleChoice=1

### `GossipOptionRecFlags` (Enumeration)
- Valeurs : QuestLabelPrepend=1, HideOptionIDFromClient=2, PlayMovieLabelPrepend=4

### `GroupBuffItemFlags` (Enumeration)
- Valeurs : HideByDefault=1

### `GroupBuffUIConstants` (Constants)
- Constantes : 

### `GroupBuffVisualAlertInfo` (Structure)
- Champs : spellID: number; visualValue: VisualAlertType

### `GuildErrorType` (Enumeration)
- Valeurs : Success=0, UnknownError=1, AlreadyInGuild=2, TargetAlreadyInGuild=3, InvitedToGuild=4, TargetInvitedToGuild=5, NameInvalid=6, NameAlreadyExists=7, NoPermisson=8, NotInGuild=9, TargetNotInGuild=10, PlayerNotFound=11, WrongFaction=12, TargetTooHigh=13, TargetTooLow=14, TooManyRanks=15, TooFewRanks=16, RanksLocked=17, RankInUse=18, Ignored=19, Busy=20, TargetLevelTooLow=21, TargetLevelTooHigh=22, TooManyMembers=23, InvalidBankTab=24, WithdrawLimit=25, NotEnoughMoney=26, TeamNotFound=27, BankTabFull=28, BadItem=29, TeamsLocked=30, TooMuchMoney=31, WrongBankTab=32, TooManyCreate=33, RankRequiresAuthenticator=34, BankTabLocked=35, TrialAccount=36, VeteranAccount=37, UndeletableDueToLevel=38, LockedForMove=39, GuildRepTooLow=40, CantInviteSelf=41, HasRestriction=42, BankNotFound=43, NewLeaderWrongFaction=44, GuildBankNotAvailable=45, NewLeaderWrongRealm=46, DeleteNoAppropriateLeader=47, RealmMismatch=48, InCooldown=49, ReservationExpired=50, HousingEvictError=51, Throttled=52, BankSelfFound=53, InviteBadSuperDistrict=54

### `GuildTabardInfo` (Structure)
- Champs : backgroundColor: colorRGB; borderColor: colorRGB; emblemColor: colorRGB; emblemFileID: number; emblemStyle: number

