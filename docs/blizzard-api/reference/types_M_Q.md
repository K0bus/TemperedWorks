---
title: Ref API - Types M-Q
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `MacroConsts` (Constants)
- Constantes : 

### `MajorFactionFeatureAbility` (Enumeration)
- Valeurs : Generic=0, Fishing=1, Hunts=2

### `MajorFactionsConsts` (Constants)
- Constantes : 

### `MajorFactionType` (Enumeration)
- Valeurs : None=0, DragonscaleExpedition=1, MaruukCentaur=2, IskaaraTuskarr=3, ValdrakkenAccord=4

### `MapCanvasPosition` (Enumeration)
- Valeurs : None=0, BottomLeft=1, BottomRight=2, TopLeft=3, TopRight=4

### `MapIconUIWidgetSetType` (Enumeration)
- Valeurs : Tooltip=0, BehindIcon=1, AdventureMapDetails=2

### `MapobjEventTypes` (Enumeration)
- Valeurs : PlayAnim=0, SetAnimSpeed=1

### `MicroMenuOrder` (Enumeration)
- Valeurs : Default=0, Reverse=1

### `MicroMenuOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `MinimapTrackingFilter` (Enumeration)
- Valeurs : Unfiltered=0, Auctioneer=1, Banker=2, Battlemaster=4, TaxiNode=8, VenderFood=16, Innkeeper=32, Mailbox=64, TrainerProfession=128, VendorReagent=256, Repair=512, TrivialQuests=1024, Stablemaster=2048, Transmogrifier=4096, POI=8192, Target=16384, Focus=32768, QuestPOIs=65536, Digsites=131072, Barber=262144, ItemUpgrade=524288, VendorPoison=1048576, AccountCompletedQuests=2097152, AccountBanker=4194304, TrainerClass=8388608, VendorAmmo=16777216

### `ModelBlendOperation` (Enumeration)
- Valeurs : None=0, Anim=1

### `ModelLight` (Structure)
- Champs : omnidirectional: bool = False; point: vector3; ambientIntensity: number = 0; ambientColor: colorRGB?; diffuseIntensity: number = 0; diffuseColor: colorRGB?

### `ModelLightType` (Enumeration)
- Valeurs : Directional=0, Point=1

### `ModelSceneSetting` (Enumeration)
- Valeurs : AlignLightToOrbitDelta=1

### `ModelSceneType` (Enumeration)
- Valeurs : MountJournal=0, PetJournalCard=1, ShopCard=2, EncounterJournal=3, PetJournalLoadout=4, ArtifactTier2=5, ArtifactTier2ForgingScene=6, ArtifactTier2SlamEffect=7, CommentatorVictoryFanfare=8, ArtifactRelicTalentEffect=9, PvPWarModeOrb=10, PvPWarModeFire=11, PartyPose=12, AzeriteItemLevelUpToast=13, AzeritePowers=14, AzeriteRewardGlow=15, HeartOfAzeroth=16, WorldMapThreat=17, Soulbinds=18, JailersTowerAnimaGlow=19

### `MoneyFormattingConstants` (Constants)
- Constantes : 

### `MountDynamicFlightConsts` (Constants)
- Constantes : 

### `MountType` (Enumeration)
- Valeurs : Ground=0, Flying=1, Aquatic=2, Dragonriding=3, RideAlong=4

### `MountTypeFlag` (Enumeration)
- Valeurs : IsFlyingMount=1, IsAquaticMount=2, IsDragonRidingMount=4, IsRideAlongMount=8

### `MythicPlusAffixScoreInfo` (Structure)
- Role : Information about a specific M+ run
- Champs : name: string; score: number; level: number; durationSec: number; overTime: bool

### `MythicPlusLeaderboardPlayerResult` (Structure)
- Champs : playerGUID: WOWGUID; specID: number

### `MythicPlusLeaderboardResult` (Structure)
- Champs : completionTime: number; players: table<MythicPlusLeaderboardPlayerResult>

### `MythicPlusRatingLinkInfo` (Structure)
- Champs : mapChallengeModeID: number; level: number; completedInTime: number; dungeonScore: number; name: string

### `NamegenType` (Enumeration)
- Valeurs : CharacterName=0, Surname=1

### `NamePartType` (Enumeration)
- Valeurs : Firstname=0, Surname=1, Combined=2

