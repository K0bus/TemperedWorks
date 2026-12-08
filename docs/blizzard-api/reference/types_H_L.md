---
title: Ref API - Types H-L
type: reference
tags: [blizzard-api, reference, generated, types]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Enumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]].

### `HolidayCalendarFlags` (Enumeration)
- Valeurs : Alliance=1, Horde=2

### `HolidayFlags` (Enumeration)
- Valeurs : IsRegionwide=1, DontShowInCalendar=2, DontDisplayEnd=4, DontDisplayBanner=8, NotAvailableClientSide=16, DurationUseMinutes=32, BeginEventOnlyOnStageChange=64, StagesUseDatetimes=128

### `HouseEditingContext` (Enumeration)
- Valeurs : None=0, Decor=1, Room=2, Fixture=3

### `HouseEditorMode` (Enumeration)
- Valeurs : None=0, BasicDecor=1, ExpertDecor=2, Layout=3, Customize=4, Cleanup=5, ExteriorCustomization=6

### `HouseExteriorSizeOption` (Structure)
- Champs : size: HousingFixtureSize; name: cstring; isLocked: bool

### `HouseExteriorSizeOptionsInfo` (Structure)
- Champs : selectedSize: HousingFixtureSize; options: table<HouseExteriorSizeOption>

### `HouseExteriorTypeOption` (Structure)
- Champs : houseExteriorTypeID: number; name: cstring; isLocked: bool; isInvalid: bool; reasonString: cstring

### `HouseExteriorTypeOptionsInfo` (Structure)
- Champs : selectedExteriorType: number; options: table<HouseExteriorTypeOption>

### `HouseExteriorWMODataFlags` (Enumeration)
- Valeurs : None=0, UnlockedByDefault=1, AllowedInHordeNeighborhoods=2, AllowedInAllianceNeighborhoods=4, HiddenUnlessOwned=8

### `HouseFinderSuggestionReason` (Enumeration)
- Valeurs : None=0, Owner=1, CharterInvite=2, Guild=4, BNetFriends=8, PartySync=16, Random=32, HomeOwner=64, Relinquished=128

### `HouseholdMemberInfo` (Structure)
- Champs : characterName: string; classID: number

### `HouseInfo` (Structure)
- Champs : plotID: number; houseName: string?; ownerName: string?; plotCost: number?; neighborhoodName: string?; moveOutTime: time_t?; plotReserved: bool?; neighborhoodGUID: WOWGUID?; houseGUID: WOWGUID?

### `HouseLevelFavor` (Structure)
- Champs : houseGUID: WOWGUID?; houseLevel: number; houseFavor: number

### `HouseLevelInfo` (Structure)
- Champs : level: number; interiorDecorPlacementBudget: number; exteriorDecorPlacementBudget: number; roomPlacementBudget: number; exteriorFixtureBudget: number

### `HouseLevelReward` (Structure)
- Champs : type: HouseLevelRewardType; asset: ModelAsset?; iconTexture: FileAsset?; iconAtlas: textureAtlas?; objectName: string?; tooltipText: string?; valueType: HouseLevelRewardValueType?; oldValue: number?; newValue: number?

### `HouseLevelRewardType` (Enumeration)
- Valeurs : Value=0, Object=1

### `HouseLevelRewardValueType` (Enumeration)
- Valeurs : ExteriorDecor=0, InteriorDecor=1, Rooms=2, Fixtures=3

### `HouseOwnerCharacterInfo` (Structure)
- Champs : characterName: string; classID: number; error: HouseOwnerError; playerGUID: WOWGUID

### `HouseOwnerError` (Enumeration)
- Valeurs : None=0, Faction=1, Guild=2, GenericPermission=3

### `HouseVisitType` (Enumeration)
- Valeurs : Unknown=0, Friend=1, Guild=2, Party=3

### `HousingBlueprintBudgetEntry` (Structure)
- Champs : budgetType: HousingBudgetType; cost: number; max: number?; current: number?

### `HousingBlueprintBudgetInfo` (Structure)
- Champs : exteriorBudgets: table<HousingBlueprintBudgetEntry>; interiorBudgets: table<HousingBlueprintBudgetEntry>

