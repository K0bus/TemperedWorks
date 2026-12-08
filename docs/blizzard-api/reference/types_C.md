---
title: Ref API - Types C
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `CAAConstants` (Constants)
- Constantes : 

### `CalendarCommandType` (Enumeration)
- Valeurs : Create=0, Invite=1, Rsvp=2, RemoveInvite=3, RemoveEvent=4, Status=5, ModeratorStatus=6, GetCalendar=7, GetEvent=8, UpdateEvent=9, Complain=10, Notes=11

### `CalendarErrorType` (Enumeration)
- Valeurs : Success=0, CommunityEventsExceeded=1, EventsExceeded=2, SelfInvitesExceeded=3, OtherInvitesExceeded=4, NoPermission=5, EventInvalid=6, NotInvited=7, UnknownError=8, NotInGuild=9, NotInCommunity=10, TargetAlreadyInvited=11, NameNotFound=12, WrongFaction=13, Ignored=14, InvitesExceeded=15, InvalidMaxSize=16, InvalidDate=17, InvalidTime=18, NoInvites=19, NeedsTitle=20, EventPassed=21, EventLocked=22, DeleteCreatorFailed=23, DataAlreadySet=24, CalendarDisabled=25, RestrictedAccount=26, ArenaEventsExceeded=27, RestrictedLevel=28, Squelched=29, NoInvite=30, ComplaintDisabled=31, ComplaintSelf=32, ComplaintSameGuild=33, ComplaintGm=34, ComplaintLimit=35, ComplaintNotFound=36, EventWrongServer=37, NoCommunityInvites=38, InvalidSignup=39, NoModerator=40, ModeratorRestricted=41, InvalidNotes=42, InvalidTitle=43, InvalidDescription=44, InvalidClub=45, CreatorNotFound=46, EventThrottled=47, InviteThrottled=48, Internal=49, ComplaintAdded=50

### `CalendarEventBits` (Enumeration)
- Valeurs : Player=1, GuildDeprecated=2, System=4, Holiday=8, Locked=16, AutoApprove=32, CommunityAnnouncement=64, RaidLockout=128, ArenaDeprecated=256, RaidResetDeprecated=512, CommunitySignup=1024, GuildSignup=2048, CommunityWide=3136, PlayerCreated=3395, CantComplain=3788

### `CalendarEventRepeatOptions` (Enumeration)
- Valeurs : Never=0, Weekly=1, Biweekly=2, Monthly=3

### `CalendarEventType` (Enumeration)
- Valeurs : Raid=0, Dungeon=1, PvP=2, Meeting=3, Other=4, HeroicDeprecated=5

### `CalendarFilterFlags` (Enumeration)
- Valeurs : WeeklyHoliday=1, Darkmoon=2, Battleground=4, RaidLockout=8, RaidReset=16

### `CalendarGetEventType` (Enumeration)
- Valeurs : Get=0, Add=1, Copy=2

### `CalendarGetEventTypeConstants` (Constants)
- Constantes : 

### `CalendarHolidayFilterType` (Enumeration)
- Valeurs : Weekly=0, Darkmoon=1, Battleground=2

### `CalendarInviteBits` (Enumeration)
- Valeurs : None=0, PendingInvite=1, Moderator=2, Creator=4, Signup=8

### `CalendarInviteSortType` (Enumeration)
- Valeurs : Name=0, Level=1, Class=2, Status=3, Party=4, Notes=5

### `CalendarInviteType` (Enumeration)
- Valeurs : Normal=0, Signup=1

### `CalendarModeratorStatus` (Enumeration)
- Valeurs : None=0, Moderator=1, Creator=2

### `CalendarStatus` (Enumeration)
- Valeurs : Invited=0, Available=1, Declined=2, Confirmed=3, Out=4, Standby=5, Signedup=6, NotSignedup=7, Tentative=8

### `CalendarTexturesType` (Enumeration)
- Valeurs : Dungeons=0, Raid=1

### `CalendarTime` (Structure)
- Champs : monthDay: luaIndex; month: luaIndex; weekday: luaIndex; year: number; hour: number; minute: number

### `CalendarType` (Enumeration)
- Valeurs : Player=0, Community=1, RaidLockout=2, RaidResetDeprecated=3, Holiday=4, HolidayWeekly=5, HolidayDarkmoon=6, HolidayBattleground=7

### `CalendarWebActionType` (Enumeration)
- Valeurs : Accept=0, Decline=1, Remove=2, ReportSpam=3, Signup=4, Tentative=5, TentativeSignup=6

### `Callings` (Constants)
- Constantes : 

### `CallingStates` (Enumeration)
- Valeurs : QuestOffer=0, QuestActive=1, QuestCompleted=2

### `CameraModeAspectRatio` (Enumeration)
- Valeurs : Default=0, LegacyLetterbox=1, HighDefinition_16_X_9=2, Cinemascope_2_Dot_4_X_1=3

### `CanRedeemTokenForBalanceResult` (Enumeration)
- Valeurs : Ok=0, FailureCap=1

### `CatalogShopVirtualCurrencyConstants` (Constants)
- Constantes : 

### `Causeofdeath` (Enumeration)
- Valeurs : None=0, PlayerPvP=1, PlayerDuel=2, Creature=3, Falling=4, Drowning=5, Fatigue=6, Slime=7, Lava=8, Fire=9

### `CauseofdeathFlags` (Enumeration)
- Valeurs : NoneNeeded=0, PlayerNameNeeded=1, CreatureNameNeeded=2, ZoneNameNeeded=4

