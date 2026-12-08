---
title: API in-game - verifiees en jeu
type: note
tags:
- blizzard-api
- in-game
- verifie
permalink: temperedworks/blizzard-api/endpoints-verifies
---

# API Lua verifiees dans le client Forever

**Definition des statuts** (a respecter partout dans ces notes) :
- `verifie-en-jeu` : la fonction/global a ete resolu dans le vrai client par `/tw selftest` (lignes `api:+Nom` / `api:-Nom`, importees avec `python3 -I TemperedWorks/Tools/gen_api_list.py --import rapport.txt`) ou un comportement reproduit par l'utilisateur (erreur, sortie de sonde `/tw ...`).
- `existe-forever-mcp` : trouve par l'outil MCP `wow_api_search flavor=forever` (donnees du client, signature seulement, **pas** un test de comportement).
- `non-teste` : tout le reste. En particulier tout ce que CHANGELOG.md marque "Unverified in game".

**Source de verite machine** : `tests/fixtures/api_reference.txt` (une ligne `present|absent|unverified Nom`). Etat au 2026-12-08 (apres deux `/tw apiscan`) : **499 present, 96 absent, 3 unverified** : les 588 noms appeles par l'addon sont resolus dans le client (597 noms). Ce que je n'ai pas pu verifier moi-meme : l'origine ligne par ligne (historique git du fichier : 2026-12-01 a 2026-12-08, commits 1.17.0 a 1.136.2) ; le jeu ne se lance pas depuis ici.

**Detecter un changement** : `python3 -I TemperedWorks/Tools/gen_api_list.py --check` (liste obsolete ou nouvelle API absente de la reference) ; puis `/tw selftest` en jeu et `--import`. A refaire apres chaque patch du client.

## Presentes (statut verifie-en-jeu), par domaine
Remarque : un nom de namespace seul (ex. `C_Map`) = la table existe ; les membres suivent.