### `HousingBlueprintCollection` (Structure)
- Role : List of Blueprints, separated into like groups
- Champs : groups: table<HousingBlueprintGroup>

### `HousingBlueprintContentEntry` (Structure)
- Role : A single specific object that makes up a Blueprint's contents
- Champs : contentType: HousingBlueprintContentType; recordID: number; name: string; total: number = 0; numMissing: number = 0; invalid: bool = False; tooltip: string?

### `HousingBlueprintContentGroup` (Structure)
- Role : Group of entries of one specific type of object within a Blueprint
- Champs : contentType: HousingBlueprintContentType; entries: table<HousingBlueprintContentEntry>

### `HousingBlueprintContentInfo` (Structure)
- Champs : shareCode: string; targetHouseGUID: WOWGUID?; budgetInfo: HousingBlueprintBudgetInfo; contentGroups: table<HousingBlueprintContentGroup>; unmetRequirementFlags: HousingBlueprintUnmetRequirementFlags; blockingRequirementFlags: HousingBlueprintUnmetRequirementFlags

### `HousingBlueprintContentType` (Enumeration)
- Valeurs : None=0, HouseType=1, Room=2, Decor=3, Dye=4, Fixture=5, Other=6

### `HousingBlueprintFlag` (Enumeration)
- Valeurs : None=0, AutomaticBackup=1

### `HousingBlueprintGroup` (Structure)
- Role : Group of Blueprints of the same or similar types
- Champs : name: cstring; entries: table<HousingBlueprintInfo>

### `HousingBlueprintInfo` (Structure)
- Role : List of entries of one specific type of object within a Blueprint
- Champs : blueprintID: BigUInteger; shareCode: string; name: string; blueprintType: HousingBlueprintType; creationTime: time_t; isAutoSave: bool

### `HousingBlueprintType` (Enumeration)
- Valeurs : None=0, House=1, Room=2, Interior=3, Exterior=4

### `HousingBlueprintUnmetRequirementFlags` (Enumeration)
- Valeurs : InsufficientBudget=1, MissingRoom=2, MissingFixture=4, MissingDecor=8, MissingDye=16, MismatchedExteriorFaction=32, HouseTypeLocked=64, HouseSizeLocked=128

### `HousingBudgetType` (Enumeration)
- Valeurs : RoomPlacement=0, DecorPlacement=1, PetDecor=2

### `HousingCatalogConsts` (Constants)
- Constantes : 

### `HousingCatalogEntryID` (Structure)
- Role : Identifier for base entries in the catalog
- Champs : recordID: number; entryType: HousingCatalogEntryType

### `HousingCatalogEntryModelScenePresets` (Enumeration)
- Valeurs : DecorDefault=1317, DecorTiny=1333, DecorSmall=1334, DecorMedium=1335, DecorLarge=1336, DecorHuge=1337, DecorCeiling=1338, DecorWall=1339, DecorFlat=1318, DecorHorizontalSurface=1452

### `HousingCatalogEntrySize` (Enumeration)
- Valeurs : None=0, Tiny=65, Small=66, Medium=67, Large=68, Huge=69

### `HousingCatalogEntryType` (Enumeration)
- Valeurs : Invalid=0, Decor=1, Room=2

### `HousingCatalogEntryVariantID` (Structure)
- Role : Compound Identifier for entry variant stacks in the catalog
- Champs : recordID: number; entryType: HousingCatalogEntryType; variantIdentifier: number

### `HousingCatalogFilterTagGroupInfo` (Structure)
- Champs : groupID: number; groupName: cstring; tags: table<HousingCatalogFilterTagInfo>

### `HousingCatalogFilterTagInfo` (Structure)
- Champs : tagID: number; tagName: string; orderIndex: number; anyAssociatedEntries: bool

### `HousingCatalogSortType` (Enumeration)
- Valeurs : DateAdded=0, Alphabetical=1

### `HousingConsts` (Constants)
- Constantes : 

### `HousingCoreFixtureInfo` (Structure)
- Champs : selectedVariantFixtureID: number; selectedStyleFixtureID: number; currentStyleVariantOptions: table<HousingFixtureOption>; styleOptions: table<HousingFixtureOption>

