---
title: Ref API - Types T-W
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `TalentConsts` (Constants)
- Constantes : 

### `TalentTierConstants` (Constants)
- Constantes : 

### `TieredEntranceConsts` (Constants)
- Constantes : 

### `TieredEntranceTierFlag` (Enumeration)
- Valeurs : None=0, IsLFG=1, DisableTraitSystem=2

### `TieredEntranceType` (Enumeration)
- Valeurs : Invalid=0, Delve=1, Sites=2, WorldTier=3, Lairs=4, Placeholder_5=5, Placeholder_6=6

### `TimedSignalMapCallback` (CallbackType)
- Role : Invoked by a timed signal map when a scheduled time has arrived.

### `TimedSignalMapEntry` (Structure)
- Role : Structure associating a key with a scheduled time.
- Champs : key: number; time: FrameTime

### `TimerunningConsts` (Constants)
- Constantes : 

### `TooltipComparisonLine` (Structure)
- Champs : text: string; color: colorRGB

### `TooltipDataArg` (Structure)
- Champs : field: string; stringVal: string?; intVal: number?; floatVal: number?; boolVal: bool?; colorVal: colorRGB?; guidVal: WOWGUID?

### `TooltipDataItemBinding` (Enumeration)
- Valeurs : Quest=0, Account=1, BnetAccount=2, Soulbound=3, BindToAccount=4, BindToBnetAccount=5, BindOnPickup=6, BindOnEquip=7, BindOnUse=8, AccountUntilEquipped=9, BindToAccountUntilEquipped=10

### `TooltipDataLineType` (Enumeration)
- Valeurs : None=0, Blank=1, UnitName=2, GemSocket=3, AzeriteEssenceSlot=4, AzeriteEssencePower=5, LearnableSpell=6, UnitThreat=7, QuestObjective=8, AzeriteItemPowerDescription=9, RuneforgeLegendaryPowerDescription=10, SellPrice=11, ProfessionCraftingQuality=12, SpellName=13, CurrencyTotal=14, ItemEnchantmentPermanent=15, UnitOwner=16, QuestTitle=17, QuestPlayer=18, NestedBlock=19, ItemBinding=20, EquipSlot=21, ItemName=22, Separator=23, ToyName=24, ToyText=25, ToyEffect=26, ToyDuration=27, ToyDescription=28, ToySource=29, GemSocketEnchantment=30, ItemLevel=31, ItemUpgradeLevel=32, SpellPassive=33, SpellDescription=34, ItemQuality=35, TradeTimeRemaining=36, FlavorText=37, ItemSpellTriggerLearn=38, LearnTransmogSet=39, LearnTransmogIllusion=40, ErrorLine=41, DisabledLine=42, UsageRequirement=43, ItemSpellTriggerOnUse=44, ItemSpellTriggerOnEquip=45, ItemSpellTriggerOnProc=46, UnitLevel=47, UnitType=48, UnitDead=49, UnitCriteriaProgress=50, AuraCaster=51

### `TooltipDataType` (Enumeration)
- Valeurs : Item=0, Spell=1, Unit=2, Corpse=3, Object=4, Currency=5, BattlePet=6, UnitAura=7, AzeriteEssence=8, CompanionPet=9, Mount=10, PetAction=11, Achievement=12, EnhancedConduit=13, EquipmentSet=14, InstanceLock=15, PvPBrawl=16, RecipeRankInfo=17, Totem=18, Toy=19, CorruptionCleanser=20, MinimapMouseover=21, Flyout=22, Quest=23, QuestPartyProgress=24, Macro=25, Debug=26, Outfit=27

### `TooltipDataUsageRequirementType` (Enumeration)
- Valeurs : RaceClass=0, Faction=1, Skill=2, PvPMedal=3, Reputation=4, Level=5, Guild=6, Achievement=7, PvPRank=8, EquippedItem=9, ShapeshiftForm=10, ArenaRating=11, EarnCurrency=12, Specialization=13, NotAlreadyKnown=14, NotInArena=15, NotInRatedBg=16

### `TooltipSide` (Enumeration)
- Valeurs : Left=0, Right=1, Top=2, Bottom=3

### `TooltipTextureAnchor` (Enumeration)
- Valeurs : LeftTop=0, LeftCenter=1, LeftBottom=2, RightTop=3, RightCenter=4, RightBottom=5, All=6

### `TooltipTextureRelativeRegion` (Enumeration)
- Valeurs : LeftLine=0, RightLine=1

### `TrackedSpellCategory` (Enumeration)
- Valeurs : None=0, Offensive=1, Defensive=2, Debuff=3, RacialAbility=4

### `TradeskillOrderDuration` (Enumeration)
- Valeurs : Short=1, Medium=2, Long=3

### `TradeskillOrderRecipient` (Enumeration)
- Valeurs : Public=1, Guild=2, Private=3

### `TradeskillOrderStatus` (Enumeration)
- Valeurs : Unclaimed=1, Started=2, Completed=3, Expired=4

### `TradeSkillRecipeInfo` (Structure)
- Champs : categoryID: number; name: cstring; relativeDifficulty: TradeskillRelativeDifficulty?; maxTrivialLevel: number; itemLevel: number; alternateVerb: cstring?; numSkillUps: number; canSkillUp: bool; firstCraft: bool; sourceType: number?; learned: bool; disabled: bool; favorite: bool; supportsQualities: bool; craftable: bool = True; disabledReason: cstring?; recipeID: number; skillLineAbilityID: number; previousRecipeID: number?; nextRecipeID: number?; icon: number?; hyperlink: cstring?; currentRecipeExperience: number?; nextLevelRecipeExperience: number?; unlockedRecipeLevel: number?; earnedExperience: number?; supportsCraftingStats: bool = False; hasSingleItemOutput: bool = False; qualityItemIDs: table<number>?; qualityIlvlBonuses: table<number>?; alwaysUsesLowestQuality: bool = False; maxQuality: number?; qualityIDs: table<number>?; canCreateMultiple: bool = True; abilityVerb: cstring?; abilityAllVerb: cstring?; isRecraft: bool = False; isDummyRecipe: bool = False; isGatheringRecipe: bool = False; isEnchantingRecipe: bool = False; isSalvageRecipe: bool = False