### `ChallengeModeHistoryFlags` (Enumeration)
- Valeurs : None=0, ConfirmedLeaver=1

### `ChallengeModeHistoryResult` (Enumeration)
- Valeurs : Successful=0, Leaver=1

### `ChallengeModeHistoryStatus` (Enumeration)
- Valeurs : Normal=0, Leaver=1

### `ChannelPlayerFlags` (Enumeration)
- Valeurs : ChannelPlayerNone=0, ChannelPlayerOwner=1, ChannelPlayerModerator=2, ChannelPlayerTextAllow=4, ChannelPlayerHidden=8

### `CharacterAlternateFormData` (Structure)
- Champs : raceID: number; name: cstring; fileName: cstring; createScreenIconAtlas: textureAtlas

### `CharacterProperties` (Structure)
- Role : Unicode property values for the first code point in a string.
- Champs : codePoint: number; isAlphabetic: bool; isDigit: bool; isWhitespace: bool; generalCategory: string; scriptCode: string; blockCode: string

### `CharacterServiceInfoFlag` (Enumeration)
- Valeurs : RestrictToRecommendedSpecs=1, AllowMaxLevelBoost=2

### `CharCreateAnimTurnType` (Enumeration)
- Valeurs : Normal=0, Torso=1

### `CharCustomizationCategory` (Structure)
- Champs : id: number; orderIndex: number; name: cstring; icon: textureAtlas; selectedIcon: textureAtlas; undressModel: bool; subcategory: bool; cameraZoomLevel: number; cameraDistanceOffset: number; spellShapeshiftFormID: number?; chrModelID: number?; options: table<CharCustomizationOption>; hasNewChoices: bool; needsNativeFormCategory: bool

### `CharCustomizationChoice` (Structure)
- Champs : id: number; name: cstring; ineligibleChoice: bool; isNew: bool; swatchColor1: colorRGB?; swatchColor2: colorRGB?; soundKit: number?; isLocked: bool; lockedText: string?

### `CharCustomizationConstants` (Constants)
- Constantes : 

### `CharCustomizationOption` (Structure)
- Champs : id: number; name: cstring; orderIndex: number; optionType: ChrCustomizationOptionType; choices: table<CharCustomizationChoice>; currentChoiceIndex: luaIndex?; hasNewChoices: bool; isSound: bool

### `CharCustomizationType` (Enumeration)
- Valeurs : Skin=0, Face=1, Hair=2, HairColor=3, FacialHair=4, CustomOptionTattoo=5, CustomOptionHorn=6, CustomOptionFacewear=7, CustomOptionTattooColor=8

### `CharSectionCondition` (Enumeration)
- Valeurs : AlliedRace=0, HeritageArmor=1, ConditionalAppeareance=2, RaceClassCombo=3

### `ChatChannelInfo` (Structure)
- Champs : name: cstring; shortcut: cstring; localID: number; instanceID: number; zoneChannelID: number; channelType: PermanentChatChannelType

### `ChatChannelRuleset` (Enumeration)
- Valeurs : None=0, Mentor=1, Disabled=2, ChromieTimeCataclysm=3, ChromieTimeBuringCrusade=4, ChromieTimeWrath=5, ChromieTimeMists=6, ChromieTimeWoD=7, ChromieTimeLegion=8

### `ChatChannelType` (Enumeration)
- Valeurs : None=0, Custom=1, PrivateParty=2, PublicParty=3, Communities=4, DiscordParty=5, DiscordGuild=6, DiscordSolo=7

### `ChatFrameConstants` (Constants)
- Constantes : 

### `ChatToxityFilterOptOut` (Enumeration)
- Valeurs : FilterAll=0, ExcludeFilterFriend=1, ExcludeFilterGuild=2, ExcludeFilterAll=4294967295

### `ChatWhisperTargetStatus` (Enumeration)
- Valeurs : CanWhisper=0, CanWhisperGuild=1, Offline=2, WrongFaction=3

### `ChrCustomizationCategoryFlag` (Enumeration)
- Valeurs : UndressModel=1, Subcategory=2

### `ChrCustomizationOptionType` (Enumeration)
- Valeurs : Dropdown=0, Checkbox=1, Slider=2

### `ChrModelFeatureFlags` (Enumeration)
- Valeurs : None=0, Summons=1, Forms=2, Identity=4, Deprecated0=8, Mounts=16, HunterPets=32, Players=64

### `ChrSpecializationFlags` (Enumeration)
- Valeurs : IsCaster=1, IsRanged=2, IsMelee=4, ChallengeModeSpiritAsHit=8, SheatheInvertedForDualWield=16, OverrideSpec=32, RecommendedSpec=64, DisabledForTesting=128, AllowedSpecForBoost=256

### `CinematicType` (Enumeration)
- Valeurs : GlueMovie=0, GameMovie=1, GameClientScene=2, GameCinematicSequence=3

### `ClickBindingInfo` (Structure)
- Champs : type: ClickBindingType; actionID: number; button: cstring; modifiers: number

### `ClickBindingInteraction` (Enumeration)
- Valeurs : Target=1, OpenContextMenu=2

### `ClickBindingType` (Enumeration)
- Valeurs : None=0, Spell=1, Macro=2, Interaction=3, PetAction=4

### `ClientPlatformType` (Enumeration)
- Valeurs : Windows=0, Macintosh=1

