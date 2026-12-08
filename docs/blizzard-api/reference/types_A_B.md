---
title: Ref API - Types A-B
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `AbbreviationDataError` (Enumeration)
- Valeurs : InvalidBreakpoint=1, InvalidSignificandDivisor=2, InvalidFractionDivisor=4, NotMultipleOfTen=8

### `AccountCurrencyTransferResult` (Enumeration)
- Valeurs : Success=0, InvalidCharacter=1, CharacterLoggedIn=2, InsufficientCurrency=3, MaxQuantity=4, InvalidCurrency=5, NoValidSourceCharacter=6, ServerError=7, CannotUseCurrency=8, TransactionInProgress=9, CurrencyTransferDisabled=10

### `AccountData` (Enumeration)
- Valeurs : Config=0, Config2=1, Bindings=2, Bindings2=3, Macros=4, Macros2=5, UILayout=6, ChatSettings=7, TtsSettings=8, TtsSettings2=9, FlaggedIDs=10, FlaggedIDs2=11, ClickBindings=12, UIEditModeAccount=13, UIEditModeChar=14, FrontendChatSettings=15, CharacterListOrder=16, CooldownManager=17, CooldownManager2=18, Shop2PendingOrders=19

### `AccountDataUpdateStatus` (Enumeration)
- Valeurs : Success=0, Failed=1, Corrupt=2, Toobig=3

### `AccountExportResult` (Enumeration)
- Valeurs : Success=0, UnknownError=1, Cancelled=2, ShuttingDown=3, TimedOut=4, NoAccountFound=5, RequestedInvalidCharacter=6, RpcError=7, FileInvalid=8, FileWriteFailed=9, Unavailable=10, AlreadyInProgress=11, FailedToLockAccount=12, FailedToGenerateFile=13

### `AccountGetListRequestType` (Enumeration)
- Valeurs : None=0, Battlepets=1

### `AccountSequenceCacheType` (Enumeration)
- Valeurs : Invalid=0, Local=1, HouseDecor=2

### `AccountTransType` (Enumeration)
- Valeurs : ProxyForwarder=0, Purchase=1, Distribution=2, Battlepet=3, Achievements=4, Criteria=5, Mounts=6, Characters=7, Purchases=8, ArchivedPurchases=9, Distributions=10, CurrencyCaps=11, QuestLog=12, CriteriaNotif=13, Settings=14, FixedLicense=15, AddLicense=16, ItemCollections=17, AuctionableToken=18, ConsumableToken=19, VasTransaction=20, Productitem=21, TrialBoostHistory=22, TrialBoostHistories=23, QuestCriteria=24, BattlenetAccount=25, AccountCurrencies=26, RafRecruiterAcceptances=27, RafFriendMonth=28, RafReward=29, DynamicCriteria=30, RafActivity=31, CreateOrderInfo=32, ProxyHonorInitialConversion=33, ProxyCreateAccountHonor=34, ProxyValidateAccountHonor=35, ProxyGmSetHonor=36, ProxyGenerateBpayID=37, AccountNotifications=38, PerkItemHold=39, PerkPendingRewards=40, PerkPastRewards=41, PerkTransaction=42, OutstandingRpc=43, LoadWowlabs=44, UpgradeAccount=45, GetOrderStatusByPurchaseID=46, Items=47, BankTab=48, Factions=49, BitVectors=50, CombinedQuestLog=51, PlayerDataElements=52, CharacterDataMerge=53, AccountStore=54, WarbandGroups=55, Mapping=56, CharacterItems=57, CurrencyTransferLog=58, LgVendorPurchase=59, SaveWarbandGroups=60, Profile=61, WarbandSceneCollection=62, EventRecords=63, HousingItem=64, TransmogOutfitCollection=65, HouseInitiativeFavor=66

### `ActionBarOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `ActionBarVisibleSetting` (Enumeration)
- Valeurs : Always=0, InCombat=1, OutOfCombat=2, Hidden=3

### `ActionUsableState` (Structure)
- Champs : slot: luaIndex; usable: bool; noMana: bool