### `TradeskillRecipeType` (Enumeration)
- Valeurs : Item=1, Salvage=2, Enchant=3, Gathering=4

### `TradeskillRelativeDifficulty` (Enumeration)
- Valeurs : Optimal=0, Medium=1, Easy=2, Trivial=3

### `TradeskillSlotDataType` (Enumeration)
- Valeurs : Reagent=1, ModifiedReagent=2, Currency=3

### `TrainerType` (Enumeration)
- Valeurs : General=0, TalentsObsolete=1, Tradeskills=2, Pet=3

### `TraitCombatConfigFlags` (Enumeration)
- Valeurs : ActiveForSpec=1, StarterBuild=2, SharedActionBars=4, SecondarySpec=8

### `TraitCondFlag` (Enumeration)
- Valeurs : IsGate=1, IsAlwaysMet=2, IsSufficient=4

### `TraitConditionType` (Enumeration)
- Valeurs : Available=0, Visible=1, Granted=2, Increased=3, DisplayError=4, RanksAllowed=5

### `TraitConfigDbState` (Enumeration)
- Valeurs : Ready=0, Created=1, Removed=2, Deleted=3

### `TraitConfigType` (Enumeration)
- Valeurs : Invalid=0, Combat=1, Profession=2, Generic=3, CamelotCombat=4

### `TraitConsts` (Constants)
- Constantes : 

### `TraitCurrencyFlag` (Enumeration)
- Valeurs : ShowQuantityAsSpent=1, TraitSourcedShowMax=2, UseClassIcon=4, UseSpecIcon=8

### `TraitCurrencyType` (Enumeration)
- Valeurs : Gold=0, CurrencyTypesBased=1, TraitSourced=2, TraitSourcedPlayerDataElement=3

### `TraitDefinitionSubType` (Enumeration)
- Valeurs : DragonflightRed=0, DragonflightBlue=1, DragonflightGreen=2, DragonflightBronze=3, DragonflightBlack=4

### `TraitEdgeType` (Enumeration)
- Valeurs : VisualOnly=0, DeprecatedRankConnection=1, SufficientForAvailability=2, RequiredForAvailability=3, MutuallyExclusive=4, DeprecatedSelectionOption=5

### `TraitEdgeVisualStyle` (Enumeration)
- Valeurs : None=0, Straight=1

### `TraitNodeEntryType` (Enumeration)
- Valeurs : SpendHex=0, SpendSquare=1, SpendCircle=2, SpendSmallCircle=3, DeprecatedSelect=4, DragAndDrop=5, SpendDiamond=6, ProfPath=7, ProfPerk=8, ProfPathUnlock=9, RedButton=10, ArmorSet=11, SpendInfinite=12, SpendCapstoneCircle=13, SpendCapstoneSquare=14

### `TraitNodeFlag` (Enumeration)
- Valeurs : ShowMultipleIcons=1, NeverPurchasable=2, TestPositionLocked=4, TestGridPositioned=8, ActiveAtFirstRank=16, ShowExpandedSelection=32, HideMaxRank=64, HighestChosenRank=128, ShowTierTrack=256

### `TraitNodeGroupFlag` (Enumeration)
- Valeurs : AvailableByDefault=1

### `TraitNodeType` (Enumeration)
- Valeurs : Single=0, Tiered=1, Selection=2, SubTreeSelection=3

### `TraitPointsOperationType` (Enumeration)
- Valeurs : None=-1, Set=0, Multiply=1

### `TraitSystemFlag` (Enumeration)
- Valeurs : AllowMultipleLoadoutsPerTree=1, ShowSpendConfirmation=2, AllowEditInCombat=4, AllowEditInChallengeMode=8

### `TraitSystemVariationType` (Enumeration)
- Valeurs : None=0, Spec=1

### `TraitTreeFlag` (Enumeration)
- Valeurs : CannotRefund=1, HideSingleRankNumbers=2

### `TraitVendorResetFailureReason` (Enumeration)
- Valeurs : None=0, DataError=1, ClassPointDeficit=2

### `TransformManipulatorAxis` (Enumeration)
- Valeurs : X=1, Y=2, Z=4

### `TransformManipulatorControlState` (Enumeration)
- Valeurs : Default=0, Hidden=1, Dimmed=2, ExternallyHighlighted=3, Hovered=4, Selected=5, Moving=6

### `TransformManipulatorDirection` (Enumeration)
- Valeurs : Positive=0, Negative=1

### `TransformManipulatorEvent` (Enumeration)
- Valeurs : Start=0, Change=1, Complete=2, Cancel=3, Hover=4, MouseDown=5, MouseUp=6

### `TransformManipulatorMode` (Enumeration)
- Valeurs : Translate=0, Rotate=1, Scale=2

### `Transmog` (Constants)
- Constantes : 

### `TransmogCollectionType` (Enumeration)
- Valeurs : None=0, Head=1, Shoulder=2, Back=3, Chest=4, Shirt=5, Tabard=6, Wrist=7, Hands=8, Waist=9, Legs=10, Feet=11, Wand=12, OneHAxe=13, OneHSword=14, OneHMace=15, Dagger=16, Fist=17, Shield=18, Holdable=19, TwoHAxe=20, TwoHSword=21, TwoHMace=22, Staff=23, Polearm=24, Bow=25, Gun=26, Crossbow=27, Warglaives=28, Paired=29