### `NamePlateCastBarDisplay` (Enumeration)
- Valeurs : None=0, SpellName=1, SpellIcon=2, SpellTarget=3, HighlightImportantCasts=4, HighlightWhenCastTarget=5

### `NamePlateEnemyNpcAuraDisplay` (Enumeration)
- Valeurs : None=0, Buffs=1, Debuffs=2, CrowdControl=3

### `NamePlateEnemyPlayerAuraDisplay` (Enumeration)
- Valeurs : None=0, Buffs=1, Debuffs=2, LossOfControl=3

### `NamePlateFriendlyPlayerAuraDisplay` (Enumeration)
- Valeurs : None=0, Buffs=1, Debuffs=2, LossOfControl=3

### `NamePlateInfoDisplay` (Enumeration)
- Valeurs : None=0, CurrentHealthPercent=1, CurrentHealthValue=2, RarityIcon=3

### `NamePlateSimplifiedType` (Enumeration)
- Valeurs : None=0, Minion=1, MinusMob=2, FriendlyPlayer=3, FriendlyNpc=4

### `NamePlateSize` (Enumeration)
- Valeurs : Small=1, Medium=2, Large=3, ExtraLarge=4, Huge=5

### `NamePlateStackType` (Enumeration)
- Valeurs : None=0, Enemy=1, Friendly=2

### `NamePlateStyle` (Enumeration)
- Valeurs : Modern=0, Thin=1, Block=2, HealthFocus=3, CastFocus=4, Legacy=5, Classic=6

### `NamePlateThreatDisplay` (Enumeration)
- Valeurs : None=0, Progressive=1, Flash=2, HealthBarColor=3

### `NamePlateType` (Enumeration)
- Valeurs : Friendly=0, Enemy=1

### `NeighborhoodFlags` (Enumeration)
- Valeurs : None=0, PoolParent=1, OpenToPublic=2

### `NeighborhoodInfo` (Structure)
- Champs : neighborhoodType: NeighborhoodType; neighborhoodOwnerType: NeighborhoodOwnerType = None; neighborhoodName: string; neighborhoodGUID: WOWGUID; ownerGUID: WOWGUID; suggestionReason: HouseFinderSuggestionReason?; ownerName: string?; locationName: string?

### `NeighborhoodInitiativeChestResult` (Enumeration)
- Valeurs : NiSuccess=0, NiUnspecifiedFailure=1, NiNoHouseFound=2, NiNoRewards=3, NiThrottled=4, NiServiceDisabled=5

### `NeighborhoodInitiativeFlags` (Enumeration)
- Valeurs : Disabled=1, NoAbandon=2, NoRepeat=4

### `NeighborhoodInitiativeNeighborhoodTypes` (Enumeration)
- Valeurs : NiNeighborhoodTypeSingleton=0, NiNeighborhoodTypePool=1

### `NeighborhoodInitiativesCompletionStates` (Enumeration)
- Valeurs : NiCompletionStateNotCompleted=0, NiCompletionStatePlayerCompleted=1, NiCompletionStateSystemAbandoned=2

### `NeighborhoodInitiativeTaskType` (Enumeration)
- Valeurs : Single=0, RepeatableFinite=1, RepeatableInfinite=2

### `NeighborhoodInitiativeUpdateStatus` (Enumeration)
- Valeurs : Started=0, MilestoneCompleted=1, Completed=2, Failed=3

### `NeighborhoodInviteResult` (Enumeration)
- Valeurs : Success=0, DbError=1, RpcFailure=2, GenericFailure=3, Permission=4, Faction=5, PendingInvitation=6, InviteLimit=7, NotEnoughPlots=8, NotFound=9, TooManyRequests=10, AlreadyInNeighborhood=11

### `NeighborhoodMapFlags` (Enumeration)
- Valeurs : None=0, AlliancePurchasable=1, HordePurchasable=2, CanSystemGenerate=4

### `NeighborhoodPlotMapInfo` (Structure)
- Champs : mapPosition: vector2; plotDataID: number; plotID: number; ownerType: HousingPlotOwnerType = None; plotCost: number?; ownerName: string?

### `NeighborhoodRosterMemberInfo` (Structure)
- Champs : playerGUID: WOWGUID; residentName: string; residentType: ResidentType; isOnline: bool; plotID: number; subdivision: number?

### `NeighborhoodRosterMemberUpdateInfo` (Structure)
- Champs : playerGUID: WOWGUID; residentType: ResidentType; isOnline: bool