### `AddOnEnableState` (Enumeration)
- Valeurs : None=0, Some=1, All=2

### `AddonMessageParams` (Structure)
- Champs : prefix: cstring; message: cstring; chatType: cstring?; target: cstring?

### `AddOnPerformanceMessageType` (Enumeration)
- Valeurs : SpecificAddOnChatWarning=0, SpecificAddOnErrorDialog=1, OverallAddOnErrorDialog=2

### `AddOnProfilerMetric` (Enumeration)
- Valeurs : SessionAverageTime=0, RecentAverageTime=1, EncounterAverageTime=2, LastTime=3, PeakTime=4, CountTimeOver1Ms=5, CountTimeOver5Ms=6, CountTimeOver10Ms=7, CountTimeOver50Ms=8, CountTimeOver100Ms=9, CountTimeOver500Ms=10, CountTimeOver1000Ms=11

### `AddOnRestrictionState` (Enumeration)
- Valeurs : Inactive=0, Activating=1, Active=2

### `AddOnRestrictionType` (Enumeration)
- Valeurs : Combat=0, Encounter=1, ChallengeMode=2, PvPMatch=3, Map=4, Chat=5

### `AddOnSecurityStatus` (Enumeration)
- Valeurs : Secure=0, Insecure=1, Banned=2, NotAvailable=3

### `AddPrivateAuraAnchorArgs` (Structure)
- Champs : unitToken: cstring; auraIndex: number; parent: SimpleFrame; showCooldownFrame: bool = False; showCooldownEdge: bool = False; showCountdownNumbers: bool = False; showDispelIcon: bool = False; isContainer: bool = False; iconInfo: PrivateAuraIconInfo?; durationAnchor: AnchorBinding?

### `AddSoulbindConduitReason` (Enumeration)
- Valeurs : None=0, Cheat=1, SpellEffect=2, Upgrade=3

### `AnchorBinding` (Structure)
- Champs : point: FramePoint; relativeTo: ScriptRegion; relativePoint: FramePoint; offsetX: uiUnit; offsetY: uiUnit

### `AppearanceSourceInfo` (Structure)
- Champs : visualID: number; sourceID: number; isCollected: bool; itemID: number; itemModID: number; invType: luaIndex = 0; categoryID: TransmogCollectionType = None; playerCanCollect: bool; isValidSourceForPlayer: bool; canDisplayOnPlayer: bool; inventorySlot: number?; sourceType: luaIndex?; name: string?; quality: number?; useError: string?; useErrorType: TransmogUseErrorType?; meetsTransmogPlayerCondition: bool?; isHideVisual: bool?; isValidForEquippedItem: bool?

### `ArrowCalloutDirection` (Enumeration)
- Valeurs : Up=0, Down=1, Left=2, Right=3

### `ArrowCalloutType` (Enumeration)
- Valeurs : None=0, Generic=1, WorldLootObject=2, Tutorial=3, WidgetContainerNoBorder=4

### `AssistActionType` (Enumeration)
- Valeurs : None=0, LoungingPlayer=1, GraveMarker=2, PlacedVo=3, PlayerGuardian=4, PlayerSlayer=5, CapturedBuff=6

### `AuctionConstants` (Constants)
- Constantes : 

### `AuctionHouseCommoditySortOrder` (Enumeration)
- Valeurs : UnitPrice=0, Quantity=1

### `AuctionHouseError` (Enumeration)
- Valeurs : NotEnoughMoney=0, HigherBid=1, BidIncrement=2, BidOwn=3, ItemNotFound=4, RestrictedAccountTrial=5, HasRestriction=6, IsBusy=7, Unavailable=8, ItemHasQuote=9, DatabaseError=10, MinBid=11, NotEnoughItems=12, RepairItem=13, UsedCharges=14, QuestItem=15, BoundItem=16, ConjuredItem=17, LimitedDurationItem=18, IsBag=19, EquippedBag=20, WrappedItem=21, LootItem=22, DoubleBid=23, FavoritesMaxed=24, ItemNotAvailable=25, ItemBoundToAccountUntilEquip=26