### `TransmogIllusionFlags` (Enumeration)
- Valeurs : HideUntilCollected=1, PlayerConditionGrantsOnLogin=2, AllowedRangedShieldsHoldables=4, HiddenIllusion=8

### `TransmogModification` (Enumeration)
- Valeurs : Main=0, Secondary=1

### `TransmogOutfitCostModifiersApplied` (Enumeration)
- Valeurs : DebugOnlyFreeDiscountApplied=1, VoidRacialDiscountApplied=2, OutfitCostModifierApplied=4, AuraDiscountApplied=8

### `TransmogOutfitDataConsts` (Constants)
- Constantes : 

### `TransmogOutfitDataFlags` (Enumeration)
- Valeurs : IsCachedLocally=1

### `TransmogOutfitDisplayType` (Enumeration)
- Valeurs : Unassigned=0, Assigned=1, Equipped=2, Hidden=3, Disabled=4

### `TransmogOutfitEntryFlags` (Enumeration)
- Valeurs : AutomaticallyAwardedOnLogin=1, UseOverrideName=2, OnlyAvailableDuringEvent=4, SortedToTopOfList=8, UseOverrideCostModifier=16, IsDefaultEquipped=32

### `TransmogOutfitEntrySource` (Enumeration)
- Valeurs : StampedSource=0, AutomaticallyAwarded=1, PlayerPurchased=2

### `TransmogOutfitEquipAction` (Enumeration)
- Valeurs : Equip=0, EquipAndLock=1, Remove=2, RemoveAndLock=3, Unlock=4, Lock=5

### `TransmogOutfitSetType` (Enumeration)
- Valeurs : Equipped=0, Outfit=1, CustomSet=2

### `TransmogOutfitSlot` (Enumeration)
- Valeurs : Head=0, ShoulderRight=1, ShoulderLeft=2, Back=3, Chest=4, Tabard=5, Body=6, Wrist=7, Hand=8, Waist=9, Legs=10, Feet=11, WeaponMainHand=12, WeaponOffHand=13, WeaponRanged=14

### `TransmogOutfitSlotError` (Enumeration)
- Valeurs : Ok=0, NoItem=1, NotSoulbound=2, Legendary=3, InvalidItemType=4, InvalidDestination=5, Mismatch=6, SameItem=7, InvalidSource=8, InvalidSourceQuality=9, CannotUseItem=10, InvalidSlotForRace=11, NoIllusion=12, InvalidSlotForForm=13, IncompatibleWithMainHand=14

### `TransmogOutfitSlotFlags` (Enumeration)
- Valeurs : CannotBeHidden=1, CanHaveIllusions=2, IsSecondarySlot=4

### `TransmogOutfitSlotOption` (Enumeration)
- Valeurs : None=0, OneHandedWeapon=1, TwoHandedWeapon=2, RangedWeapon=3, OffHand=4, Shield=5, DeprecatedReuseMe=6, FuryTwoHandedWeapon=7, ArtifactSpecOne=8, ArtifactSpecTwo=9, ArtifactSpecThree=10, ArtifactSpecFour=11, ArmorCloth=12, ArmorLeather=13, ArmorMail=14, ArmorPlate=15

### `TransmogOutfitSlotOptionFlags` (Enumeration)
- Valeurs : IllusionNotAllowed=1, DynamicOptionName=2, DisablesOffhandSlot=4

### `TransmogOutfitSlotOptionSheatheCategory` (Enumeration)
- Valeurs : Default=0, Back=1, Side=2, Hide=3

### `TransmogOutfitSlotPosition` (Enumeration)
- Valeurs : Left=0, Right=1, Bottom=2

### `TransmogOutfitSlotSaveFlags` (Enumeration)
- Valeurs : AppearanceIsNotValid=1

### `TransmogOutfitSlotWarning` (Enumeration)
- Valeurs : Ok=0, InvalidEquippedDestinationItem=1, WrongWeaponCategoryEquipped=2, WrongArmorTypeEquipped=3, EquippedItemLowLevel=4, PendingWeaponChanges=5, WeaponDoesNotSupportIllusions=6, NothingEquipped=7

### `TransmogOutfitTransactionFlags` (Enumeration)
- Valeurs : UpdateMetadata=1, UpdateOutfitInfo=2, CreateOutfitInfo=4, UpdateSlots=8, UpdateSituations=16, AddNewOutfitMask=20, UpdateSituationsMask=18, AddOutfitAndUpdateSlots=28, FullOutfitUpdateMask=27, CreateAndUpdateOutfitInfoMask=6

### `TransmogOutfitTransactionType` (Enumeration)
- Valeurs : UpdateMetadata=0, UpdateOutfitInfo=1, CreateOutfitInfo=2, UpdateSlots=3, UpdateSituations=4

### `TransmogSearchType` (Enumeration)
- Valeurs : Items=1, BaseSets=2, UsableSets=3

### `TransmogSettingsUpdateType` (Enumeration)
- Valeurs : None=0, OptOut=1

### `TransmogSituation` (Enumeration)
- Valeurs : AllSpecs=0, Spec=1, AllLocations=2, LocationRested=3, LocationHouse=4, LocationCharacterSelect=5, LocationWorld=6, LocationDelves=7, LocationDungeons=8, LocationRaids=9, LocationArenas=10, LocationBattlegrounds=11, AllMovement=12, MovementUnmounted=13, MovementSwimming=14, MovementGroundMount=15, MovementFlyingMount=16, AllEquipmentSets=17, EquipmentSets=18, AllRacialForms=19, FormNative=20, FormNonNative=21, AllWeather=22, WeatherClear=23, WeatherRain=24, WeatherSnow=25, WeatherSand=26, AllTime=27, TimeMorning=28, TimeDay=29, TimeEvening=30, TimeNight=31

### `TransmogSituationFlags` (Enumeration)
- Valeurs : IsPlayerFacing=1, SpecUseTalentLoadout=2, AllSituation=4, DefaultsToOn=8, DynamicallyNamed=16, NoneSituation=32, DisabledSituation=64