### `ClientSettingsConfigFlag` (Enumeration)
- Valeurs : ClientSettingsConfigDebug=1, ClientSettingsConfigInternal=2, ClientSettingsConfigPerf=4, ClientSettingsConfigGm=8, ClientSettingsConfigTest=16, ClientSettingsConfigTestRetail=32, ClientSettingsConfigBeta=64, ClientSettingsConfigBetaRetail=128, ClientSettingsConfigRetail=256

### `ClubRoleIdentifier` (Enumeration)
- Valeurs : Owner=1, Leader=2, Moderator=3, Member=4

### `CollationStrength` (Enumeration)
- Valeurs : Primary=0, Secondary=1, Tertiary=2, Quaternary=3, Identical=4

### `ColorOverride` (Enumeration)
- Valeurs : ItemQualityPoor=0, ItemQualityCommon=1, ItemQualityUncommon=2, ItemQualityRare=3, ItemQualityEpic=4, ItemQualityLegendary=5, ItemQualityArtifact=6, ItemQualityAccount=7

### `CombatAudioAlertCastState` (Enumeration)
- Valeurs : Off=0, OnCastStart=1, OnCastEnd=2

### `CombatAudioAlertCategory` (Enumeration)
- Valeurs : General=0, PlayerHealth=1, TargetHealth=2, PlayerCast=3, TargetCast=4, PlayerResource1=5, PlayerResource2=6, PartyHealth=7, PlayerDebuffs=8, PlayerHealthPulse=9

### `CombatAudioAlertDebuffSelfAlertValues` (Enumeration)
- Valeurs : Off=0, DispelType=1

### `CombatAudioAlertPartyPercentValues` (Enumeration)
- Valeurs : Off=0, Under100Percent=1, Under90Percent=2, Under80Percent=3, Under70Percent=4, Under60Percent=5, Under50Percent=6, Under40Percent=7, Under30Percent=8, Under20Percent=9, Under10Percent=10

### `CombatAudioAlertPercentValues` (Enumeration)
- Valeurs : Off=0, Every10Percent=1, Every20Percent=2, Every30Percent=3, Every40Percent=4, Every50Percent=5

### `CombatAudioAlertPlayerCastFormatValues` (Enumeration)
- Valeurs : CastingSpellname=0, CastSpellname=1, Casting=2, Cast=3, Spellname=4

### `CombatAudioAlertPlayerDebuffFormatValues` (Enumeration)
- Valeurs : Full=0, NoSpellname=1

### `CombatAudioAlertPlayerHealthFormatValues` (Enumeration)
- Valeurs : HealthFull=0, HealthNoPercent=1, HealthNoPercentDiv10=2, NoHealthFull=3, NoHealthNoPercent=4, NoHealthNoPercentDiv10=5

### `CombatAudioAlertPlayerResourceFormatValues` (Enumeration)
- Valeurs : ResourceFull=0, ResourceNoPercent=1, ResourceNoPercentDiv10=2, NoResourceFull=3, NoResourceNoPercent=4, NoResourceNoPercentDiv10=5

### `CombatAudioAlertPulsePercentValues` (Enumeration)
- Valeurs : Off=0, Under90Percent=1, Under80Percent=2, Under70Percent=3, Under60Percent=4, Under50Percent=5, Under40Percent=6, Under30Percent=7, Under20Percent=8, Under10Percent=9

### `CombatAudioAlertSayIfTargetedType` (Enumeration)
- Valeurs : None=0, Aggro=1, Targeted=2, TargetedBy=3

### `CombatAudioAlertSpecSetting` (Enumeration)
- Valeurs : Resource1Percent=0, Resource1Format=1, Resource1Voice=2, Resource1Volume=3, Resource2Percent=4, Resource2Format=5, Resource2Voice=6, Resource2Volume=7, SayIfTargeted=8

### `CombatAudioAlertTargetCastFormatValues` (Enumeration)
- Valeurs : TargetCastingSpellname=0, TargetCastSpellname=1, CastingSpellname=2, CastSpellname=3, Casting=4, Cast=5, Spellname=6

### `CombatAudioAlertTargetDeathBehavior` (Enumeration)
- Valeurs : Default=0, SayTargetDead=1

### `CombatAudioAlertTargetHealthFormatValues` (Enumeration)
- Valeurs : NoHealthFull=0, NoHealthNoPercent=1, NoHealthNoPercentDiv10=2, HealthFull=3, HealthNoPercent=4, HealthNoPercentDiv10=5, TargetFull=6, TargetNoPercent=7, TargetNoPercentDiv10=8

### `CombatAudioAlertThrottle` (Enumeration)
- Valeurs : Sample=0, PlayerHealth=1, TargetHealth=2, PlayerCast=3, TargetCast=4, PlayerResource1=5, PlayerResource2=6, PlayerHealthSamePercent=7, TargetHealthSamePercent=8, PlayerResource1SamePercent=9, PlayerResource2SamePercent=10

### `CombatAudioAlertType` (Enumeration)
- Valeurs : Health=0, Cast=1

### `CombatAudioAlertUnit` (Enumeration)
- Valeurs : Player=0, Target=1

### `CombatLogEventInfo` (Structure)

### `CombatLogMessageLimits` (Constants)
- Constantes : 

### `CombatLogMessageOrder` (Enumeration)
- Valeurs : Newest=0, Oldest=1

### `CombatLogObject` (Enumeration)
- Valeurs : Empty=0, AffiliationMine=1, AffiliationParty=2, AffiliationRaid=4, AffiliationOutsider=8, ReactionFriendly=16, ReactionNeutral=32, ReactionHostile=64, ControlPlayer=256, ControlNpc=512, TypePlayer=1024, TypeNpc=2048, TypePet=4096, TypeGuardian=8192, TypeObject=16384, Target=65536, Focus=131072, Maintank=262144, Mainassist=524288, None=2147483648