### `NewCharGear` (Enumeration)
- Valeurs : Start=0, Preview=1

### `NewCraftingOrderInfo` (Structure)
- Champs : skillLineAbilityID: number; orderType: CraftingOrderType; orderDuration: CraftingOrderDuration; tipAmount: WOWMONEY; customerNotes: string; reagentInfos: table<RegularReagentInfo>; craftingReagentItems: table<CraftingReagentInfo>; minCraftingQualityID: number?; orderTarget: string?; recraftItem: WOWGUID?

### `NodeOpFailureReason` (Enumeration)
- Valeurs : None=0, MissingEdgeConnection=1, RequiredForEdge=2, MissingRequiredEdge=3, HasMutuallyExclusiveEdge=4, NotEnoughSourcedCurrencySpent=5, NotEnoughCurrencySpent=6, NotEnoughGoldSpent=7, MissingAchievement=8, MissingQuest=9, WrongSpec=10, WrongSelection=11, MaxRank=12, DataError=13, NotEnoughSourcedCurrency=14, NotEnoughCurrency=15, NotEnoughGold=16, SameSelection=17, NodeNotFound=18, EntryNotFound=19, RequiredForCondition=20, WrongTreeID=21, LevelTooLow=22, TreeFlaggedNoRefund=23, NodeNeverPurchasable=24, AccountDataNoMatch=25, NotEnoughRanksInEntry=26

### `NormalizationForm` (Enumeration)
- Valeurs : Nfc=0, Nfd=1, Nfkc=2, Nfkd=3

### `NoRPEReason` (Enumeration)
- Valeurs : HasRPE=0, LowLevel=1, Timerunner=2, IneligibleMap=3, RecentlyActive=4, RecentlyBoosted=5, UpgradeInProgress=6, FactionOrRaceChange=7, BNetToken=8, PlayerLocked=9, RPEDisabled=10

### `NpcCraftingOrderSetFlags` (Enumeration)
- Valeurs : AllowMultiple=1, AllowDuplicate=2

### `NumberAbbreviationBreakpoint` (Structure)
- Champs : breakpoint: number; abbreviation: string; significandDivisor: number; fractionDivisor: number; abbreviationIsGlobal: bool = True

### `NumberStyle` (Enumeration)
- Valeurs : Decimal=0, Integer=1, Percent=2, Currency=3

### `NumericRuleFormatBreakpoint` (Structure)
- Champs : threshold: number; step: number?; rounding: NumericRuleFormatRounding = Nearest; min: number?; max: number?; format: string; components: table<NumericRuleFormatComponent>?

### `NumericRuleFormatComponent` (Structure)
- Champs : div: number?; mod: number?; step: number?; rounding: NumericRuleFormatRounding = Nearest

### `NumericRuleFormatRounding` (Enumeration)
- Valeurs : Nearest=0, Up=1, Down=2

### `OnUpdateMode` (Enumeration)
- Valeurs : Disabled=0, RunWhenVisible=1, RunWhenVisibleOnce=2, RunOnce=3, RunAlways=4

### `PartyCountdownConstants` (Constants)
- Constantes : 

### `PartyPoseFlags` (Enumeration)
- Valeurs : HideLeaveInstanceButton=1

### `PartyRequestJoinRelation` (Enumeration)
- Valeurs : None=0, Friend=1, Guild=2, Club=3, RecentAllies=4

### `PerksVendorCategoryType` (Enumeration)
- Valeurs : Transmog=1, Mount=2, Pet=3, Toy=5, Illusion=7, Transmogset=8, WarbandScene=9, Stipend=20, Activity=21, GmAdjustment=22, Achievement=23, RefundUnused=24

### `PermanentChatChannelType` (Enumeration)
- Valeurs : None=0, Zone=1, Communities=2, Custom=3

### `PersonalResourceDisplayVisibleSetting` (Enumeration)
- Valeurs : Always=0, InCombat=1, Hidden=2

### `PetActionbuttonType` (Enumeration)
- Valeurs : None=0, Spell=1, Slot1Obsolete=2, Slot2Obsolete=3, Slot3Obsolete=4, Slot4Obsolete=5, Mode=6, Orders=7, Slot1=8, Slot2=9, Slot3=10, Slot4=11, Slot5=12, Slot6=13, Slot7=14, Slot8=15, Slot9=16, Slot10=17, Slot11=18, Slot12=19, Slot13=20, Slot14=21, Slot15=22, Slot16=23, Slot17=24, Slot18=25, Max=26, VehicleAction=27