### `TransmogSituationGroupFlags` (Enumeration)
- Valeurs : DynamicallyCreatesGroups=1

### `TransmogSituationTrigger` (Enumeration)
- Valeurs : None=0, Manual=1, TransmogUpdate=2, Location=3, Movement=4, Specialization=5, EquipmentSet=6, Forms=7, EventOutfit=8, Weather=9, TimeOfDay=10, SettingsUpdate=11

### `TransmogSituationTriggerFlags` (Enumeration)
- Valeurs : CanLockOutfit=1, CanChangeLockedOutfit=2, IsPlayerFacing=4, SituationsAreExclusive=8, DisabledTrigger=16

### `TransmogSituationTriggerType` (Enumeration)
- Valeurs : None=0, Manual=1, Automatic=2, TransmogUpdate=3

### `TransmogSlot` (Enumeration)
- Valeurs : Head=0, Shoulder=1, Back=2, Chest=3, Body=4, Tabard=5, Wrist=6, Hand=7, Waist=8, Legs=9, Feet=10, Mainhand=11, Offhand=12, Ranged=13

### `TransmogSource` (Enumeration)
- Valeurs : None=0, JournalEncounter=1, Quest=2, Vendor=3, WorldDrop=4, HiddenUntilCollected=5, CantCollect=6, Achievement=7, Profession=8, NotValidForTransmog=9, TradingPost=10

### `TransmogTimeOfDayCategory` (Enumeration)
- Valeurs : Morning=0, Midday=1, Evening=2, Night=3

### `TransmogType` (Enumeration)
- Valeurs : Appearance=0, Illusion=1

### `TransmogUseErrorType` (Enumeration)
- Valeurs : None=0, PlayerCondition=1, Skill=2, Ability=3, Reputation=4, Holiday=5, HotRecheckFailed=6, Class=7, Race=8, Faction=9, ItemProficiency=10

### `TtsBoolSetting` (Enumeration)
- Valeurs : PlaySoundSeparatingChatLineBreaks=0, AddCharacterNameToSpeech=1, PlayActivitySoundWhenNotFocused=2, AlternateSystemVoice=3, NarrateMyMessages=4

### `TTSConstants` (Constants)
- Constantes : 

### `TtsVoiceType` (Enumeration)
- Valeurs : Standard=0, Alternate=1

### `UIActionType` (Enumeration)
- Valeurs : DefaultAction=0, UpdateMapSystem=1

### `uiBoundsRect` (Structure)
- Champs : left: uiUnit; bottom: uiUnit; width: uiUnit; height: uiUnit

### `UIButtonInfo` (Structure)
- Champs : normal: textureAtlas; pressed: textureAtlas; highlight: textureAtlas; icon: textureAtlas; useNormalAsHiglight: bool

### `UICharacterClasses` (Constants)
- Constantes : 

### `UICovenantDisplayInfoFlags` (Enumeration)
- Valeurs : DisplayCovenantAsJourney=1, UseJourneyRewardTrack=2, UseJourneyUnlockToastText=4, HideRenownLevelUpToast=8

### `UICursorType` (Enumeration)
- Valeurs : Default=0, Item=1, Money=2, Spell=3, PetAction=4, Merchant=5, ActionBar=6, Macro=7, Ammo=8, Pet=9, GuildBank=10, GuildBankMoney=11, EquipmentSet=12, Currency=13, Flyout=14, VoidItem=15, BattlePet=16, Mount=17, Toy=18, ConduitCollectionItem=19, PerksProgramVendorItem=20, Outfit=21

### `UIItemInteractionFlags` (Enumeration)
- Valeurs : DisplayWithInset=1, ConfirmationHasDelay=2, ConversionMode=4, ClickShowsFlyout=8, AddCurrency=16, UsesCharges=32

### `UIItemInteractionType` (Enumeration)
- Valeurs : None=0, CastSpell=1, CleanseCorruption=2, RunecarverScrapping=3, ItemConversion=4

### `UIMapFlag` (Enumeration)
- Valeurs : NoHighlight=1, ShowOverlays=2, ShowTaxiNodes=4, GarrisonMap=8, FallbackToParentMap=16, NoHighlightTexture=32, ShowTaskObjectives=64, NoWorldPositions=128, HideArchaeologyDigs=256, DoNotTranslateBranches=512, HideIcons=1024, HideVignettes=2048, ForceAllOverlayExplored=4096, FlightMapShowZoomOut=8192, FlightMapAutoZoom=16384, ForceOnNavbar=32768, AlwaysAllowUserWaypoints=65536, AlwaysAllowTaxiPathing=131072, ForceAllowMapLinks=262144, DoNotShowOnNavbar=524288, IsCityMap=1048576, IgnoreInTranslationsToParent=2097152

### `UIMapGroupFlag` (Enumeration)
- Valeurs : ShowIconsAcrossFloors=1

### `UIMapPinInfo` (Structure)
- Champs : button: UIButtonInfo; buttonSelected: UIButtonInfo; underlay: textureAtlas; outerGlow: textureAtlas

### `UIMapSystem` (Enumeration)
- Valeurs : World=0, Taxi=1, Adventure=2, Minimap=3

### `UIMapType` (Enumeration)
- Valeurs : Cosmic=0, World=1, Continent=2, Zone=3, Dungeon=4, Micro=5, Orphan=6

### `UIModelSceneActorFlag` (Enumeration)
- Valeurs : Deprecated1=1, UseCenterForOriginX=2, UseCenterForOriginY=4, UseCenterForOriginZ=8

### `UIModelSceneContext` (Enumeration)
- Valeurs : None=-1, PerksProgram=0

### `UIModelSceneFlags` (Enumeration)
- Valeurs : SheatheWeapon=1, HideWeapon=2, Autodress=4, NoCameraSpin=8