### `CombatLogObjectMasks` (Constants)
- Constantes : 

### `CombatLogObjectTarget` (Enumeration)
- Valeurs : Raidtarget1=1, Raidtarget2=2, Raidtarget3=4, Raidtarget4=8, Raidtarget5=16, Raidtarget6=32, Raidtarget7=64, Raidtarget8=128, RaidNone=2147483648

### `CombatLogObjectTargetMasks` (Constants)
- Constantes : 

### `CombatTextEventInfo` (Structure)

### `CombinedQuestLogStatus` (Enumeration)
- Valeurs : Available=0, Complete=1, CompleteDaily=2, CompleteWeekly=3, CompleteMonthly=4, CompleteYearly=5, CompleteGameReset=6, Reset=7

### `CombinedQuestStatus` (Enumeration)
- Valeurs : Invalid=0, Completed=1, NotCompleted=2

### `CompanionConfigSlotTypes` (Enumeration)
- Valeurs : Role=0, Utility=1, Combat=2, Flavor=3

### `ConfigurationWarning` (Enumeration)
- Valeurs : ShaderModelWillBeOutdated=0, ShaderModelIsOutdated=1, ConsoleDeviceSseOutdated=2, DriverBlocklisted=3, DriverOutOfDate=4, DeviceBlocklisted=5, GraphicsApiWillBeOutdated=6, OsBitsWillBeOutdated=7

### `ConfirmationPromptUIType` (Enumeration)
- Valeurs : StaticText=0, BonusRoll=1, SimpleWarning=2, StaticTextAlert=3, SimpleWarningAlert=4

### `ContentTrackingConsts` (Constants)
- Constantes : 

### `ContentTrackingError` (Enumeration)
- Valeurs : Untrackable=0, MaxTracked=1, AlreadyTracked=2

### `ContentTrackingMapInfo` (Structure)
- Champs : x: number; y: number; trackableType: ContentTrackingType; trackableID: number; targetType: ContentTrackingTargetType; targetID: number; waypointText: string

### `ContentTrackingResult` (Enumeration)
- Valeurs : Success=0, DataPending=1, Failure=2

### `ContentTrackingStopType` (Enumeration)
- Valeurs : Invalidated=0, Collected=1, Manual=2

### `ContentTrackingTargetType` (Enumeration)
- Valeurs : JournalEncounter=0, Vendor=1, Achievement=2, Profession=3, Quest=4

### `ContentTrackingType` (Enumeration)
- Valeurs : Appearance=0, Mount=1, Achievement=2, Decor=3

### `ContributionAppearanceFlags` (Enumeration)
- Valeurs : TooltipUseTimeRemaining=0

### `ContributionState` (Enumeration)
- Valeurs : None=0, Building=1, Active=2, UnderAttack=3, Destroyed=4

### `CooldownFrameDefaults` (Constants)
- Constantes : 

### `CooldownSetLinkedSpellFlags` (Enumeration)
- Valeurs : UseAsTooltip=1

### `CooldownSetSpellFlags` (Enumeration)
- Valeurs : HideAura=1, HideByDefault=2, SelectHighestLevelLinkedSpell=4

### `CooldownViewerAddAlertStatus` (Enumeration)
- Valeurs : Success=0, InvalidAlertType=1, InvalidEventType=2, DuplicateAlert=3

### `CooldownViewerAlertEventType` (Enumeration)
- Valeurs : Available=1, PandemicTime=2, OnCooldown=3, ChargeGained=4, OnAuraApplied=5, OnAuraRemoved=6

### `CooldownViewerAlertType` (Enumeration)
- Valeurs : Sound=1, Visual=2

### `CooldownViewerBarContent` (Enumeration)
- Valeurs : IconAndName=0, IconOnly=1, NameOnly=2

### `CooldownViewerCategory` (Enumeration)
- Valeurs : Essential=0, Utility=1, TrackedBuff=2, TrackedBar=3, GroupBuff=4, SpecAgnosticEssential=5, SpecAgnosticTracked=6, EquipSlotEssential=7, EquipSlotTracked=8

### `CooldownViewerIconDirection` (Enumeration)
- Valeurs : Left=0, Right=1