### `HousingDecorDyeSlot` (Structure)
- Champs : ID: number; dyeColorCategoryID: number; orderIndex: number; channel: number; dyeColorID: number?; dyeColorName: cstring?

### `HousingDecorInstanceInfo` (Structure)
- Role : Info for an instance of Housing Decor that has been/is being placed within a House or its exterior Plot
- Champs : decorGUID: WOWGUID; decorID: number; name: cstring; isLocked: bool; canBeCustomized: bool; canBeRemoved: bool; isAllowedOutdoors: bool; isAllowedIndoors: bool; isRefundable: bool; canAttachPet: bool; dyeSlots: table<HousingDecorDyeSlot>; dataTagsByID: LuaValueVariant; size: HousingCatalogEntrySize

### `HousingDecorPlacementRestriction` (Enumeration)
- Valeurs : TooFarAway=1, OutsideRoomBounds=2, OutsidePlotBounds=4, ChildOutsideBounds=8, InvalidTarget=16, InvalidCollision=32, InvalidLightOverlap=64

### `HousingDecorTheme` (Enumeration)
- Valeurs : None=0, Folk=1, Rugged=2, Generic=3, NightElf=4, BloodElf=5

### `HousingFixtureDecorAction` (Enumeration)
- Role : Kinds of actions that can be taken to deal with decor attached to an Exterior Fixture that is being removed or swapped
- Valeurs : Store=0, Detach=1

### `HousingFixtureFlags` (Enumeration)
- Valeurs : None=0, IsDefaultFixture=1, UnlockedByDefault=2

### `HousingFixtureOption` (Structure)
- Champs : fixtureID: number; name: cstring; typeID: number; typeName: cstring; isLocked: bool; isInvalid: bool; reasonString: cstring; colorID: number

### `HousingFixturePointInfo` (Structure)
- Champs : ownerHash: number; selectedFixtureID: number?; fixtureOptions: table<HousingFixtureOption>; canSelectionBeRemoved: bool

### `HousingFixtureSize` (Enumeration)
- Valeurs : None=0, Any=1, Small=2, Medium=3, Large=4

### `HousingFixtureType` (Enumeration)
- Valeurs : None=0, Base=9, Roof=10, Door=11, Window=12, RoofDetail=13, RoofWindow=14, Tower=15, Chimney=16

### `HousingHouseScope` (Enumeration)
- Valeurs : None=0, Interior=1, Exterior=2

### `HousingLayoutCameraDirection` (Enumeration)
- Valeurs : None=0, Up=1, Down=2, Left=4, Right=8

### `HousingLayoutPinType` (Enumeration)
- Valeurs : Door=0, Room=1

### `HousingLayoutRestriction` (Enumeration)
- Valeurs : None=0, RoomNotFound=1, NotInsideHouse=2, NotHouseOwner=3, IsBaseRoom=4, RoomNotLeaf=5, StairwellConnection=6, LastRoom=7, UnreachableRoom=8, SingleDoor=9

### `HousingLayoutStairDirection` (Enumeration)
- Valeurs : Up=0, Down=1

### `HousingPetBehaviorType` (Enumeration)
- Valeurs : Stationary=0, Wander=1

### `HousingPlotOwnerType` (Enumeration)
- Valeurs : None=0, Stranger=1, Friend=2, Self=3