### `UITextureSliceData` (Structure)
- Champs : marginLeft: number; marginTop: number; marginRight: number; marginBottom: number; sliceMode: UITextureSliceMode

### `UITextureSliceMargins` (Structure)
- Champs : left: number; top: number; right: number; bottom: number

### `UITextureSliceMode` (Enumeration)
- Valeurs : Stretched=0, Tiled=1

### `UIWidgetFlag` (Enumeration)
- Valeurs : UniversalWidget=1

### `UIWidgetHorizontalDirection` (Enumeration)
- Valeurs : LeftToRight=0, RightToLeft=1

### `UIWidgetLayoutDirection` (Enumeration)
- Valeurs : Default=0, Vertical=1, Horizontal=2, Overlap=3, HorizontalForceNewRow=4

### `UIWidgetModelSceneLayer` (Enumeration)
- Valeurs : None=0, Front=1, Back=2

### `UIWidgetScale` (Enumeration)
- Valeurs : OneHundred=0, Ninty=1, Eighty=2, Seventy=3, Sixty=4, Fifty=5, OneHundredTen=6, OneHundredTwenty=7, OneHundredThirty=8, OneHundredForty=9, OneHundredFifty=10, OneHundredSixty=11, OneHundredSeventy=12, OneHundredEighty=13, OneHundredNinety=14, TwoHundred=15

### `UIWidgetSetLayoutDirection` (Enumeration)
- Valeurs : Vertical=0, Horizontal=1, Overlap=2

### `UIWidgetVisualizationType` (Enumeration)
- Valeurs : IconAndText=0, CaptureBar=1, StatusBar=2, DoubleStatusBar=3, IconTextAndBackground=4, DoubleIconAndText=5, StackedResourceTracker=6, IconTextAndCurrencies=7, TextWithState=8, HorizontalCurrencies=9, BulletTextList=10, ScenarioHeaderCurrenciesAndBackground=11, TextureAndText=12, SpellDisplay=13, DoubleStateIconRow=14, TextureAndTextRow=15, ZoneControl=16, CaptureZone=17, TextureWithAnimation=18, DiscreteProgressSteps=19, ScenarioHeaderTimer=20, TextColumnRow=21, Spacer=22, UnitPowerBar=23, FillUpFrames=24, TextWithSubtext=25, MapPinAnimation=26, ItemDisplay=27, TugOfWar=28, ScenarioHeaderDelves=29, ButtonHeader=30, PreyHuntProgress=31

### `UnitAuraSortDirection` (Enumeration)
- Valeurs : Normal=0, Reverse=1

### `UnitAuraSortRule` (Enumeration)
- Valeurs : Unsorted=0, Default=1, BigDefensive=2, Expiration=3, ExpirationOnly=4, Name=5, NameOnly=6

### `UnitAuraSoundInfo` (Structure)
- Champs : unitToken: string; spellID: number; soundFileName: string?; soundFileID: number?; outputChannel: string?; throttleSeconds: number?

### `UnitAuraSoundTrigger` (Enumeration)
- Valeurs : Added=0, ApplicationsIncreased=1, Removed=2

### `UnitAuraUIConstants` (Constants)
- Constantes : 

### `UnitAuraUpdateInfo` (Structure)
- Champs : isFullUpdate: bool = False; removedAuraInstanceIDs: table<number>?; addedAuras: table<AuraData>?; updatedAuraInstanceIDs: table<number>?

### `UnitDamageAbsorbClampMode` (Enumeration)
- Valeurs : MissingHealth=0, MissingHealthWithoutIncomingHeals=1, MaximumHealth=2

### `UnitDamageAbsorbInfo` (Structure)
- Champs : amount: number; clamped: bool

### `UnitEventConstants` (Constants)
- Constantes : 

### `UnitHealAbsorbClampMode` (Enumeration)
- Valeurs : CurrentHealth=0, MaximumHealth=1

### `UnitHealAbsorbInfo` (Structure)
- Champs : amount: number; clamped: bool

### `UnitHealAbsorbMode` (Enumeration)
- Valeurs : ReducedByIncomingHeals=0, Total=1

### `UnitHealPredictionValues` (Structure)
- Champs : health: number = 0; healthMax: number = 0; totalIncomingHeals: number = 0; totalIncomingHealsFromHealer: number = 0; totalDamageAbsorbs: number = 0; totalHealAbsorbs: number = 0

### `UnitIncomingHealClampMode` (Enumeration)
- Valeurs : MissingHealth=0, MaximumHealth=1

### `UnitIncomingHealInfo` (Structure)
- Champs : amount: number; amountFromHealer: number; amountFromOthers: number; clamped: bool

### `UnitMaximumHealthMode` (Enumeration)
- Valeurs : Default=0, WithAbsorbs=1

### `UnitMirrorPetFlags` (Enumeration)
- Valeurs : Renameable=1, Dismissable=2, RecentlyTamed=4, Stampede=8, ExtraPet=16

### `UnitPowerSpellIDs` (Constants)
- Constantes : 

### `UnitPrivateAuraAnchorInfo` (Structure)
- Champs : anchorID: number; unitToken: string; auraIndex: number; showCooldownFrame: bool = False; showCooldownEdge: bool = False; showCountdownNumbers: bool = False; showDispelIcon: bool = False; iconWidth: uiUnit?; iconHeight: uiUnit?; borderScale: uiUnit?; isContainer: bool?; parent: SimpleFrame

### `UnitSex` (Enumeration)
- Valeurs : Male=0, Female=1, None=2, Both=3, Neutral=4