### `CooldownViewerOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `CooldownViewerSound` (Enumeration)
- Valeurs : TextToSpeech=0, AnimalsCat=1, AnimalsChicken=2, AnimalsCow=3, AnimalsGnoll=4, AnimalsGoat=5, AnimalsLion=6, AnimalsPanther=7, AnimalsRattlesnake=8, AnimalsSheep=9, AnimalsWolf=10, DevicesBoatHorn=11, DevicesAirHorn=12, DevicesBikeHorn=13, DevicesCashRegister=14, DevicesJackpotBell=15, DevicesJackpotCoins=16, DevicesJackpotFail=17, DevicesRotaryPhoneDial=18, DevicesRotaryPhoneRing=19, DevicesStovePipe=20, DevicesTrashcanLid=21, ImpactsAnvilStrike=22, ImpactsBubbleSmash=23, ImpactsLowThud=24, ImpactsMetalClanks=25, ImpactsMetalRattle=26, ImpactsMetalScrape=27, ImpactsMetalWarble=28, ImpactsPopClick=29, ImpactsStrangeClang=30, ImpactsSwordScrape=31, InstrumentsBellRing=32, InstrumentsBellTrill=33, InstrumentsBrass=34, InstrumentsChimeAscending=35, InstrumentsGuitarChug=36, InstrumentsGuitarPinch=37, InstrumentsPitchPipeDistressed=38, InstrumentsPitchPipeNote=39, InstrumentsSynthBig=40, InstrumentsSynthBuzz=41, InstrumentsSynthHigh=42, InstrumentsWarhorn=43, War2AbstractWhoosh=44, War2Choir=45, War2Construction=46, War2MagicChimes=47, War2PigSqueal=48, War2Saws=49, War2Seal=50, War2Slow=51, War2Smith=52, War2SynthStinger=53, War2TrumpetRally=54, War2ZippyMagic=55, War3Bell=56, War3CrunchyBell=57, War3DrumSplash=58, War3Error=59, War3Fanfare=60, War3GateOpen=61, War3Gold=62, War3MagicShimmer=63, War3Ringout=64, War3Rooster=65, War3ShimmerBell=66, War3WolfHowl=67, ShortBellStrike=68, ShortBellTree=69, ShortBigPot=70, ShortBlades=71, ShortCoffeeMug=72, ShortCowBell=73, ShortFingerSnap=74, ShortGuitar=75, ShortKalimba=76, ShortMetalBladeDrop=77, ShortMetalBladeOnRod=78, ShortMetalImpact=79, ShortMiniWoodXylophone=80, ShortPaperCup=81, ShortSheetMetal=82, ShortStovePipe=83, ShortStovePipeBlade=84, ShortSwordShing=85, ShortSynthBleep=86, ShortSynthBlurp=87, ShortSynthError=88, ShortSynthHigh=89, ShortTriangle=90, ShortWaterDrop=91, ShortWineBottle=92, ShortWoodXylophone=93

### `CooldownViewerUIConstants` (Constants)
- Constantes : 

### `CooldownViewerVisibleSetting` (Enumeration)
- Valeurs : Always=0, InCombat=1, Hidden=2

### `CovenantAbilityType` (Enumeration)
- Valeurs : Class=0, Signature=1, Soulbind=2

### `CovenantSkill` (Enumeration)
- Valeurs : Kyrian=2730, Venthyr=2731, NightFae=2732, Necrolord=2733

### `CovenantType` (Enumeration)
- Valeurs : None=0, Kyrian=1, Venthyr=2, NightFae=3, Necrolord=4

### `CraftingCurrencyResultData` (Structure)
- Champs : currencyID: number = 0; quantity: number = 0; operationID: number = 0; firstCraftReward: bool = False; showCurrencyText: bool = True

### `CraftingItemResultData` (Structure)
- Champs : resourcesReturned: table<CraftingResourceReturnInfo>?; craftingQuality: number?; qualityProgress: number = 0; itemID: number = 0; itemGUID: WOWGUID; quantity: number = 0; hyperlink: string; isCrit: bool = False; critBonusSkill: number = 0; recraftable: bool = False; bonusCraft: bool = False; multicraft: number = 0; operationID: number = 0; firstCraftReward: bool = False; isEnchant: bool = False; hasIngenuityProc: bool = False; concentrationCurrencyID: number = 0; concentrationSpent: number = 0; ingenuityRefund: number = 0

### `CraftingItemSlotModification` (Structure)
- Champs : dataSlotIndex: luaIndex; reagent: CraftingReagent

### `CraftingOperationBonusStatInfo` (Structure)
- Champs : bonusStatName: string; bonusStatValue: number; ratingDescription: string; ratingPct: number; bonusRatingPct: number

### `CraftingOperationInfo` (Structure)
- Champs : recipeID: number; baseDifficulty: number; bonusDifficulty: number; baseSkill: number; bonusSkill: number; isQualityCraft: bool; quality: number; craftingQuality: number; craftingQualityID: number; craftingDataID: number; lowerSkillThreshold: number; upperSkillTreshold: number; guaranteedCraftingQualityID: number; bonusStats: table<CraftingOperationBonusStatInfo>; concentrationCurrencyID: number; concentrationCost: number; ingenuityRefund: number

### `CraftingOrderBucketInfo` (Structure)
- Champs : itemID: number; spellID: number; skillLineAbilityID: number; tipAmountAvg: WOWMONEY; tipAmountMax: WOWMONEY; numAvailable: number

### `CraftingOrderClaimsRemainingInfo` (Structure)
- Champs : claimsRemaining: number = 0; secondsToRecharge: number?

### `CraftingOrderConsts` (Constants)
- Constantes : 

### `CraftingOrderCustomerCategory` (Structure)
- Champs : categoryName: string; categoryID: number; uiSortOrder: number; primaryCategorySortOrder: number?; secondaryCategorySortOrder: number?; type: CraftingOrderCustomerCategoryType

### `CraftingOrderCustomerCategoryFilters` (Structure)
- Champs : primaryCategoryID: number?; secondaryCategoryID: number?; tertiaryCategoryID: number?

### `CraftingOrderCustomerCategoryType` (Enumeration)
- Valeurs : Primary=0, Secondary=1, Tertiary=2

### `CraftingOrderCustomerOptionInfo` (Structure)
- Champs : skillLineAbilityID: number; professionID: number; skillUpSkillLineID: number; spellID: number; itemID: number; itemName: string; primaryCategoryID: number; iLvlMin: number; iLvlMax: number?; canUse: bool; bindOnPickup: bool; qualityIlvlBonuses: table<number>?; craftingQualityIDs: table<number>?; quality: ItemQuality?; slots: number?; level: number?; skill: number?; secondaryCategoryID: number?; tertiaryCategoryID: number?; expansionID: number?