### `AuctionHouseExtraColumn` (Enumeration)
- Valeurs : None=0, Ilvl=1, Slots=2, Level=3, Skill=4

### `AuctionHouseFilter` (Enumeration)
- Valeurs : None=0, UncollectedOnly=1, UsableOnly=2, CurrentExpansionOnly=3, UpgradesOnly=4, ExactMatch=5, PoorQuality=6, CommonQuality=7, UncommonQuality=8, RareQuality=9, EpicQuality=10, LegendaryQuality=11, ArtifactQuality=12, LegendaryCraftedItemOnly=13

### `AuctionHouseItemSortOrder` (Enumeration)
- Valeurs : Bid=0, Buyout=1

### `AuctionHouseNotification` (Enumeration)
- Valeurs : BidPlaced=0, AuctionRemoved=1, AuctionWon=2, AuctionOutbid=3, AuctionSold=4, AuctionExpired=5

### `AuctionHouseSortOrder` (Enumeration)
- Valeurs : Price=0, Name=1, Level=2, Bid=3, Buyout=4, TimeRemaining=5

### `AuctionHouseTimeLeftBand` (Enumeration)
- Valeurs : Short=0, Medium=1, Long=2, VeryLong=3

### `AuraFrameIconDirection` (Enumeration)
- Valeurs : Down=0, Up=1, Left=0, Right=1

### `AuraFrameIconWrap` (Enumeration)
- Valeurs : Down=0, Up=1, Left=0, Right=1

### `AuraFrameOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `AuraFrameVisibleSetting` (Enumeration)
- Valeurs : Always=0, InCombat=1, Hidden=2

### `AutoCompleteEntryFlag` (Enumeration)
- Valeurs : InGroup=1, InGuild=2, Friend=4, Bnet=8, InteractedWith=16, Online=32, InAOI=64, AccountCharacter=128, RecentPlayer=256

### `AutoCompletePriority` (Enumeration)
- Valeurs : Other=0, Interacted=1, InGroup=2, Guild=3, Friend=4, AccountCharacter=5, AccountCharacterSameRealm=6

### `AvgItemLevelCategories` (Enumeration)
- Valeurs : Base=0, EquippedBase=1, EquippedEffective=2, PvP=3, PvPWeighted=4, EquippedEffectiveWeighted=5

### `AzeriteEssenceSlot` (Enumeration)
- Valeurs : MainSlot=0, PassiveOneSlot=1, PassiveTwoSlot=2, PassiveThreeSlot=3

### `BagFlag` (Enumeration)
- Valeurs : DontFindStack=1, AlreadyOwner=2, AlreadyBound=4, Swap=8, BagIsEmpty=16, LookInInventory=32, IgnoreBoundItemCheck=64, StackOnly=128, RecurseQuivers=256, IgnoreBankcheck=512, AllowBagsInNonBagSlots=1024, PreferQuivers=2048, SwapBags=4096, IgnoreExisting=8192, AllowPartialStack=16384, LookInCharacterBankOnly=32768, AllowBuyback=65536, IgnorePetBankcheck=131072, PreferPriorityBags=262144, PreferNeutralPriorityBags=524288, AsymmetricSwap=1048576, PreferReagentBags=2097152, IgnoreReagentBags=8388608, LookInAccountBankOnly=16777216, HasRefund=33554432, SkipValidCountCheck=67108864, AllowSoulboundItemInAccountBank=134217728

### `BagIndex` (Enumeration)
- Valeurs : Accountbanktab=-3, Characterbanktab=-2, Keyring=-1, Backpack=0, Bag_1=1, Bag_2=2, Bag_3=3, Bag_4=4, ReagentBag=5, CharacterBankTab_1=6, CharacterBankTab_2=7, CharacterBankTab_3=8, CharacterBankTab_4=9, CharacterBankTab_5=10, CharacterBankTab_6=11, CharacterBankTab_7=12, CharacterBankTab_8=13, CharacterBankTab_9=14, AccountBankTab_1=15, AccountBankTab_2=16, AccountBankTab_3=17, AccountBankTab_4=18, AccountBankTab_5=19, AccountBankTab_6=20, AccountBankTab_7=21, AccountBankTab_8=22, AccountBankTab_9=23

