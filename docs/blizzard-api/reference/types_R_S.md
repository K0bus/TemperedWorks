---
title: Ref API - Types R-S
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `RafLinkType` (Enumeration)
- Valeurs : None=0, Recruit=1, Friend=2, Both=3

### `RaidAuraOrganizationType` (Enumeration)
- Valeurs : Legacy=0, BuffsTopDebuffsBottom=1, BuffsRightDebuffsLeft=2

### `RaidDispelDisplayType` (Enumeration)
- Valeurs : Disabled=0, DispellableByMe=1, DisplayAll=2

### `RaidDispelOverlayType` (Enumeration)
- Valeurs : Disabled=0, UseDebuffColor=1, UseBlack=2

### `RaidGroupDisplayType` (Enumeration)
- Valeurs : SeparateGroupsVertical=0, SeparateGroupsHorizontal=1, CombineGroupsVertical=2, CombineGroupsHorizontal=3

### `RaidMarkerConsts` (Constants)
- Constantes : 

### `RaidMarkerSpellids` (Enumeration)
- Valeurs : RaidMarker_0=84996, RaidMarker_1=84997, RaidMarker_2=84998, RaidMarker_3=84999, RaidMarker_4=85000, RaidMarker_5=171555, RaidMarker_6=171556, RaidMarker_7=171557

### `RcoCloseReason` (Enumeration)
- Valeurs : Fulfill=0, Expire=1, Cancel=2, Reject=3, GmCancel=4, CrafterFulfill=5, Invalid=6

### `RecentAlliesConsts` (Constants)
- Constantes : 

### `RecentAlliesInteractionCategoryFilter` (Enumeration)
- Valeurs : Professions=0, PvP=1, Raiding=2, Dungeons=3, Delves=4, Questing=5

### `RecentAllyPinResult` (Enumeration)
- Valeurs : Success=0, ServerError=1

### `RecipeRequirementType` (Enumeration)
- Valeurs : SpellFocus=0, Totem=1, Area=2

### `RecruitAFriendFailure` (Enumeration)
- Valeurs : Success=0, NotLinked=1, NotNow=2, NoTarget=3, NotInParty=4, SummonLevelMax=5, SummonCooldown=6, InsufExpanLvl=7, Offline=8, MapIncomingTransferNotAllowed=9, NotInClassic=10

### `RecruitAFriendRewardsVersion` (Enumeration)
- Valeurs : InvalidVersion=0, UnusedVersionOne=1, VersionTwo=2, VersionThree=3

### `RegisterAddonMessagePrefixResult` (Enumeration)
- Valeurs : Success=0, DuplicatePrefix=1, InvalidPrefix=2, MaxPrefixes=3

### `RegularReagentInfo` (Structure)
- Champs : reagent: CraftingReagent; quantity: number

### `RelativeContentDifficulty` (Enumeration)
- Valeurs : Trivial=0, Easy=1, Fair=2, Difficult=3, Impossible=4

### `ReleaseType` (Enumeration)
- Valeurs : Original=1, Classic=2

### `RenownRewardDisplayType` (Enumeration)
- Valeurs : None=0, Item=1, Spell=2, Mount=3, Transmog=4, TransmogSet=5, TransmogIllusion=6, Title=7, GarrFollower=8, Currency=9

### `RenownRewardsFlags` (Enumeration)
- Valeurs : Milestone=1, Capstone=2, Hidden=4, AccountUnlock=8

### `ReportEvidenceType` (Enumeration)
- Valeurs : Invalid=0, HouseScreenshot=1, HouseLayoutJson=2

### `ReportMajorCategory` (Enumeration)
- Valeurs : InappropriateCommunication=0, GameplaySabotage=1, Cheating=2, InappropriateName=3, InappropriateDecor=4, InappropriateBlueprint=5