- **(globals)** : ARMOR_TEMPLATE, AcceptGroup, AcceptQuest, AcceptResurrect, AuctionHouseFrame, Auctionator, BreakUpLargeNumbers, CLOSE, COMBATLOG, COPPER_AMOUNT, CanGuildBankRepair, CanMerchantRepair, CancelDuel, ChatEdit_ActivateChat, ChatEdit_GetActiveWindow, ChatEdit_InsertLink, ChatEdit_UpdateHeader, ChatFontNormal, ChatFrame1, ChatFrameChannelButton, ChatFrameMenuButton, ChatFrame_AddMessageEventFilter, ChatFrame_OpenChat, ChatFrame_RemoveMessageEventFilter, ChatTypeInfo, CheckInteractDistance, ClearCursor, CloseAllBags, CloseLoot, ColorPickerFrame, CompleteQuest, ConfirmAcceptQuest, ConfirmLootRoll, ConfirmLootSlot, Constants, CooldownFrame_Set, CreateColor, CreateFrame, CursorHasItem, CurveConstants, DELETE_ITEM_CONFIRM_STRING, DeclineGroup, DeleteCursorItem, ERR_INV_FULL, ERR_ZONE_EXPLORED, ERR_ZONE_EXPLORED_XP, EditModeManagerFrame, Enum, FACTION_STANDING_DECREASED, FACTION_STANDING_INCREASED, FCF_DockUpdate, FCF_SetChatWindowFontSize, FCF_SetLocked, ForeverDungeonJournal_NS, GOLD_AMOUNT, GameTooltip, GameTooltipStatusBar, GameTooltipTextLeft1, GameTooltip_SetDefaultAnchor, GeneralDockManager, GetActiveTitle, GetAddOnCPUUsage, GetAddOnMemoryUsage, GetBindLocation, GetBuildInfo, GetCVar, GetCursorInfo, GetCursorPosition, GetFramerate, GetGameTime, GetGuildBankWithdrawMoney, GetInstanceInfo, GetInventoryItemDurability, GetInventoryItemLink, GetInventoryItemTexture, GetLatestThreeSenders, GetLocale, GetLootRollItemInfo, GetLootRollItemLink, GetLootSlotInfo, GetLootSlotLink, GetMaxPlayerLevel, GetMerchantItemLink, GetMerchantNumItems, GetMoney, GetMouseFoci, GetNetStats, GetNumActiveQuests, GetNumAvailableQuests, GetNumGroupMembers, GetNumLootItems, GetNumQuestChoices, GetNumQuestLeaderBoards, GetNumQuestLogChoices, GetNumQuestLogRewards, GetNumRoutes, GetProfessionInfo, GetProfessions, GetQuestDifficultyColor, GetQuestItemLink, GetQuestLogItemLink, GetQuestLogLeaderBoard, GetQuestLogRewardXP, GetQuestLogSpecialItemCooldown, GetQuestLogSpecialItemInfo, GetQuestReward, GetRaidTargetIndex, GetRealZoneText, GetRealmName, GetRepairAllCost, GetSubZoneText, GetTaxiMapID, GetTime, GetUnitSpeed, GetWeaponEnchantInfo, GetXPExhaustion, GetZoneText, HandleModifiedItemClick, HasNewMail, HealthBar_OnValueChanged, ITEM_QUALITY_COLORS, ITEM_SPELL_TRIGGER_ONUSE, ITEM_UNIQUE, InCombatLockdown, IsAltKeyDown, IsControlKeyDown, IsFlying, IsGuildMember, IsInGroup, IsInGuild, IsInInstance, IsInRaid, IsModifiedClick, IsMounted, IsMouseButtonDown, IsPlayerSpell, IsQuestCompletable, IsQuestLogSpecialItemInRange, IsResting, IsShiftKeyDown, IsSpellKnown, IsSwimming, LibStub, LootFrame, LootSlot, MERCHANT_ITEMS_PER_PAGE, MenuUtil, MerchantFrame, MerchantFrame_UpdateMerchantInfo, Minimap, MinimapCluster, NO, NUM_BAG_SLOTS, NUM_CHAT_WINDOWS, NUM_REAGENTBAG_SLOTS, NumTaxiNodes, OpenWorldMap, PanelTemplates_DeselectTab, PanelTemplates_SelectTab, PanelTemplates_TabResize, PawnCommon, PawnGetAllScalesEx, PawnGetItemData, PawnGetScaleLocalizedName, PawnGetSingleValueFromItem, PawnIsItemAnUpgrade, PawnIsScaleVisible, PickupBagFromSlot, PlaySound, ProfessionsFrame, PutItemInBag, QuestInfoFrame, QuestInfo_ShowRewards, QuestLogPushQuest, QuestMapFrame_OpenToQuestDetails, Questie, QuestieLoader, QuickJoinToastButton, RAID_CLASS_COLORS, RegisterStateDriver, RegisterUnitWatch, ReloadUI, RepairAllItems, RepopMe, ResetCursor, RollOnLoot, SELECTED_CHAT_FRAME, SILVER_AMOUNT, SKILL_RANK_UP, SOUNDKIT, STANDARD_TEXT_FONT, SelectActiveQuest, SelectAvailableQuest, SetCVar, SetChatColorNameByClass, SetItemRef, SetPortraitTexture, SetRaidTargetIconTexture, ShowUIPanel, SlashCmdList, StaticPopupDialogs, StaticPopup_Hide, StaticPopup_Show, TOOLTIP_DEFAULT_BACKGROUND_COLOR, TOOLTIP_DEFAULT_COLOR, TaxiGetNodeSlot, TaxiNodeGetType, TaxiNodeName, TaxiNodeOnButtonEnter, ToggleAllBags, TomTom, TooltipDataProcessor, TooltipUtil, UIErrorsFrame, UIParent, UISpecialFrames, UiMapPoint, UnitAffectingCombat, UnitCanAttack, UnitCastingInfo, UnitChannelInfo, UnitClass, UnitClassification, UnitExists, UnitFactionGroup, UnitFrameHealthBar_Update, UnitGetTotalAbsorbs, UnitHealth, UnitHealthMax, UnitHealthPercent, UnitInBattleground, UnitIsAFK, UnitIsConnected, UnitIsDead, UnitIsDeadOrGhost, UnitIsGroupLeader, UnitIsPVP, UnitIsPlayer, UnitIsUnit, UnitIsVisible, UnitLevel, UnitName, UnitOnTaxi, UnitPower, UnitPowerMax, UnitPowerPercent, UnitPowerType, UnitRace, UnitReaction, UnitXP, UnitXPMax, UnregisterStateDriver, UnregisterUnitWatch, UpdateAddOnCPUUsage, UpdateAddOnMemoryUsage, WOW_PROJECT_ID, WOW_PROJECT_MAINLINE, WorldMapFrame, YES, date, debugprofilestop, debugstack, format, geterrorhandler, hooksecurefunc, issecretvalue, seterrorhandler, time, tinsert, wipe
- **C_AddOns** : GetAddOnInfo, GetAddOnMetadata, GetNumAddOns, IsAddOnLoaded
- **C_AuctionHouse** : (table seule)
- **C_BattleNet** : GetAccountInfoByGUID
- **C_ClassTalents** : (table seule)
- **C_Container** : ContainerIDToInventoryID, GetBagName, GetContainerItemCooldown, GetContainerItemInfo, GetContainerItemLink, GetContainerItemQuestInfo, GetContainerNumFreeSlots, GetContainerNumSlots, GetItemCooldown, PickupContainerItem, ShowContainerSellCursor, SortBags, UseContainerItem
- **C_CurveUtil** : CreateCurve
- **C_DamageMeter** : ResetAllCombatSessions
- **C_EditMode** : ConvertLayoutInfoToString, GetLayouts
- **C_FriendList** : GetFriendInfo, IsFriend
- **C_GossipInfo** : GetActiveQuests, GetAvailableQuests, GetOptions, SelectActiveQuest, SelectAvailableQuest, SelectOption
- **C_Item** : GetItemCount, GetItemInfo, GetItemInfoInstant, GetItemQualityByID, GetItemSpell, GetItemStats, IsItemInRange, IsUsableItem, ItemHasRange, RequestLoadItemDataByID
- **C_LootHistory** : (table seule)
- **C_Map** : GetBestMapForUnit, GetMapInfo, GetMapWorldSize, GetPlayerMapPosition, SetUserWaypoint
- **C_Minimap** : SetTracking
- **C_PartyInfo** : InviteUnit
- **C_PvP** : IsBattleground
- **C_QuestLog** : AbandonQuest, AddQuestWatch, GetInfo, GetNumQuestLogEntries, GetNumQuestWatches, GetQuestIDForLogIndex, GetQuestObjectives, GetQuestsOnMap, GetSelectedQuest, IsComplete, IsPushableQuest, RemoveQuestWatch, SetAbandonQuest, SetSelectedQuest
- **C_SpecializationInfo** : (table seule)
- **C_Spell** : GetSpellCooldown, GetSpellDescription, GetSpellLink, GetSpellName, GetSpellTexture, IsSpellUsable, PickupSpell, RequestLoadSpellData
- **C_SpellBook** : IsSpellKnown
- **C_SummonInfo** : ConfirmSummon
- **C_SuperTrack** : SetSuperTrackedUserWaypoint
- **C_TaxiMap** : GetAllTaxiNodes
- **C_Texture** : GetAtlasInfo
- **C_Timer** : After, NewTicker
- **C_TooltipInfo** : GetBagItem
- **C_TradeSkillUI** : CloseTradeSkill, GetRecipeInfo, GetTradeSkillListLink, IsRecipeTracked, OpenRecipe, OpenTradeSkill, SetRecipeFavorite, SetRecipeTracked
- **C_Traits** : GetConfigIDByTreeID, GetNodeInfo
- **C_UnitAuras** : GetAuraDataByIndex, GetAuraDuration

## Signature confirmee cote donnees client (existe-forever-mcp, 2026-12-08)
- `C_Item.GetItemInfo(itemInfo)` -> itemName, itemLink, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, sellPrice, classID, subclassID, bindType, expansionID, setID, isCraftingReagent, itemDescription ; `secretArguments: AllowedWhenUntainted`.
- `C_MerchantFrame.GetItemInfo(index)` -> info (MerchantItemInfo). Remplace `GetMerchantItemInfo` (voir [[impossible-ou-non-expose]]).
- Beaucoup de fonctions sont listees comme "Legacy (undocumented global)" : existent, mais sans signature publiee ; chercher sur warcraft.wiki.gg et **tester**.

Le scan (`/tw apiscan`, [[blizzard-api/reference/scan-en-jeu]]) a resolu tous les noms appeles par l'addon (type() reel dans le client, 1.138.1).

## Non verifiees (132)
Voir les lignes `unverified` de `tests/fixtures/api_reference.txt`, et les "Unverified in game" de `TemperedWorks/CHANGELOG.md` (comportement, pas seulement existence). Ne rien en deduire.