### `BagsDirection` (Enumeration)
- Valeurs : Left=0, Right=1, Up=0, Down=1

### `BagSlotFlags` (Enumeration)
- Valeurs : DisableAutoSort=1, ClassEquipment=2, ClassConsumables=4, ClassProfessionGoods=8, ClassJunk=16, ClassQuestItems=32, ExcludeJunkSell=64, ClassReagents=128, ExpansionCurrent=256, ExpansionLegacy=512

### `BagsOrientation` (Enumeration)
- Valeurs : Horizontal=0, Vertical=1

### `BalanceType` (Enumeration)
- Valeurs : None=-1, Eclipse=0

### `BankTabFlags` (Enumeration)
- Valeurs : AllowMissingBag=1

### `BankType` (Enumeration)
- Valeurs : Character=0, Guild=1, Account=2

### `BattleNetFriendLevel` (Enumeration)
- Valeurs : BattleTag=1, RealID=2, Title=3

### `BattleNetFriendTag` (Enumeration)
- Valeurs : Professions=0, PvP=1, Raiding=2, Dungeons=3, Delves=4, Questing=5, Roleplaying=6, DamagerRole=7, HealerRole=8, TankRole=9

### `BattlePetAction` (Enumeration)
- Valeurs : None=0, Ability=1, SwitchPet=2, Trap=3, Skip=4

### `BattlePetBreedQuality` (Enumeration)
- Valeurs : Poor=0, Common=1, Uncommon=2, Rare=3, Epic=4, Legendary=5

### `BattlePetOwner` (Enumeration)
- Valeurs : Weather=0, Ally=1, Enemy=2

### `BattlePetSources` (Enumeration)
- Valeurs : Drop=0, Quest=1, Vendor=2, Profession=3, WildPet=4, Achievement=5, WorldEvent=6, Promotion=7, Tcg=8, PetStore=9, Discovery=10, TradingPost=11

### `BnetAccountFlag` (Enumeration)
- Valeurs : None=0, BattlePetTrainer=1, RafVeteranNotified=2, TwitterLinked=4, TwitterHasTempSecret=8, Employee=16, EmployeeFlagIsManual=32, AccountQuestBitFixUp=64, AchievementsToBi=128, InvalidTransmogsFixUp=256, InvalidTransmogsFixUp2=512, GdprErased=1024, DarkRealmLightCopy=2048, QuestLogFlagsFixUp=4096, WasSecured=8192, LockedForExport=16384, CanBuyAhGameTimeTokens=32768, PetAchievementFixUp=65536, IsLegacy=131072, CataLegendaryMountChecked=262144, CataLegendaryMountObtained=524288, MopQuestLogFlagsFixUp=1048576, Unused=2097152