### `ReportMinorCategory` (Enumeration)
- Valeurs : TextChat=1, Boosting=2, Spam=4, Afk=8, IntentionallyFeeding=16, BlockingProgress=32, Hacking=64, Botting=128, Advertisement=256, BTag=512, GroupName=1024, CharacterName=2048, GuildName=4096, Description=8192, Name=16384, HarmfulToMinors=32768, Disruption=65536, TerroristAndViolentExtremistContent=131072, ChildSexualExploitationAndAbuse=262144, NeighborhoodName=524288, HousingBlueprint=1048576

### `ReportSubComplaintTypes` (Enumeration)
- Valeurs : Inappropriate=0, Advertising=1

### `ReportThrottleType` (Enumeration)
- Valeurs : Invalid=0, General=1, Expensive=2

### `ReportType` (Enumeration)
- Valeurs : Chat=0, InWorld=1, ClubFinderPosting=2, ClubFinderApplicant=3, GroupFinderPosting=4, GroupFinderApplicant=5, ClubMember=6, GroupMember=7, Friend=8, Pet=9, BattlePet=10, Calendar=11, Mail=12, PvP=13, PvPScoreboard=14, PvPGroupMember=15, CraftingOrder=16, RecentAlly=17, HousingDecor=18, Neighborhood=19, NeighborhoodRoster=20, HousingBlueprint=21

### `RespecType` (Enumeration)
- Valeurs : Talents=0, Glyphs=1, SetPrimarySpecialization=2, PetTalents=3, Legacy=4, Specialization=5

### `RestrictionType` (Enumeration)
- Valeurs : Invalid=0, ServerExpansion=1, AccountExpansion=2, Achievement=3, Entitlement=4

### `RestrictPingsTo` (Enumeration)
- Valeurs : None=0, Lead=1, Assist=2, TankHealer=3

### `RetroactiveDecorRewardFlags` (Enumeration)
- Valeurs : None=0, AllCriteriaRequired=1

### `RolodexContactMigrationResult` (Enumeration)
- Valeurs : ContactAdded=0, ContactUpdated=1

### `RolodexContextLevelType` (Enumeration)
- Valeurs : None=0, Difficulty=1, KeystoneLevel=2, DelveTier=3

### `RolodexDbFlags` (Enumeration)
- Valeurs : None=0, PromotedFromContact=1

### `RolodexType` (Enumeration)
- Valeurs : None=0, PartyMember=1, RaidMember=2, Trade=3, Whisper=4, PublicOrderFilledByOther=5, PublicOrderFilledByYou=6, PersonalOrderFilledByOther=7, PersonalOrderFilledByYou=8, GuildOrderFilledByOther=9, GuildOrderFilledByYou=10, CreatureKill=11, CompleteDungeon=12, KillRaidBoss=13, KillLfrBoss=14, CompleteDelve=15, CompleteArena=16, CompleteBg=17, Duel=18, PetBattle=19, PvPKill=20, LegacyFriend=23

### `RolodexTypeFlags` (Enumeration)
- Valeurs : None=0, HiddenFromHistory=1

### `RoomConnectionType` (Enumeration)
- Valeurs : None=0, All=1

### `RoomOptionInfo` (Structure)
- Champs : roomName: cstring; roomID: number; learned: bool; numOwned: number

### `RuneforgeItemPreviewInfo` (Structure)
- Champs : itemGUID: WOWGUID; itemLevel: number; itemName: string

### `RuneforgeLegendaryComponentInfo` (Structure)
- Champs : powerID: number; modifiers: table<number>

### `RuneforgeLegendaryCraftDescription` (Structure)
- Champs : baseItem: ItemLocation; runeforgePowerID: number; modifiers: table<number>

### `RuneforgePower` (Structure)
- Champs : runeforgePowerID: number; state: RuneforgePowerState; name: cstring; descriptionSpellID: number; description: string; source: cstring?; iconFileID: fileID; specName: cstring?; matchesSpec: bool; matchesCovenant: bool; covenantID: number?; slots: table<cstring>