### `UnitTokenType` (Enumeration)
- Valeurs : None=0, Player=1, Pet=2, Vehicle=3, Mouseover=4, Target=5, TargetTarget=6, SoftEnemy=7, SoftFriend=8, SoftInteract=9, Focus=10, FocusTarget=11, AnyTarget=12, AnyInteract=13, AnyLeftInteract=14, AnyEnemy=15, AnyFriend=16, Npc=17, QuestNpc=18, Raid1=19, Raid2=20, Raid3=21, Raid4=22, Raid5=23, Raid6=24, Raid7=25, Raid8=26, Raid9=27, Raid10=28, Raid11=29, Raid12=30, Raid13=31, Raid14=32, Raid15=33, Raid16=34, Raid17=35, Raid18=36, Raid19=37, Raid20=38, Raid21=39, Raid22=40, Raid23=41, Raid24=42, Raid25=43, Raid26=44, Raid27=45, Raid28=46, Raid29=47, Raid30=48, Raid31=49, Raid32=50, Raid33=51, Raid34=52, Raid35=53, Raid36=54, Raid37=55, Raid38=56, Raid39=57, Raid40=58, RaidPet1=59, RaidPet2=60, RaidPet3=61, RaidPet4=62, RaidPet5=63, RaidPet6=64, RaidPet7=65, RaidPet8=66, RaidPet9=67, RaidPet10=68, RaidPet11=69, RaidPet12=70, RaidPet13=71, RaidPet14=72, RaidPet15=73, RaidPet16=74, RaidPet17=75, RaidPet18=76, RaidPet19=77, RaidPet20=78, RaidPet21=79, RaidPet22=80, RaidPet23=81, RaidPet24=82, RaidPet25=83, RaidPet26=84, RaidPet27=85, RaidPet28=86, RaidPet29=87, RaidPet30=88, RaidPet31=89, RaidPet32=90, RaidPet33=91, RaidPet34=92, RaidPet35=93, RaidPet36=94, RaidPet37=95, RaidPet38=96, RaidPet39=97, RaidPet40=98, Party1=99, Party2=100, Party3=101, Party4=102, PartyPet1=103, PartyPet2=104, PartyPet3=105, PartyPet4=106, NamePlate1=107, NamePlate2=108, NamePlate3=109, NamePlate4=110, NamePlate5=111, NamePlate6=112, NamePlate7=113, NamePlate8=114, NamePlate9=115, NamePlate10=116, NamePlate11=117, NamePlate12=118, NamePlate13=119, NamePlate14=120, NamePlate15=121, NamePlate16=122, NamePlate17=123, NamePlate18=124, NamePlate19=125, NamePlate20=126, NamePlate21=127, NamePlate22=128, NamePlate23=129, NamePlate24=130, NamePlate25=131, NamePlate26=132, NamePlate27=133, NamePlate28=134, NamePlate29=135, NamePlate30=136, NamePlate31=137, NamePlate32=138, NamePlate33=139, NamePlate34=140, NamePlate35=141, NamePlate36=142, NamePlate37=143, NamePlate38=144, NamePlate39=145, NamePlate40=146, NamePlate41=147, NamePlate42=148, NamePlate43=149, NamePlate44=150, NamePlate45=151, NamePlate46=152, NamePlate47=153, NamePlate48=154, NamePlate49=155, NamePlate50=156, NamePlate51=157, NamePlate52=158, NamePlate53=159, NamePlate54=160, NamePlate55=161, NamePlate56=162, NamePlate57=163, NamePlate58=164, NamePlate59=165, NamePlate60=166, NamePlate61=167, NamePlate62=168, NamePlate63=169, NamePlate64=170, NamePlate65=171, NamePlate66=172, NamePlate67=173, NamePlate68=174, NamePlate69=175, NamePlate70=176, NamePlate71=177, NamePlate72=178, NamePlate73=179, NamePlate74=180, NamePlate75=181, NamePlate76=182, NamePlate77=183, NamePlate78=184, NamePlate79=185, NamePlate80=186, NamePlate81=187, NamePlate82=188, NamePlate83=189, NamePlate84=190, NamePlate85=191, NamePlate86=192, NamePlate87=193, NamePlate88=194, NamePlate89=195, NamePlate90=196, NamePlate91=197, NamePlate92=198, NamePlate93=199, NamePlate94=200, NamePlate95=201, NamePlate96=202, NamePlate97=203, NamePlate98=204, NamePlate99=205, NamePlate100=206, NamePlate101=207, NamePlate102=208, NamePlate103=209, NamePlate104=210, NamePlate105=211, NamePlate106=212, NamePlate107=213, NamePlate108=214, NamePlate109=215, NamePlate110=216, NamePlate111=217, NamePlate112=218, NamePlate113=219, NamePlate114=220, NamePlate115=221, NamePlate116=222, NamePlate117=223, NamePlate118=224, NamePlate119=225, NamePlate120=226, NamePlate121=227, NamePlate122=228, NamePlate123=229, NamePlate124=230, NamePlate125=231, NamePlate126=232, NamePlate127=233, NamePlate128=234, NamePlate129=235, NamePlate130=236, NamePlate131=237, NamePlate132=238, NamePlate133=239, NamePlate134=240, NamePlate135=241, NamePlate136=242, NamePlate137=243, NamePlate138=244, NamePlate139=245, NamePlate140=246, NamePlate141=247, NamePlate142=248, NamePlate143=249, NamePlate144=250, NamePlate145=251, NamePlate146=252, NamePlate147=253, NamePlate148=254, NamePlate149=255, NamePlate150=256, Boss1=257, Boss2=258, Boss3=259, Boss4=260, Boss5=261, Arena1=262, Arena2=263, Arena3=264, Arena4=265, Arena5=266, ArenaPet1=267, ArenaPet2=268, ArenaPet3=269, ArenaPet4=270, ArenaPet5=271, SpectatedA1=272, SpectatedA2=273, SpectatedA3=274, SpectatedA4=275, SpectatedA5=276, SpectatedA6=277, SpectatedA7=278, SpectatedA8=279, SpectatedA9=280, SpectatedA10=281, SpectatedA11=282, SpectatedA12=283, SpectatedA13=284, SpectatedA14=285, SpectatedA15=286, SpectatedB1=287, SpectatedB2=288, SpectatedB3=289, SpectatedB4=290, SpectatedB5=291, SpectatedB6=292, SpectatedB7=293, SpectatedB8=294, SpectatedB9=295, SpectatedB10=296, SpectatedB11=297, SpectatedB12=298, SpectatedB13=299, SpectatedB14=300, SpectatedB15=301, SpectatedPetA1=302, SpectatedPetA2=303, SpectatedPetA3=304, SpectatedPetA4=305, SpectatedPetA5=306, SpectatedPetA6=307, SpectatedPetA7=308, SpectatedPetA8=309, SpectatedPetA9=310, SpectatedPetA10=311, SpectatedPetA11=312, SpectatedPetA12=313, SpectatedPetA13=314, SpectatedPetA14=315, SpectatedPetA15=316, SpectatedPetB1=317, SpectatedPetB2=318, SpectatedPetB3=319, SpectatedPetB4=320, SpectatedPetB5=321, SpectatedPetB6=322, SpectatedPetB7=323, SpectatedPetB8=324, SpectatedPetB9=325, SpectatedPetB10=326, SpectatedPetB11=327, SpectatedPetB12=328, SpectatedPetB13=329, SpectatedPetB14=330, SpectatedPetB15=331, Commentator1=332, Commentator2=333, Commentator3=334, Commentator4=335, Commentator5=336, Commentator6=337, Commentator7=338, Commentator8=339, Commentator9=340, Commentator10=341, Commentator11=342, Commentator12=343, Commentator13=344, Commentator14=345, Commentator15=346, Commentator16=347, Commentator17=348, Commentator18=349, Commentator19=350, Commentator20=351, Commentator21=352, Commentator22=353, Commentator23=354, Commentator24=355, Commentator25=356, Commentator26=357, Commentator27=358, Commentator28=359, Commentator29=360, Commentator30=361