### `HousingResult` (Enumeration)
- Valeurs : Success=0, AccountBanned=1, ActionLockedByCombat=2, BlueprintCodeInvalid=3, BlueprintDyeFailed=4, BlueprintGenericExportError=5, BlueprintGenericImportError=6, BlueprintLocationInvalid=7, BlueprintNameInvalid=8, BlueprintNotFound=9, BlueprintRequirementsUnmet=10, BlueprintRoomPlacementRequired=11, BlueprintTypeInvalid=12, BlueprintTypeLocationInvalid=13, BlueprintStorageLimit=14, BlueprintVersionInvalid=15, BoundsFailureChildren=16, BoundsFailurePlot=17, BoundsFailureRoom=18, BoundToStartingArea=19, CannotAfford=20, CharterComplete=21, CollisionInvalid=22, DbError=23, DecorCannotBeRedeemed=24, DecorItemNotDestroyable=25, DecorNotFound=26, DecorNotFoundInStorage=27, DuplicateCharterSignature=28, FilterRejected=29, FixtureCantDeleteDoor=30, FixtureHookEmpty=31, FixtureHookOccupied=32, FixtureHouseTypeMismatch=33, FixtureNotFound=34, FixtureSizeMismatch=35, FixtureTypeMismatch=36, GenericFailure=37, GuildMoreAccountsNeeded=38, GuildMoreActivePlayersNeeded=39, GuildNotLoaded=40, HouseEditLockFailed=41, HouseExteriorAlreadyThatSize=42, HouseExteriorAlreadyThatType=43, HouseExteriorRootNotFound=44, HouseExteriorTypeNeighborhoodMismatch=45, HouseExteriorTypeNotFound=46, HouseExteriorTypeSizeMismatch=47, HouseExteriorSizeNotAvailable=48, HookNotChildOfFixture=49, HouseNotFound=50, IncorrectFaction=51, InvalidDecorItem=52, InvalidDistance=53, InvalidExteriorDocument=54, InvalidGuild=55, InvalidHouse=56, InvalidInstance=57, InvalidInteraction=58, InvalidInteriorDocument=59, InvalidLightOverlap=60, InvalidMap=61, InvalidNeighborhoodName=62, InvalidRoomLayout=63, InsufficientRoomBudget=64, LockedByOtherPlayer=65, LockOperationFailed=66, MaxPlacedDecorReached=67, MaxPetDecorReached=68, MaxPreviewDecorReached=69, MaxStorageDecorReached=70, MessageTooLong=71, MissingCoreFixture=72, MissingDye=73, MissingExpansionAccess=74, MissingFactionMap=75, MissingPrivateNeighborhoodInvite=76, MoreHouseSlotsNeeded=77, MoreSignaturesNeeded=78, NeighborhoodNotFound=79, NoNeighborhoodOwnershipRequests=80, NotInDecorEditMode=81, NotInFixtureEditMode=82, NotInLayoutEditMode=83, NotInsideHouse=84, NotOnOwnedPlot=85, OperationAborted=86, OwnerNotInGuild=87, PermissionDenied=88, PlacementTargetInvalid=89, PlayerNotFound=90, PlayerNotInInstance=91, PlotNotFound=92, PlotNotVacant=93, PlotReservationCooldown=94, PlotReserved=95, RoomNotFound=96, RoomPlacementOutOfBounds=97, RoomUpdateFailed=98, RpcFailure=99, ServiceNotAvailable=100, StaticDataNotFound=101, TimeoutLimit=102, TimerunningNotAllowed=103, TokenRequired=104, TooManyRequests=105, TransactionFailure=106, UncollectedExteriorFixture=107, UncollectedHouseType=108, UncollectedRoom=109, UncollectedRoomMaterial=110, UncollectedRoomTheme=111, UnlockOperationFailed=112

### `HousingRoomComponentCeilingType` (Enumeration)
- Valeurs : Flat=0, Vaulted=1

### `HousingRoomComponentDoorType` (Enumeration)
- Valeurs : None=0, Doorway=1, Threshold=2

### `HousingRoomComponentFlags` (Enumeration)
- Valeurs : None=0, HiddenInLayoutMode=1

### `HousingRoomComponentFloorType` (Enumeration)
- Valeurs : Floor=0

### `HousingRoomComponentOptionFlags` (Enumeration)
- Valeurs : None=0, IsDefault=1

### `HousingRoomComponentOptionType` (Enumeration)
- Valeurs : Cosmetic=0, DoorwayWall=1, Doorway=2

### `HousingRoomComponentStairType` (Enumeration)
- Valeurs : None=0, StartToEnd=1, StartToMiddle=2, MiddleToMiddle=3, MiddleToEnd=4

### `HousingRoomComponentTextureFlags` (Enumeration)
- Valeurs : None=0, UnlockedByDefault=1

### `HousingRoomComponentType` (Enumeration)
- Valeurs : None=0, Wall=1, Floor=2, Ceiling=3, Stairs=4, Pillar=5, DoorwayWall=6, Doorway=7

### `HousingRoomFlags` (Enumeration)
- Valeurs : None=0, BaseRoom=1, HasStairs=2, UnlockedByDefault=4, HasCustomGeometry=8