### `RuneforgePowerFilter` (Enumeration)
- Valeurs : All=0, Relevant=1, Available=2, Unavailable=3

### `RuneforgePowerState` (Enumeration)
- Valeurs : Available=0, Unavailable=1, Invalid=2

### `ScreenLocationType` (Enumeration)
- Valeurs : Center=0, Left=1, Right=2, Top=3, Bottom=4, TopLeft=5, TopRight=6, LeftOutside=7, RightOutside=8, LeftRight=9, TopBottom=10, LeftRightOutside=11

### `ScreenshotSource` (Enumeration)
- Valeurs : Automatic=0, PlayerReport=1, Cheat=2

### `ScriptBindingType` (Enumeration)
- Valeurs : Postcall=2, Precall=0, Extrinsic=1

### `ScriptObject` (Structure)

### `ScriptObjectAccessRestriction` (Enumeration)
- Valeurs : DenyTaintedAccessWhenAurasAreSecret=1

### `ScriptObjectMetatable` (Enumeration)
- Valeurs : Public=0, Forbidden=1

### `ScriptObjectPartition` (Enumeration)
- Valeurs : Public=0, Forbidden=1

### `ScriptObjectPropagationPath` (Enumeration)
- Valeurs : Hierarchy=0, Layout=1

### `ScrubStringFlags` (Enumeration)
- Valeurs : None=0, TruncateNewLines=1, AllowBarCodes=2, StripControlCodes=4

### `SdToggleUsageLocation` (Enumeration)
- Valeurs : BeforeLogin=0, CharacterCreation=1, BarberShop=2, OptionsMenu=3

### `SeasonID` (Enumeration)
- Valeurs : NoSeason=0, SeasonOfMastery=1, SeasonOfDiscovery=2, Hardcore=3, Fresh=11, FreshHardcore=12

### `SecondsFormatterAbbreviation` (Enumeration)
- Valeurs : None=0, Truncate=1, OneLetter=2

### `SecondsFormatterInterval` (Enumeration)
- Valeurs : Seconds=0, Minutes=1, Hours=2, Days=3

### `SecondsFormatterIntervalWhitespace` (Enumeration)
- Valeurs : Preserve=0, Strip=1, StripIgnoreLocale=2

### `SecondsFormatterRounding` (Enumeration)
- Valeurs : RoundUp=0, Truncate=1

### `SecrecyLevel` (Enumeration)
- Valeurs : NeverSecret=0, AlwaysSecret=1, ContextuallySecret=2

### `SecretAspect` (Enumeration)
- Valeurs : ObjectDebug=1, ObjectName=1, ObjectType=1, ObjectSecrets=1, ObjectSecurity=1, Attributes=1, Hierarchy=1, ID=2, Toplevel=4, Text=8, SecureText=16, Shown=32, Scale=64, Alpha=128, FrameLevel=256, ScrollRange=512, Cursor=1024, VertexColor=2048, Desaturation=4096, TexCoords=8192, BarValue=16384, Cooldown=32768, Rotation=65536, MinimumWidth=131072, Padding=262144, CooldownStyle=524288, TooltipTexture=1048576, ButtonState=2097152, ScrollOffset=4194304, RadialProgress=8388608, FrameStrata=16777216

### `SendAddonMessageResult` (Enumeration)
- Valeurs : Success=0, InvalidPrefix=1, InvalidMessage=2, AddonMessageThrottle=3, InvalidChatType=4, NotInGroup=5, TargetRequired=6, InvalidChannel=7, ChannelThrottle=8, GeneralError=9, NotInGuild=10, AddOnMessageLockdown=11, TargetOffline=12

### `SendReportResult` (Enumeration)
- Valeurs : Success=0, GeneralError=1, TooManyReports=2, RequiresChatLine=3, RequiresChatLineOrVoice=4, RequiresScreenshot=5

### `SharedStringFlag` (Enumeration)
- Valeurs : InternalOnly=1