### `ValidateNameResult` (Enumeration)
- Valeurs : Success=0, Failure=1, NoName=2, TooShort=3, TooLong=4, InvalidCharacter=5, MixedLanguages=6, Profane=7, Reserved=8, InvalidApostrophe=9, MultipleApostrophes=10, ThreeConsecutive=11, InvalidSpace=12, ConsecutiveSpaces=13, RussianConsecutiveSilentCharacters=14, RussianSilentCharacterAtBeginningOrEnd=15, DeclensionDoesntMatchBaseName=16, SpacesDisallowed=17

### `VasTransactionPurchaseResult` (Enumeration)
- Valeurs : None=0, VasPurchaseDisabled=1, NoneCharacter=2, NoneProduct=3, OnlyOneVasAtATime=4, InvalidDestinationRealm=5, InvalidDestinationAccount=6, InvalidSourceAccount=7, DisallowedSourceAccount=8, DisallowedDestinationAccount=9, UnknownError=10, LowerBoxLevel=11, InvalidDistribution=12, InvalidBpayProductID=13, InvalidBpayDeliverableID=14, InvalidBpayProductType=15, EndServerErrors=16, BeginProxyErrors=17, ProxyBadObjType=18, ProxyObjNotInDb=19, ProxyUniqueKey=20, ProxyDbError=21, ProxyDataInvalid=22, ProxyLostProxyConnection=23, ProxyLocksFailed=24, ProxyMissingResultsPtr=25, ProxyLockedForTransfer=26, ProxyNoReturnValue=27, ProxyDeleteNotSupported=28, ProxyObjDropped=29, ProxyCannotDeleteGuildLeader=30, ProxyCannotDeleteArenaCaptain=31, ProxyMoneyLimitExceeded=32, ProxyBadRequestContained=33, ProxyIsReadonly=34, ProxyBadDbType=35, ProxyOperationAlreadyInProgress=36, ProxyExternalUpdateDetected=37, ProxyCharacterLevelTooHigh=38, ProxyCharacterTransferred=39, ProxyCharacterTransferredNoBoostInProgress=40, ProxyLockedForUpgrade=41, ProxyLockedForToken=42, ProxyLockedForVas=43, ProxyGenericError=44, ProxyCannotInsertNull=45, ProxyCannotUndeleteTrialBoostCharacter=46, ProxyPredicateFailed=47, ProxyWeeklyRewardNotFound=48, ProxyInsertRequestContainedNoData=49, ProxyInvalidKey=50, ProxyBindFailed=51, ProxyTooManyRows=52, ProxyCharacterHasWoWToken=53, ProxyTooBusyBackOff=54, ProxyAccountDataTooBig=55, ProxyNoMixedAlliance=56, EndProxyErrors=57, BeginDbErrors=20010, DbRealmNotEligible=20011, DbCannotMoveGuildmaster=20012, DbMaxCharactersOnServer=20013, DbNoMixedAlliance=20014, DbDuplicateCharacterName=20015, DbHasMail=20016, DbAccountDoesNotOwnCharacter=20017, DbMoveInProgress=20018, DbCharacterDoesNotExist=20019, DbNoCopiesAvailable=20020, DbUnderMinLevelReq=20021, DbIneligibleTargetRealm=20022, DbTransferDateTooSoon=20023, DbNewNameTooLong=20024, DbCharNotLocked=20025, DbCharLocked=20026, DbAllianceNotEligible=20027, DbBatchProcessingDisabled=20028, DbNoneBatchQueueID=20029, DbTransferNotFinalized=20030, DbTransferNotCancellable=20031, DbTooMuchMoneyForLevel=20032, DbHasAuctions=20033, DbLastSaveTooRecent=20034, DbTransferNotLockable=20035, DbTransferNotUnlockable=20036, DbNoneRealmForEvent=20037, DbEventRealmClosed=20038, DbNoneTemplateForEvent=20039, DbInventoryCorrupt=20040, DbCouldNotObtainCharLock=20041, DbNoneLockID=20042, DbLockNotAcknowledged=20043, DbLockAlreadyRequested=20044, DbNoneSupportQueueID=20045, DbNoneSupportActionID=20046, DbNotRollbackable=20047, DbNotMovebackable=20048, DbRenameAlreadyRequested=20049, DbReservationExpired=20050, DbNameNotAvailable=20051, DbLastRenameTooRecent=20052, DbReservationDoesNotMatch=20053, DbLastRequestTooSoon=20054, DbAlreadyRenameFlagged=20055, DbMultipleTransferCn=20056, DbCustomizeAlreadyRequested=20057, DbLastCustomizeTooSoon=20058, DbWaitingForPayment=20059, DbUnableToCustomize=20060, DbFactionChangeTooSoon=20061, DbRaceClassComboIneligible=20062, DbDuplicateSupportRequest=20063, DbCannotMoveArenaCaptn=20064, DbNoCsiFound=20065, DbPendingItemAudit=20066, DbBatchStateInvalid=20067, DbEventNotActive=20068, DbGuildRankInsufficient=20069, DbCharacterWithoutGuild=20070, DbDeletedGuild=20071, DbGmSenorityInsufficient=20072, DbAuthenticatorInsufficient=20073, DbGuildLevelInsufficient=20074, DbRegionalDbNotFound=20075, DbIneligibleMapID=20076, DbBnetAccountNotProvided=20077, DbBpayDeliveryPending=20078, DbHasBpayToken=20079, DbHasHeirloomItem=20080, DbResultSourceAccountBanned=20081, DbResultAccountRestricted=20082, DbLastSaveTooDistant=20083, DbCagedPetInInventory=20084, DbOnBoostCooldown=20085, DbNewLeaderInvalid=20086, DbPvEPvPTransferNotAllowed=20087, DbNeedsLevelSquish=20088, DbHasUnclaimedCacheRewards=20089, DbNeedsEraChoice=20090, DbHasNewPlayerExperienceRestriction=20091, DbHasCraftingOrders=20092, DbNameChangeSkipped=20093, DbInvalidName=20094, DbBoostProcessingDisabled=20095, DbHouseOwnerRestriction=20096, EndDbErrors=20097