### `PetActionFeedback` (Enumeration)
- Valeurs : Success=0, Dead=1, InvalidTarget=2, FriendlyTarget=3, NoPath=4

### `PetBattleConsts` (Constants)
- Constantes : 

### `PetBattleQueueStatus` (Enumeration)
- Valeurs : None=0, Queued=1, QueuedUpdate=2, AlreadyQueued=3, JoinFailed=4, JoinFailedSlots=5, JoinFailedJournalLock=6, JoinFailedNeutral=7, MatchAccepted=8, MatchDeclined=9, MatchOpponentDeclined=10, ProposalTimedOut=11, Removed=12, RequeuedAfterInternalError=13, RequeuedAfterOpponentRemoved=14, Matchmaking=15, LostConnection=16, Shutdown=17, Suspended=18, Unsuspended=19, InBattle=20, NoBattlingHere=21

### `PetbattleSlot` (Enumeration)
- Valeurs : Slot_0=0, Slot_1=1, Slot_2=2

### `PetbattleState` (Enumeration)
- Valeurs : Created=0, WaitingPreBattle=1, RoundInProgress=2, WaitingForFrontPets=3, CreatedFailed=4, FinalRound=5, Finished=6

### `PetConsts_Camelot` (Constants)
- Constantes : 

### `PetMode` (Enumeration)
- Valeurs : Passive=0, Defensive=1, Aggressive=2, Assist=3

### `PetOrders` (Enumeration)
- Valeurs : Wait=0, Follow=1, Attack=2, Dismiss=3, MoveTo=4

### `PetOverride` (Enumeration)
- Valeurs : None=0, AICombatControl=1, AICombatPassive=2, OwnerMounted=4

### `Pettameresult` (Enumeration)
- Valeurs : Ok=0, Invalidcreature=1, Toomany=2, Creaturealreadyowned=3, Nottameable=4, Anothersummonactive=5, Unitscanttame=6, Nopetavailable=7, Internalerror=8, Toohighlevel=9, Dead=10, Notdead=11, Cantcontrolexotic=12, Invalidslot=13, EliteToohighlevel=14, Numresults=15

### `PhotoSharingStatus` (Enumeration)
- Valeurs : Disabled=0, NotConfigured=1, Configured=2, Expired=3, ParentalControl=4, TrialOrVeteran=5, AADCRestricted=6, Error=7, FailedToClear=8

### `PhotoSharingUploadStatus` (Enumeration)
- Valeurs : Disabled=0, Failed=1, Success=2, Locked=3, ListPagesApiCallFailed=4, ListPagesBadRequest=5, ListPagesUnauthorized=6, ListPagesForbidden=7, ListPagesNotFound=8, ListPagesTooManyRequests=9, ListPagesGenericFailure=10, ListPagesEmptyBoardID=11, ListPagesInvalidBookmark=12, CreatePageApiCallFailed=13, CreatePageBadRequest=14, CreatePageUnauthorized=15, CreatePageForbidden=16, CreatePageNotFound=17, CreatePageTooManyRequests=18, CreatePageGenericFailure=19, CreatePageNoBoardIDFound=20, CreatePostApiCallFailed=21, CreatePostBadRequest=22, CreatePostUnauthorized=23, CreatePostForbidden=24, CreatePostNotFound=25, CreatePostTooManyRequests=26, CreatePostGenericFailure=27, CreatePostNoIDFound=28, CreatePostThrottled=29

### `PingCooldownInfo` (Structure)
- Champs : startTimeMs: number; endTimeMs: number

### `PingMacroInfo` (Structure)
- Champs : type: PingSubjectType?; targetToken: cstring?; spellID: number?; itemID: number?

### `PingMode` (Enumeration)
- Valeurs : KeyDown=0, ClickDrag=1

### `PingResult` (Enumeration)
- Valeurs : Success=0, FailedGeneric=1, FailedSpamming=2, FailedDisabledByLeader=3, FailedDisabledBySettings=4, FailedOutOfPingArea=5, FailedSquelched=6, FailedUnspecified=7, FailedSilent=8

### `PingSetTargetState` (Enumeration)
- Valeurs : Ok=0, Failed=1, FailedSilent=2

### `PingSubjectType` (Enumeration)
- Valeurs : Attack=0, Warning=1, Assist=2, OnMyWay=3, AlertThreat=4, AlertNotThreat=5, ActionReady=6, ActionOnCooldown=7, ActionUnavailable=8, ActionNotReady=9