### `BonusStatIndex` (Enumeration)
- Valeurs : Mana=0, Health=1, Endurance=2, Agility=3, Strength=4, Intellect=5, Spirit=6, Stamina=7, Energy=8, Rage=9, Focus=10, WeaponSkillRating=11, DefenseSkillRating=12, DodgeRating=13, ParryRating=14, BlockRating=15, HitMeleeRating=16, HitRangedRating=17, HitSpellRating=18, CritMeleeRating=19, CritRangedRating=20, CritSpellRating=21, Corruption=22, CorruptionResistance=23, ModifiedCraftingStat_1=24, ModifiedCraftingStat_2=25, CritTakenRangedRatingObsolete=26, CritTakenSpellRatingObsolete=27, HasteMeleeRatingObsolete=28, HasteRangedRatingObsolete=29, HasteSpellRatingObsolete=30, HitRating=31, CritRating=32, HitTakenRatingObsolete=33, CritTakenRatingObsolete=34, ResilienceRating=35, HasteRating=36, ExpertiseRating=37, AttackPower=38, RangedAttackPower=39, Versatility=40, SpellHealingDone=41, SpellDamageDone=42, ManaRegeneration=43, ArmorPenetrationRating=44, SpellPower=45, HealthRegen=46, SpellPenetration=47, BlockValue=48, MasteryRating=49, ExtraArmor=50, FireResistance=51, FrostResistance=52, HolyResistance=53, ShadowResistance=54, NatureResistance=55, ArcaneResistance=56, PvPPower=57, CombatRatingUnused_0=58, CombatRatingUnused_2=59, CombatRatingUnused_3=60, CombatRatingSpeed=61, CombatRatingLifesteal=62, CombatRatingAvoidance=63, CombatRatingSturdiness=64, CombatRatingUnused_7=65, CombatRatingUnused_27=66, CombatRatingUnused_9=67, CombatRatingUnused_10=68, CombatRatingUnused_11=69, CombatRatingUnused_12=70, AgilityOrStrengthOrIntellect=71, AgilityOrStrength=72, AgilityOrIntellect=73, StrengthOrIntellect=74, ProfessionInspiration=75, ProfessionResourcefulness=76, ProfessionFinesse=77, ProfessionDeftness=78, ProfessionPerception=79, ProfessionCraftingSpeed=80, ProfessionMulticraft=81, ProfessionIngenuity=82, PhysicalDamageDone=83, HolyDamageDone=84, FireDamageDone=85, NatureDamageDone=86, FrostDamageDone=87, ShadowDamageDone=88, ArcaneDamageDone=89, TwohandedAxesSkill=90, TwohandedMacesSkill=91, TwohandedSwordsSkill=92, AxesSkill=93, BowsSkill=94, CrossbowsSkill=95, DaggersSkill=96, DualWieldSkill=97, FistWeaponsSkill=98, GunsSkill=99, MacesSkill=100, PolearmsSkill=101, StavesSkill=102, SwordsSkill=103, ThrownSkill=104, WandsSkill=105, AlchemySkill=106, BlacksmithingSkill=107, EnchantingSkill=108, EngineeringSkill=109, JewelcraftingSkill=110, LeatherworkingSkill=111, HerbalismSkill=112, MiningSkill=113, SkinningSkill=114, CookingSkill=115, FirstAidSkill=116, FishingSkill=117, TailoringSkill=118, FirePenetration=119, NaturePenetration=120, FrostPenetration=121, ShadowPenetration=122, ArcanePenetration=123, SpellResistanceAllSchools=124, AttackPowerVsHumanoid=125, AttackPowerVsElemental=126, AttackPowerVsDemon=127, AttackPowerVsUndead=128, AttackPowerVsDragonkin=129, AttackPowerVsGiant=130, AttackPowerVsBeast=131, AttackPowerVsMechanical=132, SpellDamageVsHumanoid=133, SpellDamageVsElemental=134, SpellDamageVsDemon=135, SpellDamageVsUndead=136, SpellDamageVsDragonkin=137, SpellDamageVsGiant=138, SpellDamageVsBeast=139, SpellDamageVsMechanical=140, Reserved_141=141

### `BountyInfo` (Structure)
- Champs : questID: number; factionID: number; icon: fileID; numObjectives: number; turninRequirementText: cstring?

### `BreakType` (Enumeration)
- Valeurs : Character=0, Word=1, Sentence=2, Line=3

### `BulkPurchaseResult` (Enumeration)
- Valeurs : ResultOk=0, ResultInProgress=1, ResultPartialSuccess=2, ResultFailed=3, ResultTooManyProducts=4, ResultSystemDisabled=5, ResultInsufficientFunds=6, ResultPurchaseTimeout=7

### `BulkPurchaseStatus` (Enumeration)
- Valeurs : PlacingOrders=0, PurchasesPending=1, FetchEntitlements=2, Done=3, Failed=4

### `BulkRefundResult` (Enumeration)
- Valeurs : ResultOk=0, ResultFailed=1, ResultInvalidRequest=2, ResultRefundWindowExpired=3, ResultSystemDisabled=4, ResultTimeout=5