### `HousingThemeFlags` (Enumeration)
- Valeurs : None=0, UnlockedByDefault=1, ShowInStyleSelector=2

### `HousingThrottleType` (Enumeration)
- Valeurs : General=0, Decoration=1

### `HTMLContentNode` (Structure)
- Champs : text: cstring; type: HTMLTextType; align: JustifyHorizontal

### `ImageSharingResult` (Enumeration)
- Valeurs : Failure=0, Success=1, NotConfigured=2, RetrievedExisting=3, PlatformApiError=4, MissingFieldApiError=5, AccountDataRequestFailure=6, GetAccountDataRequestFailure=7, SetAccountDataRequestFailure=8, RefreshTokenExpired=9, FailedToCreateHeader=10, EncryptionFailure=11, InvalidOAuthExpiration=12, InvalidRefreshExpiration=13, EncryptionSecretNotSet=14

### `InitiativeMilestoneFlags` (Enumeration)
- Valeurs : FinalMilestone=1

### `InitiativeRewardFlags` (Enumeration)
- Valeurs : PermanentWorldState=1

### `InputContext` (Enumeration)
- Valeurs : None=0, Keyboard=1, Mouse=2, GamePad=3

### `InputDeviceInterfaceType` (Enumeration)
- Valeurs : Mkb=0, Gamepad=1

### `InventoryConstants` (Constants)
- Constantes : 

### `InventoryType` (Enumeration)
- Valeurs : IndexNonEquipType=0, IndexHeadType=1, IndexNeckType=2, IndexShoulderType=3, IndexBodyType=4, IndexChestType=5, IndexWaistType=6, IndexLegsType=7, IndexFeetType=8, IndexWristType=9, IndexHandType=10, IndexFingerType=11, IndexTrinketType=12, IndexWeaponType=13, IndexShieldType=14, IndexRangedType=15, IndexCloakType=16, Index2HweaponType=17, IndexBagType=18, IndexTabardType=19, IndexRobeType=20, IndexWeaponmainhandType=21, IndexWeaponoffhandType=22, IndexHoldableType=23, IndexAmmoType=24, IndexThrownType=25, IndexRangedrightType=26, IndexQuiverType=27, IndexRelicType=28, IndexProfessionToolType=29, IndexProfessionGearType=30, IndexEquipablespellOffensiveType=31, IndexEquipablespellUtilityType=32, IndexEquipablespellDefensiveType=33, IndexEquipablespellWeaponType=34

### `ITEM_WEAPON_SUBCLASSConstants` (Constants)
- Constantes : 

### `ITEM_WEAPON_SUBCLASSConstants_PostMists` (Constants)
- Constantes : 

### `ItemArmorSubclass` (Enumeration)
- Valeurs : Generic=0, Cloth=1, Leather=2, Mail=3, Plate=4, Cosmetic=5, Shield=6, Libram=7, Idol=8, Totem=9, Sigil=10, Relic=11

### `ItemBind` (Enumeration)
- Valeurs : None=0, OnAcquire=1, OnEquip=2, OnUse=3, Quest=4, Unused1=5, Unused2=6, ToWoWAccount=7, ToBnetAccount=8, ToBnetAccountUntilEquipped=9

### `ItemClass` (Enumeration)
- Valeurs : Consumable=0, Container=1, Weapon=2, Gem=3, Armor=4, Reagent=5, Projectile=6, Tradegoods=7, ItemEnhancement=8, Recipe=9, CurrencyTokenObsolete=10, Quiver=11, Questitem=12, Key=13, PermanentObsolete=14, Miscellaneous=15, Glyph=16, Battlepet=17, WoWToken=18, Profession=19, Housing=20

### `Itemclassfilterflags` (Enumeration)
- Valeurs : Consumable=1, Container=2, Weapon=4, Gem=8, Armor=16, Reagent=32, Projectile=64, Tradegoods=128, ItemEnhancement=256, Recipe=512, CurrencyTokenObsolete=1024, Quiver=2048, Questitemclassfilterflags=4096, Key=8192, PermanentObsolete=16384, Miscellaneous=32768, Glyph=65536, Battlepet=131072