### `PingTargetOption` (Enumeration)
- Valeurs : All=0, Environment=1, Units=2

### `PingTargetType` (Enumeration)
- Valeurs : Unit=0, Point=1, Action=2

### `PingTextureType` (Enumeration)
- Valeurs : Center=0, Expand=1, Rotation=2

### `PingTypeFlags` (Enumeration)
- Valeurs : DefaultPing=1

### `PinUpdatedCallback` (CallbackType)

### `PlayerChoiceFlags` (Enumeration)
- Valeurs : InfiniteRange=1, HideWarboardHeader=2, KeepOpenAfterChoice=4, DoNotRefresh=8, ShowChoicesAsList=16, RequiresSelection=32, ShowChoicesAsGrid=64, HideAnswerArt=128, ShowChoicesAsColumns=256

### `PlayerChoiceLayout` (Enumeration)
- Valeurs : Default=0, Grid=1, List=2, Columns=3

### `PlayerChoiceResponseFlags` (Enumeration)
- Valeurs : None=0, ShowAnswerDisabled=1, ShowArtDesaturated=2, ShowOptionDisabled=4, InvertCondition=8, ShowAnswerDisabledWhenConditionFails=16, ConsolidateWidgets=32, CheckmarkOnlyButton=64, HideButton=128, ShowAnswerSelected=256

### `PlayerCompanionInfoFlags` (Enumeration)
- Valeurs : IgnoreSeasonInScenarios=1

### `PlayerCurrencyFlags` (Enumeration)
- Valeurs : Incremented=1, Loading=2

### `PlayerCurrencyFlagsDbFlags` (Enumeration)
- Valeurs : IgnoreMaxQtyOnload=1, Reuse1=2, InBackpack=4, UnusedInUI=8, Reuse2=16

### `PlayerDataElementAccountFlags` (Enumeration)
- Valeurs : Log=1

### `PlayerDataElementCharacterFlags` (Enumeration)
- Valeurs : Log=1

### `PlayerDataElementType` (Enumeration)
- Valeurs : Int=0, Float=1

### `PlayerInfoCharacterData` (Structure)
- Champs : name: cstring; fileName: cstring; alternateFormRaceData: CharacterAlternateFormData?; createScreenIconAtlas: textureAtlas; sex: UnitSex

### `PlayerInteractionType` (Enumeration)
- Valeurs : None=0, TradePartner=1, Item=2, Gossip=3, QuestGiver=4, Merchant=5, TaxiNode=6, Trainer=7, Banker=8, AlliedRaceDetailsGiver=9, GuildBanker=10, Registrar=11, Vendor=12, PetitionVendor=13, GuildTabardVendor=14, TalentMaster=15, SpecializationMaster=16, MailInfo=17, SpiritHealer=18, AreaSpiritHealer=19, Binder=20, Auctioneer=21, StableMaster=22, BattleMaster=23, Transmogrifier=24, LFGDungeon=25, VoidStorageBanker=26, BlackMarketAuctioneer=27, AdventureMap=28, WorldMap=29, GarrArchitect=30, GarrTradeskill=31, GarrMission=32, ShipmentCrafter=33, GarrRecruitment=34, GarrTalent=35, Trophy=36, PlayerChoice=37, ArtifactForge=38, ObliterumForge=39, ScrappingMachine=40, ContributionCollector=41, AzeriteRespec=42, IslandQueue=43, ItemInteraction=44, ChromieTime=45, CovenantPreview=46, AnimaDiversion=47, LegendaryCrafting=48, WeeklyRewards=49, Soulbind=50, CovenantSanctum=51, NewPlayerGuide=52, ItemUpgrade=53, AdventureJournal=54, Renown=55, AzeriteForge=56, PerksProgramVendor=57, ProfessionsCraftingOrder=58, Professions=59, ProfessionsCustomerOrder=60, TraitSystem=61, BarbersChoice=62, JailersTowerBuffs=63, MajorFactionRenown=64, PersonalTabardVendor=65, ForgeMaster=66, CharacterBanker=67, AccountBanker=68, ProfessionRespec=69, CornerstoneInteraction=70, RenameNeighborhood=71, HousingBulletinBoard=72, HousingPedestal=73, CreateGuildNeighborhood=74, NeighborhoodCharter=75, GuildRename=76, OpenNeighborhoodCharterConfirmation=77, OpenHouseFinder=78, TieredEntrance=79, PetUntrainer=80, RewardsShop=81