### `CraftingOrderCustomerSearchParams` (Structure)
- Champs : categoryFilters: CraftingOrderCustomerCategoryFilters; searchText: string?; minLevel: number; maxLevel: number; uncollectedOnly: bool; usableOnly: bool; upgradesOnly: bool; currentExpansionOnly: bool; includePoor: bool; includeCommon: bool; includeUncommon: bool; includeRare: bool; includeEpic: bool; includeLegendary: bool; includeArtifact: bool; isFavoritesSearch: bool

### `CraftingOrderCustomerSearchResults` (Structure)
- Champs : options: table<CraftingOrderCustomerOptionInfo>; extraColumnType: AuctionHouseExtraColumn?

### `CraftingOrderDuration` (Enumeration)
- Valeurs : Short=0, Medium=1, Long=2

### `CraftingOrderFlags` (Enumeration)
- Valeurs : None=0, IsRecraft=1, HasNoneReagents=2, HasSomeReagents=4, HasAllReagents=8, IsFulfillable=16

### `CraftingOrderInfo` (Structure)
- Champs : orderID: BigUInteger; itemID: number; spellID: number; skillLineAbilityID: number; orderType: CraftingOrderType; orderState: CraftingOrderState; expirationTime: time_t; claimEndTime: time_t; minQuality: number; tipAmount: WOWMONEY; consortiumCut: WOWMONEY; isRecraft: bool; isFulfillable: bool; reagentState: CraftingOrderReagentsType; customerGuid: WOWGUID?; customerName: string?; crafterGuid: WOWGUID?; crafterName: string?; npcCustomerCreatureID: number?; customerNotes: string; reagents: table<CraftingOrderReagentInfo>; outputItemHyperlink: string?; outputItemGUID: WOWGUID?; recraftItemHyperlink: string?; npcOrderRewards: table<CraftingOrderRewardInfo>; npcCraftingOrderSetID: number; npcTreasureID: number

### `CraftingOrderItemFlags` (Enumeration)
- Valeurs : None=0, NpcProvided=1, HasEnchantmentData=2

### `CraftingOrderItemType` (Enumeration)
- Valeurs : Item=0, Recraft=1, CraftedResult=2, RemoveReagent=3, Deprecated=4, Currency=5

### `CraftingOrderMailInfo` (Structure)
- Champs : reason: RcoCloseReason; recipeName: string; commissionPaid: WOWMONEY?; crafterNote: string?; crafterGUID: WOWGUID?; crafterName: string?; customerGUID: WOWGUID?; customerName: string?

### `CraftingOrderPersonalOrdersInfo` (Structure)
- Champs : profession: Profession; numPersonalOrders: number; professionName: cstring

### `CraftingOrderReagentInfo` (Structure)
- Champs : reagentInfo: CraftingReagentInfo; slotIndex: luaIndex; source: CraftingOrderReagentSource; isBasicReagent: bool

### `CraftingOrderReagentSource` (Enumeration)
- Valeurs : Any=0, Customer=1, Crafter=2, None=3

### `CraftingOrderReagentsType` (Enumeration)
- Valeurs : All=0, Some=1, None=2

### `CraftingOrderRequestCallback` (CallbackType)

### `CraftingOrderRequestMyOrdersCallback` (CallbackType)

### `CraftingOrderResult` (Enumeration)
- Valeurs : Ok=0, Aborted=1, AlreadyClaimed=2, AlreadyCrafted=3, CannotBeOrdered=4, CannotCancel=5, CannotClaim=6, CannotClaimOwnOrder=7, CannotCraft=8, CannotCreate=9, CannotFulfill=10, CannotRecraft=11, CannotReject=12, CannotRelease=13, CrafterIsIgnored=14, DatabaseError=15, Expired=16, Locked=17, InvalidDuration=18, InvalidMinQuality=19, InvalidNotes=20, InvalidReagent=21, InvalidRealm=22, InvalidRecipe=23, InvalidRecraftItem=24, InvalidSort=25, InvalidTarget=26, InvalidType=27, MaxOrdersReached=28, MissingCraftingTable=29, MissingCurrency=30, MissingItem=31, MissingNpc=32, MissingOrder=33, MissingRecraftItem=34, NoAccountItems=35, NotClaimed=36, NotCrafted=37, NotInGuild=38, NotYetImplemented=39, OutOfPublicOrderCapacity=40, ServerIsNotAvailable=41, ThrottleViolation=42, TargetCannotCraft=43, TargetLocked=44, Timeout=45, TooManyCurrencies=46, TooManyItems=47, WrongVersion=48

### `CraftingOrderRewardInfo` (Structure)
- Champs : itemLink: string?; currencyType: number?; count: number

### `CraftingOrderSortInfo` (Structure)
- Champs : sortType: CraftingOrderSortType; reversed: bool

### `CraftingOrderSortType` (Enumeration)
- Valeurs : ItemName=0, AveTip=1, MaxTip=2, Quantity=3, Reagents=4, Tip=5, TimeRemaining=6, Status=7

### `CraftingOrderState` (Enumeration)
- Valeurs : None=0, Creating=1, Created=2, Claiming=3, Claimed=4, Rejecting=5, Rejected=6, Releasing=7, Crafting=8, Recrafting=9, Fulfilling=10, Fulfilled=11, Canceling=12, Canceled=13, Expiring=14, Expired=15