### `ItemCollectionType` (Enumeration)
- Valeurs : None=0, Toy=1, Heirloom=2, Transmog=3, TransmogSetFavorite=4, RuneforgeLegendaryAbility=5, TransmogIllusion=6, WarbandScene=7, Room=8, ExteriorFixture=9, RoomTheme=10, RoomMaterial=11, TransmogOutfit=12, HouseType=13

### `ItemConsts` (Constants)
- Constantes : 

### `ItemConsts_Mainline` (Constants)
- Constantes : 

### `ItemConsumableSubclass` (Enumeration)
- Valeurs : Generic=0, Potion=1, Elixir=2, Flasksphials=3, Scroll=4, Fooddrink=5, Itemenhancement=6, Bandage=7, Other=8, VantusRune=9, UtilityCurio=10, CombatCurio=11, Relic=12, Draught=13, Device=14, ItemenhancementTemporary=15

### `ItemContainerSubclass` (Enumeration)
- Valeurs : Bag=0, Soul=1, Herb=2, Enchanting=3, Engineering=4, Gem=5, Mining=6, Leatherworking=7, Inscription=8, Tacklebox=9, Cooking=10, Reagent=11

### `ItemConversionFlags` (Enumeration)
- Valeurs : UseInputItemStats=1

### `ItemDiscoverySource` (Enumeration)
- Valeurs : Unknown=-1, ItemCreated=1, SpellVisualKit=2, Quest=3, LootItem=4, VendorItem=5, MailItem=6, GameObjectKey=7, PlayerCollection=8, GuildReward=9, SpellLearned=10, SpellTrainer=11, Miscellaneous=12

### `ItemEnchantType` (Enumeration)
- Valeurs : None=0, Permanent=1, Temporary=2, Imbue=3

### `ItemGemColor` (Enumeration)
- Valeurs : Meta=1, Red=2, Yellow=4, Blue=8, Hydraulic=16, Cogwheel=32, Iron=64, Blood=128, Shadow=256, Fel=512, Arcane=1024, Frost=2048, Fire=4096, Water=8192, Life=16384, Wind=32768, Holy=65536, PunchcardRed=131072, PunchcardYellow=262144, PunchcardBlue=524288, DominationBlood=1048576, DominationFrost=2097152, DominationUnholy=4194304, Cypher=8388608, Tinker=16777216, Primordial=33554432, Fragrance=67108864, SingingThunder=134217728, SingingSea=268435456, SingingWind=536870912, Fiber=1073741824

### `ItemGemSubclass` (Enumeration)
- Valeurs : Intellect=0, Agility=1, Strength=2, Stamina=3, Spirit=4, Criticalstrike=5, Mastery=6, Haste=7, Versatility=8, Other=9, Multiplestats=10, Artifactrelic=11

### `ItemHousingSubclass` (Enumeration)
- Valeurs : Decor=0, Dye=1, Room=2, RoomCustomization=3, ExteriorCustomization=4, ServiceItem=5

### `ItemMiscellaneousSubclass` (Enumeration)
- Valeurs : Junk=0, Reagent=1, CompanionPet=2, Holiday=3, Other=4, Mount=5, MountEquipment=6

### `ItemProfessionSubclass` (Enumeration)
- Valeurs : Blacksmithing=0, Leatherworking=1, Alchemy=2, Herbalism=3, Cooking=4, Mining=5, Tailoring=6, Engineering=7, Enchanting=8, Fishing=9, Skinning=10, Jewelcrafting=11, Inscription=12, Archaeology=13

### `ItemQuality` (Enumeration)
- Valeurs : Poor=0, Common=1, Uncommon=2, Rare=3, Epic=4, Legendary=5, Artifact=6, Heirloom=7, WoWToken=8

### `ItemQuiverSubclass` (Enumeration)
- Valeurs : ObsoleteQuiver=0, ObsoleteBolts=1, Quiver=2, Ammopouch=3

### `ItemReagentSubclass` (Enumeration)
- Valeurs : Reagent=0, Keystone=1, ContextToken=2

### `ItemRecipeSubclass` (Enumeration)
- Valeurs : Book=0, Leatherworking=1, Tailoring=2, Engineering=3, Blacksmithing=4, Cooking=5, Alchemy=6, FirstAid=7, Enchanting=8, Fishing=9, Jewelcrafting=10, Inscription=11