### `PlayerMentorshipApplicationResult` (Enumeration)
- Valeurs : Success=0, AlreadyMentor=1, Ineligible=2

### `PlayerMentorshipStatus` (Enumeration)
- Valeurs : None=0, Newcomer=1, Mentor=2

### `PluralType` (Enumeration)
- Valeurs : Cardinal=0, Ordinal=1

### `PowerType` (Enumeration)
- Valeurs : Mana=0, Rage=1, Focus=2, Energy=3, ComboPoints=4, Runes=5, RunicPower=6, SoulShards=7, LunarPower=8, HolyPower=9, Alternate=10, Maelstrom=11, Chi=12, Insanity=13, BurningEmbers=14, DemonicFury=15, ArcaneCharges=16, Fury=17, Pain=18, Essence=19, RuneBlood=20, RuneFrost=21, RuneUnholy=22, AlternateQuest=23, AlternateEncounter=24, AlternateMount=25, Balance=26, Happiness=27, ShadowOrbs=28, RuneChromatic=29

### `PowerTypeSign` (Enumeration)
- Valeurs : None=-1, Positive=0, Negative=1

### `PowerTypeSlot` (Enumeration)
- Valeurs : Slot_0=0, Slot_1=1, Slot_2=2, Slot_3=3, Slot_4=4, Slot_5=5, Slot_6=6, Slot_7=7, Slot_8=8, Slot_9=9

### `PremadeGroupFinderStyle` (Enumeration)
- Valeurs : Disabled=0, Mainline=1, Vanilla=2

### `PrivateAuraIconInfo` (Structure)
- Champs : iconAnchor: AnchorBinding; iconWidth: uiUnit; iconHeight: uiUnit; borderScale: uiUnit?

### `ProceduralSpawnInteractionMode` (Enumeration)
- Valeurs : None=0, Paint=1, Manipulate=2

### `ProceduralSpawnVolumeChunkFlags` (Enumeration)
- Valeurs : None=0, AllSubChunksSet=1

### `Profession` (Enumeration)
- Valeurs : FirstAid=0, Blacksmithing=1, Leatherworking=2, Alchemy=3, Herbalism=4, Cooking=5, Mining=6, Tailoring=7, Engineering=8, Enchanting=9, Fishing=10, Skinning=11, Jewelcrafting=12, Inscription=13, Archaeology=14

### `ProfessionActionType` (Enumeration)
- Valeurs : Craft=0, Gather=1

### `ProfessionConsts` (Constants)
- Constantes : 

### `ProfessionEffect` (Enumeration)
- Valeurs : Skill=0, StatInspiration=1, StatResourcefulness=2, StatFinesse=3, StatDeftness=4, StatPerception=5, StatCraftingSpeed=6, StatMulticraft=7, UnlockReagentSlot=8, ModInspiration=9, ModResourcefulness=10, ModFinesse=11, ModDeftness=12, ModPerception=13, ModCraftingSpeed=14, ModMulticraft=15, ModUnused_1=16, ModUnused_2=17, ModCraftExtraQuantity=18, ModGatherExtraQuantity=19, ModCraftCritSize=20, ModCraftReductionQuantity=21, DecreaseDifficulty=22, IncreaseDifficulty=23, ModSkillGain=24, AccumulateRanksByLabel=25, StatIngenuity=26, ModConcentration=27, Tokenizer=28, ModIngenuity=29, ConcentrationRefund=30

### `ProfessionInfo` (Structure)
- Champs : profession: Profession?; professionID: number; sourceCounter: number; professionName: cstring; expansionName: cstring; skillLevel: number; maxSkillLevel: number; skillModifier: number; isPrimaryProfession: bool; parentProfessionID: number?; parentProfessionName: cstring?

### `ProfessionRating` (Enumeration)
- Valeurs : Inspiration=0, Resourcefulness=1, Finesse=2, Deftness=3, Perception=4, CraftingSpeed=5, Multicraft=6, Ingenuity=7, Unused_2=8

### `ProfessionRatingType` (Enumeration)
- Valeurs : Craft=0, Gather=1

### `ProfessionsSpecPathState` (Enumeration)
- Valeurs : Locked=0, Progressing=1, Completed=2