### `SimpleOrderStatus` (Enumeration)
- Valeurs : Invalid=0, Creating=1, InProgress=2, Success=3, Failed=4

### `SkinningState` (Enumeration)
- Valeurs : None=0, Reserved=1, Skinning=2, Looting=3, Skinned=4

### `SleevesGeoRange` (Enumeration)
- Valeurs : None=0, Default=1, Flared=2, Puffy=3, PandaCollar=4

### `SlotRegion` (Enumeration)
- Valeurs : Invalid=0, PlayerEquip=1, PlayerBags=2, PlayerInv=3, CharacterBank=4, AccountBank=5

### `SlotRegionMask` (Enumeration)
- Valeurs : Invalid=1, PlayerEquip=2, PlayerBags=4, PlayerInv=8, CharacterBank=16, AccountBank=64

### `SocialWhoOrigin` (Enumeration)
- Valeurs : Unknown=0, Social=1, Chat=2, Item=3

### `SoftTargetEnableFlags` (Enumeration)
- Valeurs : None=0, Gamepad=1, Kbm=2, Any=3

### `SortPlayersBy` (Enumeration)
- Valeurs : Role=0, Group=1, Alphabetical=2

### `SoulbindConduitFlags` (Enumeration)
- Valeurs : VisibleToGetallsoulbindconduitScript=1

### `SoulbindConduitInstallResult` (Enumeration)
- Valeurs : Success=0, InvalidItem=1, InvalidConduit=2, InvalidTalent=3, DuplicateConduit=4, ForgeNotInProximity=5, SocketNotEmpty=6

### `SoulbindConduitTransactionType` (Enumeration)
- Valeurs : Install=0, Uninstall=1

### `SoulbindConduitType` (Enumeration)
- Valeurs : Finesse=0, Potency=1, Endurance=2, Flex=3

### `SoulbindNodeState` (Enumeration)
- Valeurs : Unavailable=0, Unselected=1, Selectable=2, Selected=3

### `SpecGroup` (Enumeration)
- Valeurs : Primary=0, Secondary=1

### `SpecializationCurrencyInfo` (Structure)
- Champs : numAvailable: number; currencyName: cstring

### `SpecializationSpellsFlag` (Enumeration)
- Valeurs : DevOnly=1

### `SpecializationTabInfo` (Structure)
- Champs : enabled: bool = True; errorReason: cstring

### `SpecPerkInfo` (Structure)
- Champs : perkID: number; isMajorPerk: bool

### `SpellAuraVisibilityType` (Enumeration)
- Valeurs : RaidInCombat=0, RaidOutOfCombat=1, EnemyTarget=2

### `SpellBookItemType` (Enumeration)
- Valeurs : None=0, Spell=1, FutureSpell=2, PetAction=3, Flyout=4

### `SpellBookSkillLineIndex` (Enumeration)
- Valeurs : General=1, Class=2, MainSpec=3, OffSpecStart=4

### `SpellBookSpellBank` (Enumeration)
- Valeurs : Player=0, Pet=1

### `SpellBookSpellIDs` (Constants)
- Constantes : 

### `SpellChargeInfo` (Structure)
- Champs : currentCharges: number; maxCharges: number; cooldownStartTime: number; cooldownDuration: number; chargeModRate: number; isActive: bool

### `SpellCooldownConsts` (Constants)
- Constantes : 

### `SpellCooldownInfo` (Structure)
- Champs : startTime: number; duration: number; isEnabled: bool; isActive: bool; modRate: number; activeCategory: number?; timeUntilEndOfStartRecovery: number?; isOnGCD: bool?

### `SpellDiminishCategory` (Enumeration)
- Valeurs : Root=0, Taunt=1, Stun=2, AoEKnockback=3, Incapacitate=4, Disorient=5, Silence=6, Disarm=7

### `SpellDiminishRuleset` (Enumeration)
- Valeurs : None=0, PvE=1, PvP=2