### `VendorTrackingInfo` (Structure)
- Champs : creatureName: cstring; zoneName: string?; currencyType: number?; cost: BigUInteger?

### `ViewArenaSize` (Enumeration)
- Valeurs : Two=0, Three=1

### `ViewRaidSize` (Enumeration)
- Valeurs : Ten=0, TwentyFive=1, Forty=2

### `VignetteObjectiveType` (Enumeration)
- Valeurs : None=0, Defeat=1, DefeatShowRemainingHealth=2

### `VignetteType` (Enumeration)
- Valeurs : Normal=0, PvPBounty=1, Torghast=2, Treasure=3, FyrakkFlight=4

### `VisualAlertType` (Enumeration)
- Valeurs : MarchingAnts=1, MarchingAntsCyan=2, MarchingAntsRed=3, MarchingAntsGreen=4, MarchingAntsBlue=5, Flash=6, FlashCyan=7, FlashRed=8, FlashGreen=9, FlashBlue=10

### `WarbandEventState` (Enumeration)
- Valeurs : None=0, DelayingEvent=1, SheathingWeapon=2, DelayingStandStateTransition=3, StandStateTransitioning=4, ShowingWeapon=5, StandStateLooping=6, NumWarbandEventStates=7

### `WarbandGroupFlags` (Enumeration)
- Valeurs : None=0, Collapsed=1

### `WarbandPlacementDisplayInfoType` (Enumeration)
- Valeurs : Model=0, Creature=1, Item=2

### `WarbandSceneAnimationEvent` (Enumeration)
- Valeurs : StartingPose=0, Idle=1, Mouseover=2, Select=3, Deselect=4, Insert=5, EnterWorld=6, Spin=7, Poke=8, Ffx=9

### `WarbandSceneAnimationSheatheState` (Enumeration)
- Valeurs : Maintain=0, SheatheWeapons=1, ShowWeapons=2

### `WarbandSceneAnimationStandState` (Enumeration)
- Valeurs : Maintain=0, Stand=1, SitOnGround=2, Kneel=3, ReadyStance=4, SitOnChairLow=5, SitOnChairMedium=6, SitOnChairHigh=7, Sleep=8

### `WarbandSceneAnimationStandStateFlags` (Enumeration)
- Valeurs : Maintain=1, Stand=2, SitOnGround=4, Kneel=8, ReadyStance=16, SitOnChairLow=32, SitOnChairMedium=64, SitOnChairHigh=128, Sleep=256

### `WarbandSceneFlags` (Enumeration)
- Valeurs : DoNotInclude=1, HiddenUntilCollected=2, CannotBeSaved=4, AwardedAutomatically=8, IsDefault=16

### `WarbandScenePlacementType` (Enumeration)
- Valeurs : Character=0, Pet=1, Chair=2

### `WeaponSlot` (Enumeration)
- Valeurs : MainHand=0, OffHand=1, Ranged=2

### `WeatherType` (Enumeration)
- Valeurs : Clear=0, Rain=1, Snow=2, Sandstorm=3, Miscellaneous=4

### `WorldCursorAnchorType` (Enumeration)
- Valeurs : None=0, Default=1, Cursor=2, Nameplate=3

### `WorldElapsedTimerTypes` (Enumeration)
- Valeurs : None=0, ChallengeMode=1, ProvingGround=2

### `WorldTierDifficulty` (Enumeration)
- Valeurs : Normal=1, Heroic=2, Mythic=3

### `WoWClientCursorSize` (Enumeration)
- Valeurs : Standard=0, Medium=1, Large=2, ExtraLarge=3, Massive=4