### `ProfessionsSpecPerkState` (Enumeration)
- Valeurs : Unearned=0, Pending=1, Earned=2

### `ProfessionsSpecTabState` (Enumeration)
- Valeurs : Locked=0, Unlocked=1, Unlockable=2

### `ProfTabHighlight` (Structure)
- Champs : description: cstring

### `ProfTabInfo` (Structure)
- Champs : rootNodeID: number; name: cstring; description: cstring; rootIconID: number; highlights: table<ProfTabHighlight>

### `ProfTraitPerkNodeFlags` (Enumeration)
- Valeurs : UnlocksSubpath=1, IsMajorBonus=2

### `PurchaseResult` (Enumeration)
- Valeurs : Ok=0, ErrorRiskDenied=1, ErrorOrderFailed=2, ErrorClientTimeout=3, ErrorClientDeclined=4, ErrorFailedToCreatePurchaseRecord=5, ErrorFailedToGetPurchaseID=6, ErrorFailedToSaveMopAndRiskStatus=7, ErrorFailedToSaveMopAndRiskResponse=8, ErrorClientGone=9, ErrorFailedToSavePlaceOrderStatus=10, ErrorBattlepayTimeoutMopAndRisk=11, ErrorCurrencyInvalidInRegion=12, ErrorBattlepayTemporarilyUnavailable=13, ErrorBattlepayDisabled=14, ErrorServerRestarted=15, ErrorInvalidProduct=16, ErrorInvalidRegionGroupMask=17, ErrorProductInvalidInRegion=18, ErrorDistributionObjectNotFound=19, ErrorDistributionObjectAlreadyAssigned=20, ErrorRiskResponseMissingScore=21, ErrorMopAndRiskAmqpRpcFailed=22, ErrorMopAndRiskRpcErrorFromBattlepay=23, ErrorMopAndRiskUnexpectedResponseFromBattlepay=24, ErrorMopAndRiskNoValidPaymentMethods=25, ErrorOrderCanceledPriceChange=26, ErrorBuyingProductNotAllowedInGlueScreen=27, ErrorMopAndRiskNotEnoughBalance=28, ErrorPlaceOrderNotEnoughBalance=29, ErrorProgrammerManualFail=30, ErrorThrottledByUserServer=31, ErrorBuyingProductNotAllowedInWorld=32, ErrorBlockedByParentalControls=33, ErrorNoStorePurchaseFlagIsSet=34, ErrorDistributionObjectInvalidChoice=35, ErrorInvalidCreditCardExpiryDate=36, ErrorAuthorizingPayment=37, ErrorPaymentProviderDeniedPayment=38, ErrorOverSpendingLimit=39, ErrorClientTimeoutChallenge=40, ErrorClientDeclinedChallenge=41, ErrorDistributionObjectInvalidTarget=42, ErrorFixedLicenseProductAlreadyExists=43, ErrorDistributionObjectTrialBlocked=44, ErrorDistributionObjectExpansionBlocked=45, ErrorOwnsConsumableToken=46, ErrorTooManyTokens=47, ErrorCommerceServerDisabled=48, ErrorFailedToWriteVasPurchaseID=49, ErrorFailedToWriteVasLicenseID=50, ErrorCharacterUpgradeOperationInProgress=51, ErrorInvalidPlatform=52, ErrorInvalidDeviceID=53, ErrorFailedToSaveValidatePurchaseStatus=54, ErrorFailedToSaveValidatePurchaseResponse=55, ErrorBattlepayTimeoutValidatePurchase=56, ErrorProductNotPurchasable=57, ErrorFailedToSaveClientCheckoutStatus=58, ErrorFailedOldPurchaseFlow=59, ErrorClientCheckoutTimeout=60, ErrorFailedToSaveValidationHashStatus=61, ErrorBattlepayTimeoutValidationHash=62, ErrorClientCheckoutCanceledOrFailed=63, ErrorCouldNotGetValidationHash=64, ErrorDistributionObjectWrongGameAccount=65, ErrorClientRestricted=66, ErrorFailedToSaveRedeemTokenStatus=67, ErrorInvalidPurchaseID=68, ErrorTokenRedemptionOrderFailed=69, ErrorVasTransactionCreateFailed=70, ErrorInManualReview=71

### `PvPFaction` (Enumeration)
- Valeurs : Horde=0, Alliance=1

### `PvpInfoConsts` (Constants)
- Constantes : 