### `ItemRecraftFlags` (Enumeration)
- Valeurs : Invalid=1

### `ItemRedundancySlot` (Enumeration)
- Valeurs : Head=0, Neck=1, Shoulder=2, Chest=3, Waist=4, Legs=5, Feet=6, Wrist=7, Hand=8, Finger=9, Trinket=10, Cloak=11, Twohand=12, MainhandWeapon=13, OnehandWeapon=14, OnehandWeaponSecond=15, Offhand=16

### `Itemsetflags` (Enumeration)
- Valeurs : Legacy=1, UseItemHistorySetSlots=2, RequiresPvPTalentsActive=4

### `ItemSocketType` (Enumeration)
- Valeurs : None=0, Meta=1, Red=2, Yellow=3, Blue=4, Hydraulic=5, Cogwheel=6, Prismatic=7, Iron=8, Blood=9, Shadow=10, Fel=11, Arcane=12, Frost=13, Fire=14, Water=15, Life=16, Wind=17, Holy=18, PunchcardRed=19, PunchcardYellow=20, PunchcardBlue=21, Domination=22, Cypher=23, Tinker=24, Primordial=25, Fragrance=26, SingingThunder=27, SingingSea=28, SingingWind=29, Fiber=30

### `ItemSubclassDisplay` (Enumeration)
- Valeurs : HideSubclassInTooltips=1, HideSubclassInAuction=2, ShowItemCount=4

### `ItemSubclassFlag` (Enumeration)
- Valeurs : WeaponsubclassCanparry=1, WeaponsubclassSetfingerseq=2, WeaponsubclassIsunarmed=4, WeaponsubclassIsrifle=8, WeaponsubclassIsthrown=16, WeaponsubclassRighthandRanged=32, ItemsubclassQuivernotrequired=64, WeaponsubclassRanged=128, WeaponsubclassDeprecatedReuseMe=256, ItemsubclassUsesInvtype=512, ArmorsubclassLfgscalingarmor=1024

### `ItemTryOnReason` (Enumeration)
- Valeurs : Success=0, WrongRace=1, NotEquippable=2, DataPending=3

### `ItemWeaponSubclass` (Enumeration)
- Valeurs : Axe1H=0, Axe2H=1, Bows=2, Guns=3, Mace1H=4, Mace2H=5, Polearm=6, Sword1H=7, Sword2H=8, Warglaive=9, Staff=10, Bearclaw=11, Catclaw=12, Unarmed=13, Generic=14, Dagger=15, Thrown=16, Obsolete3=17, Crossbow=18, Wand=19, Fishingpole=20

### `JournalEncounterFlags` (Enumeration)
- Valeurs : Obsolete=1, LimitDifficulties=2, AllianceOnly=4, HordeOnly=8, NoMap=16, InternalOnly=32, DoNotDisplayEncounter=64

### `JournalEncounterIconFlags` (Enumeration)
- Valeurs : Tank=1, Dps=2, Healer=4, Heroic=8, Deadly=16, Important=32, Interruptible=64, Magic=128, Curse=256, Poison=512, Disease=1024, Enrage=2048, Mythic=4096, Bleed=8192

### `JournalEncounterItemFlags` (Enumeration)
- Valeurs : Obsolete=1, LimitDifficulties=2, DisplayAsPerPlayerLoot=4, DisplayAsVeryRare=8, DisplayAsExtremelyRare=16

### `JournalEncounterLocFlags` (Enumeration)
- Valeurs : Primary=1

### `JournalEncounterSectionFlags` (Enumeration)
- Valeurs : StartExpanded=1, LimitDifficulties=2

### `JournalEncounterSecTypes` (Enumeration)
- Valeurs : Generic=0, Creature=1, Ability=2, Overview=3

### `JournalInstanceFlags` (Enumeration)
- Valeurs : Timewalker=1, HideUserSelectableDifficulty=2, DoNotDisplayInstance=4

### `JournalLinkTypes` (Enumeration)
- Valeurs : Instance=0, Encounter=1, Section=2, Tier=3