### `CraftingOrderType` (Enumeration)
- Valeurs : Public=0, Guild=1, Personal=2, Npc=3

### `CraftingQualityInfo` (Structure)
- Champs : quality: number; icon: textureAtlas; iconSmall: textureAtlas; iconInventory: textureAtlas; iconMixed: textureAtlas; iconAppear: textureAtlas; iconDissolve: textureAtlas; barFill: textureAtlas; barBackground: textureAtlas; barBackgroundCap: textureAtlas; barHighlight: textureAtlas; iconChat: textureAtlas; iconQuestObjective: textureAtlas

### `CraftingReagent` (Structure)
- Champs : itemID: number?; currencyID: number?

### `CraftingReagentInfo` (Structure)
- Champs : reagent: CraftingReagent; dataSlotIndex: luaIndex; quantity: number

### `CraftingReagentItemFlag` (Enumeration)
- Valeurs : TooltipShowsAsStatModifications=1

### `CraftingReagentSlotInfo` (Structure)
- Champs : mcrSlotID: number; requiredSkillRank: number; slotText: cstring?

### `CraftingReagentSlotSchematic` (Structure)
- Champs : reagents: table<CraftingReagent>; reagentType: CraftingReagentType; variableQuantities: table<CraftingVariableQuantities>; quantityRequired: number; slotInfo: CraftingReagentSlotInfo?; dataSlotType: TradeskillSlotDataType = Reagent; dataSlotIndex: luaIndex; slotIndex: luaIndex; orderSource: CraftingOrderReagentSource?; required: bool; hiddenInCraftingForm: bool

### `CraftingReagentType` (Enumeration)
- Valeurs : Modifying=0, Basic=1, Finishing=2, Automatic=3

### `CraftingRecipeOutputInfo` (Structure)
- Champs : icon: number; hyperlink: cstring?; itemID: number?

### `CraftingRecipeRequirement` (Structure)
- Champs : name: cstring; met: bool; type: RecipeRequirementType

### `CraftingRecipeSchematic` (Structure)
- Champs : recipeID: number; icon: number; quantityMin: number; quantityMax: number; name: cstring; recipeType: TradeskillRecipeType = Item; productQuality: number?; outputItemID: number?; reagentSlotSchematics: table<CraftingReagentSlotSchematic>; isRecraft: bool; hasCraftingOperationInfo: bool

### `CraftingRecipeSkillLineInfo` (Structure)
- Champs : professionSkillLineID: number; expansionSkillLineID: number

### `CraftingResourceReturnInfo` (Structure)
- Champs : reagent: CraftingReagent; quantity: number

### `CraftingTargetItem` (Structure)
- Champs : itemID: number; itemGUID: WOWGUID; hyperlink: string?; quantity: number

### `CraftingVariableQuantities` (Structure)
- Champs : reagent: CraftingReagent; quantity: number

### `CriteriaRequiredValue` (Structure)
- Champs : criteriaID: number; requiredValue: number

### `CriteriaRequirement` (Structure)
- Champs : completed: bool; requirementText: string

### `CurioRarity` (Enumeration)
- Valeurs : Common=1, Uncommon=2, Rare=3, Epic=4, EpicTier2=5

### `CurrencyConsts` (Constants)
- Constantes : 

### `CurrencyConversionResult` (Enumeration)
- Valeurs : NoConversion=0, Conversion=1, SkippedAccountCurrency=2

### `CurrencyCost` (Structure)
- Champs : currencyID: number; amount: number

### `CurrencyDestroyReason` (Enumeration)
- Valeurs : Cheat=0, Spell=1, VersionUpdate=2, QuestTurnin=3, Vendor=4, Trade=5, Capped=6, Garrison=7, DroppedToCorpse=8, BonusRoll=9, FactionConversion=10, FulfillCraftingOrder=11, Script=12, ConcentrationCast=13, AccountTransfer=14, HonorLoss=15, CraftingOrderReagent=16, AccountServerConversion=17

### `CurrencyFilterType` (Enumeration)
- Valeurs : None=0, DiscoveredOnly=1, DiscoveredAndAllAccountTransferable=2

### `CurrencyFlags` (Enumeration)
- Valeurs : CurrencyTradable=1, CurrencyAppearsInLootWindow=2, CurrencyComputedWeeklyMaximum=4, Currency_100_Scaler=8, CurrencyNoLowLevelDrop=16, CurrencyIgnoreMaxQtyOnLoad=32, CurrencyLogOnWorldChange=64, CurrencyTrackQuantity=128, CurrencyResetTrackedQuantity=256, CurrencyUpdateVersionIgnoreMax=512, CurrencySuppressChatMessageOnVersionChange=1024, CurrencySingleDropInLoot=2048, CurrencyHasWeeklyCatchup=4096, CurrencyDoNotCompressChat=8192, CurrencyDoNotLogAcquisitionToBi=16384, CurrencyNoRaidDrop=32768, CurrencyNotPersistent=65536, CurrencyDeprecated=131072, CurrencyDynamicMaximum=262144, CurrencySuppressChatMessages=524288, CurrencyDoNotToast=1048576, CurrencyDestroyExtraOnLoot=2097152, CurrencyDontShowTotalInTooltip=4194304, CurrencyDontCoalesceInLootWindow=8388608, CurrencyAccountWide=16777216, CurrencyAllowOverflowMailer=33554432, CurrencyHideAsReward=67108864, CurrencyHasWarmodeBonus=134217728, CurrencyIsAllianceOnly=268435456, CurrencyIsHordeOnly=536870912, CurrencyLimitWarmodeBonusOncePerTooltip=1073741824, CurrencyUsesLedgerBalance=2147483648