### `PvPMatchmakingType` (Enumeration)
- Valeurs : Battleground=0, Arena=1

### `PvPRanks` (Enumeration)
- Valeurs : RankNone=0, RankPariah=1, RankOutlaw=2, RankExiled=3, RankDishonored=4, Rank_1=5, Rank_2=6, Rank_3=7, Rank_4=8, Rank_5=9, Rank_6=10, Rank_7=11, Rank_8=12, Rank_9=13, Rank_10=14, Rank_11=15, Rank_12=16, Rank_13=17, Rank_14=18

### `QuestClassification` (Enumeration)
- Valeurs : Important=0, Legendary=1, Campaign=2, Calling=3, Meta=4, Recurring=5, Questline=6, Normal=7, BonusObjective=8, Threat=9, WorldQuest=10

### `QuestCompleteSpellType` (Enumeration)
- Valeurs : LegacyBehavior=0, Follower=1, Tradeskill=2, Ability=3, Aura=4, Spell=5, Unlock=6, Companion=7, QuestlineUnlock=8, QuestlineReward=9, QuestlineUnlockPart=10, PossibleReward=11

### `QuestInfoLuaConsts` (Constants)
- Constantes : 

### `QuestLogConstsMainlineCamelot` (Constants)
- Constantes : 

### `QuestPOIMapInfo` (Structure)
- Champs : childDepth: number?; questTagType: QuestTagType?; questID: number; numObjectives: number; mapID: number; x: number; y: number; isQuestStart: bool; isDaily: bool; isCombatAllyQuest: bool; isMeta: bool; inProgress: bool; isMapIndicatorQuest: bool

### `QuestRepeatability` (Enumeration)
- Valeurs : None=0, Daily=1, Weekly=2, Turnin=3, World=4

### `QuestRewardContextFlags` (Enumeration)
- Valeurs : None=0, FirstCompletionBonus=1, RepeatCompletionBonus=2

### `QuestRewardCurrencyInfo` (Structure)
- Champs : texture: fileID; name: cstring; currencyID: number; quality: number; baseRewardAmount: number; bonusRewardAmount: number; totalRewardAmount: number; questRewardContextFlags: QuestRewardContextFlags?

### `QuestRewardReputationInfo` (Structure)
- Champs : factionID: number; rewardAmount: number

### `QuestRewardSpellInfo` (Structure)
- Champs : texture: fileID; name: cstring; garrFollowerID: number?; isTradeskill: bool; isSpellLearned: bool; hideSpellLearnText: bool; isBoostSpell: bool; genericUnlock: bool; type: QuestCompleteSpellType

### `QuestSessionCommand` (Enumeration)
- Valeurs : None=0, Start=1, Stop=2, SessionActiveNoCommand=3

### `QuestSessionResult` (Enumeration)
- Valeurs : Ok=0, NotInParty=1, InvalidOwner=2, AlreadyActive=3, NotActive=4, InRaid=5, OwnerRefused=6, Timeout=7, Disabled=8, Started=9, Stopped=10, Joined=11, Left=12, OwnerLeft=13, ReadyCheckFailed=14, PartyDestroyed=15, MemberTimeout=16, AlreadyMember=17, NotOwner=18, AlreadyOwner=19, AlreadyJoined=20, NotMember=21, Busy=22, JoinRejected=23, Logout=24, Empty=25, QuestNotCompleted=26, Resync=27, Restricted=28, InPetBattle=29, InvalidPublicParty=30, Unknown=31, InCombat=32, MemberInCombat=33, RestrictedCrossFaction=34

### `QuestTagType` (Enumeration)
- Valeurs : Tag=0, Profession=1, Normal=2, PvP=3, PetBattle=4, Bounty=5, Dungeon=6, Invasion=7, Raid=8, Contribution=9, RatedReward=10, InvasionWrapper=11, FactionAssault=12, Islands=13, Threat=14, CovenantCalling=15, DragonRiderRacing=16, Capstone=17, WorldBoss=18, Prey=19

### `QuestTreasurePickerType` (Enumeration)
- Valeurs : Visible=0, Hidden=1, Select=2

### `QuestWatchConsts` (Constants)
- Constantes : 

### `QueueSpecificInfo` (Structure)
- Champs : queueType: cstring; lfgIDs: table<number>?; lfgListID: number?; activityID: number?; battlefieldType: cstring?; listID: number?; mapName: cstring?; rated: bool?; isBrawl: bool?; teamSize: number?