### `LanguageFlag` (Enumeration)
- Valeurs : IsExotic=1, HiddenFromPlayer=2, HideLanguageNameInChat=4

### `LegacyConsts` (Constants)
- Constantes : 

### `LevelConstsExposed_Camelot` (Constants)
- Constantes : 

### `LFG_ROLEConstants` (Constants)
- Constantes : 

### `LFGConstsExposed` (Constants)
- Constantes : 

### `LFGEntryGeneralPlaystyle` (Enumeration)
- Valeurs : None=0, Learning=1, FunRelaxed=2, FunSerious=3, Expert=4

### `LFGEntryPlaystyle` (Enumeration)
- Valeurs : None=0, Standard=1, Casual=2, Hardcore=3

### `LFGEntryVoiceMode` (Enumeration)
- Valeurs : None=0, Legacy=1, Discord=2, Custom=3

### `LFGListDisplayType` (Enumeration)
- Valeurs : RoleCount=0, RoleEnumerate=1, ClassEnumerate=2, HideAll=3, PlayerCount=4, Comment=5

### `LFGListFilter` (Enumeration)
- Valeurs : Recommended=1, NotRecommended=2, PvE=4, PvP=8, Timerunning=16, CurrentExpansion=32, CurrentSeason=64, NotCurrentSeason=128

### `LFGRole` (Enumeration)
- Valeurs : Tank=0, Healer=1, Damage=2

### `LFGRoles` (Structure)
- Champs : tank: bool; healer: bool; dps: bool

### `LFGSlotInvalidReason` (Enumeration)
- Valeurs : None=0, ExpansionTooLow=1, LevelTooLow=2, LevelTooHigh=3, GearTooLow=4, GearTooHigh=5, RaidLocked=6, LevelTargetTooLow=7, LevelTargetTooHigh=8, AreaNotExplored=9, WrongFaction=10, NoValidRoles=11, EngagedInPvP=12, NoSpec=13, CannotRunAnyChildDungeon=14, Restricted=15, ChromieTime=16, Npe=17, Timerunning=18, PlayerConditionFailed=19

### `LinkedCurrencyFlags` (Enumeration)
- Valeurs : IgnoreAdd=1, IgnoreSubtract=2, SuppressChatLog=4, AddIgnoresMax=8

### `LocaleTransform` (Enumeration)
- Valeurs : Canonicalize=0, AddLikelySubtags=1, RemoveLikelySubtags=2, Language=3, Script=4, Region=5, Variant=6, ParentLocale=7

### `LogicLogicop` (Enumeration)
- Valeurs : None=0, And=1, Or=2, Xor=3

### `LogicMathop` (Enumeration)
- Valeurs : None=0, Plus=1, Minus=2, Times=3, Div=4, Mod=5

### `LogicRelop` (Enumeration)
- Valeurs : None=0, Equal=1, Notequal=2, Lt=3, Lteq=4, Gt=5, Gteq=6

### `LoginTicketLicenses` (Enumeration)
- Valeurs : GmLicense=11486

### `LogPriority` (Enumeration)
- Valeurs : Fatal=1, Error=2, Warning=3, Normal=10, Debug=30, Spam=40

### `LootConsts_Camelot` (Constants)
- Constantes : 

### `LootMethod` (Enumeration)
- Valeurs : Freeforall=0, Roundrobin=1, Masterlooter=2, Group=3, Needbeforegreed=4, Personal=5

### `LootMethodStyles` (Enumeration)
- Valeurs : Mainline=0, Vanilla=1

### `LootRollDisabledReason` (Enumeration)
- Valeurs : None=0, NotAllowed=1, UniqueRestriction=2, NotDisenchantable=3, InsufficientEnchantSkill=4, GreedOnly=5, HasBetterExactItem=6, MissingProfession=7

### `LootRollType` (Enumeration)
- Valeurs : Pass=0, Need=1, Greed=2, Disenchant=3, Transmog=4

### `LootSlotType` (Enumeration)
- Valeurs : None=0, Item=1, Money=2, Currency=3

### `LossOfControlConsts` (Constants)
- Constantes : 

### `LuaCurveType` (Enumeration)
- Valeurs : Linear=0, Step=1, Cosine=2, Cubic=3