### `CurrencyFlagsB` (Enumeration)
- Valeurs : CurrencyBUseTotalEarnedForEarned=1, CurrencyBShowQuestXPGainInTooltip=2, CurrencyBNoNotificationMailOnOfflineProgress=4, CurrencyBBattlenetVirtualCurrency=8, FutureCurrencyFlag=16, CurrencyBDontDisplayIfZero=32, CurrencyBScaleMaxQuantityBySeasonWeeks=64, CurrencyBScaleMaxQuantityByWeeksSinceStart=128, CurrencyBForceMaxQuantityOnConversion=256, CurrencyBUnearnableBeforeMaxQuantityStart=512, CurrencyBAllowReductionByResourcefulness=1024, CurrencyBNoBonusXP=2048

### `CurrencyGainFlags` (Enumeration)
- Valeurs : None=0, BonusAward=1, DroppedFromDeath=2, FromAccountServer=4, Autotracking=8

### `CurrencyNameStyle` (Enumeration)
- Valeurs : Symbol=0, NarrowSymbol=1, Long=2, FormalSymbol=3, VariantSymbol=4

### `CurrencyParseResult` (Structure)
- Role : A parsed numeric amount and currency from a localized currency string.
- Champs : amount: number; currencyCode: string

### `CurrencyTokenCategoryFlags` (Enumeration)
- Valeurs : FlagSortLast=1, FlagPlayerItemAssignment=2, Hidden=4, Virtual=8, StartsCollapsed=16

### `CurrencyType` (Enumeration)
- Valeurs : Copper=0, Silver=1, Gold=2

### `CurrencyWeeksFromStartOption` (Enumeration)
- Valeurs : DebugLogging=1, IgnoreTimeBeforeStart=2

### `CursorFileInfo` (Structure)
- Champs : name: string; hasBaseBlp: bool

### `Cursormode` (Enumeration)
- Valeurs : NoCursor=0, PointCursor=1, CastCursor=2, BuyCursor=3, AttackCursor=4, InteractCursor=5, SpeakCursor=6, InspectCursor=7, PickupCursor=8, TaxiCursor=9, TrainerCursor=10, MineCursor=11, SkinCursor=12, GatherCursor=13, LockCursor=14, MailCursor=15, LootAllCursor=16, RepairCursor=17, RepairnpcCursor=18, ItemCursor=19, SkinHordeCursor=20, SkinAllianceCursor=21, InnkeeperCursor=22, CampaignQuestCursor=23, CampaignQuestTurninCursor=24, QuestCursor=25, QuestRepeatableCursor=26, QuestTurninCursor=27, QuestLegendaryCursor=28, QuestLegendaryTurninCursor=29, QuestImportantCursor=30, QuestImportantTurninCursor=31, QuestMetaCursor=32, QuestMetaTurninCursor=33, QuestRecurringCursor=34, QuestRecurringTurninCursor=35, VehicleCursor=36, MapPinCursor=37, PingCursor=38, EnchantCursor=39, StablemasterCursor=40, PaletteCursor=41, BroomCursor=42, HoldingHandCursor=43, GrabbingHandCursor=44, UIMoveCursor=45, UIResizeCursor=46, GamepadInteractCursor=47, PointErrorCursor=48, CastErrorCursor=49, BuyErrorCursor=50, AttackErrorCursor=51, InteractErrorCursor=52, SpeakErrorCursor=53, InspectErrorCursor=54, PickupErrorCursor=55, TaxiErrorCursor=56, TrainerErrorCursor=57, MineErrorCursor=58, SkinErrorCursor=59, GatherErrorCursor=60, LockErrorCursor=61, MailErrorCursor=62, LootAllErrorCursor=63, RepairErrorCursor=64, RepairnpcErrorCursor=65, ItemErrorCursor=66, SkinHordeErrorCursor=67, SkinAllianceErrorCursor=68, InnkeeperErrorCursor=69, CampaignQuestErrorCursor=70, CampaignQuestTurninErrorCursor=71, QuestErrorCursor=72, QuestRepeatableErrorCursor=73, QuestTurninErrorCursor=74, QuestLegendaryErrorCursor=75, QuestLegendaryTurninErrorCursor=76, QuestImportantErrorCursor=77, QuestImportantTurninErrorCursor=78, QuestMetaErrorCursor=79, QuestMetaTurninErrorCursor=80, QuestRecurringErrorCursor=81, QuestRecurringTurninErrorCursor=82, VehicleErrorCursor=83, MapPinErrorCursor=84, PingErrorCursor=85, EnchantErrorCursor=86, StablemasterErrorCursor=87, PaletteErrorCursor=88, BroomErrorCursor=89, HoldingHandErrorCursor=90, GrabbingHandErrorCursor=91, CustomCursor=92

### `CursorStyle` (Enumeration)
- Valeurs : Mouse=0, Crosshair=1

### `CustomAuraButtonDispelTypeStealableFilter` (Enumeration)
- Valeurs : Stealable=0, NotStealable=1

### `CustomAuraButtonDispelTypeTextureStyle` (Enumeration)
- Valeurs : Border=0, BorderWithIcon=1, Icon=2, PreserveAsset=3, CustomAsset=4

### `CustomAuraButtonUpdateMode` (Enumeration)
- Valeurs : Assignment=0, Update=1