### `SpellDisplayBorderColor` (Enumeration)
- Valeurs : None=0, Black=1, White=2, Red=3, Yellow=4, Orange=5, Purple=6, Green=7, Blue=8

### `SpellLossOfControlInfo` (Structure)
- Champs : startTime: number; duration: number; modRate: number; isActive: bool; shouldReplaceNormalCooldown: bool

### `SpellPowerCostInfo` (Structure)
- Champs : type: PowerType; name: string; cost: number; minCost: number; costPercent: number; costPerSec: number; requiredAuraID: number; hasRequiredAura: bool

### `SplashScreenType` (Enumeration)
- Valeurs : WhatsNew=0, SeasonRollOver=1

### `StableResult` (Enumeration)
- Valeurs : MaxSlots=0, InsufficientFunds=1, NotStableMaster=2, InvalidSlot=3, NoPet=4, AlreadyStabled=5, AlreadySummoned=6, NotFound=7, StableSuccess=8, UnstableSuccess=9, ReviveSuccess=10, CantControlExotic=11, InternalError=12, CheckForLuaHack=13, BuySlotSuccess=14, FavoriteToggle=15, PetRenamed=16

### `StartTimerType` (Enumeration)
- Valeurs : PvPBeginTimer=0, ChallengeModeCountdown=1, PlayerCountdown=2, PlunderstormCountdown=3

### `StatusBarFillStyle` (Enumeration)
- Valeurs : Standard=0, StandardNoRangeFill=1, Center=2, Reverse=3

### `StatusBarInterpolation` (Enumeration)
- Valeurs : Immediate=0, ExponentialEaseOut=1

### `StatusBarRenderMode` (Enumeration)
- Valeurs : Linear=0, Radial=1

### `StatusBarTimerDirection` (Enumeration)
- Valeurs : ElapsedTime=0, RemainingTime=1

### `SubcontainerType` (Enumeration)
- Valeurs : Bag=0, Equipped=1, Bankgeneric=2, Bankbag=3, Mail=4, Auction=5, Keyring=6, GuildBank0=7, GuildBank1=8, GuildBank2=9, GuildBank3=10, GuildBank4=11, GuildBank5=12, GuildOverflow=13, Equipablespells=14, CurrencytokenOboslete=15, GuildBank6=16, GuildBank7=17, GuildBank8=18, GuildBank9=19, GuildBank10=20, GuildBank11=21, Reagentbank=22, Childequipmentstorage=23, Quarantine=24, CreatedImmediately=25, BuybackSlots=26, CachedReward=27, EquippedBags=28, EquippedProfession1=29, EquippedProfession2=30, EquippedCooking=31, EquippedFishing=32, EquippedReagentbag=33, CraftingOrder=34, CraftingOrderReagents=35, AccountBankTabs=36, CurrencyTransfer=37, CharacterBankTabs=38, HousingDecorConversion=39, Reserved=40

### `SummonReason` (Enumeration)
- Valeurs : Spell=0, Scenario=1

### `SuperTrackingMapPinType` (Enumeration)
- Valeurs : AreaPOI=0, QuestOffer=1, TaxiNode=2, DigSite=3, HousingPlot=4

### `SuperTrackingType` (Enumeration)
- Valeurs : Quest=0, UserWaypoint=1, Corpse=2, Scenario=3, Content=4, PartyMember=5, MapPin=6, Vignette=7

### `SurveyDeliveryFlags` (Enumeration)
- Valeurs : None=0, EncounterSucccessOnly=1, PvPRatedOnly=2, PvPUnratedOnly=4, PvPWinOnly=8, PvPLossOnly=16

### `SurveyDeliveryMoment` (Enumeration)
- Valeurs : Login=0, ProfessionTable=1, QuestTurnIn=2, ChestLooted=3, MythicPlusCompleted=4, EncounterEnd=5, AchievementCompleted=6, BattlegroundEnd=7

