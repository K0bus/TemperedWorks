---
title: Ref API - restrictions des fonctions (index par drapeau)
type: reference
tags: [blizzard-api, reference, generated, restrictions]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Chaque drapeau de la doc Blizzard, avec les fonctions qui le portent. Le **nom** est la seule information de la doc : le sens exact de chaque drapeau est **non-teste**, sauf : `HasRestrictions` est porte par `C_AuctionHouse.StartCommoditiesPurchase`, fonction **protegee** verifiee en jeu (CHANGELOG 1.95.4) - hypothese (1 cas) : il marque des restrictions de protection / evenement materiel ; `IsProtectedFunction` ne couvre que des methodes de widgets (frames, boutons, regions) et `C_TooltipComparison.CompareItem`, **pas** les fonctions `C_*` protegees. Voir [[blizzard-api/auth-et-limites]].



## SecretArguments=AllowedWhenUntainted (3686)

`AddBreakpoint`, `AddBreakpoint`, `AddCharacterLight`, `AddFontStrings`, `AddHistoryLine`, `AddLight`, `AddMaskTexture`, `AddMessage`, `AddPetLight`, `AddPoint`, `AddPoint`, `AddRoleset`, `AddSecretAspect`, `AddSourceLocationExclude`, `AddUnit`, `AdjustPointsOffset`, `AdvanceTime`, `ApplySnapshot`, `ApplySpellVisualKit`, `Assign`, `Assign`, `AssistUnit`, `AttachToMount`, `C_AccountInfo.GetIDFromBattleNetAccountGUID`, `C_AccountInfo.IsGUIDBattleNetAccountType`, `C_AccountInfo.IsGUIDRelatedToLocalAccount`, `C_AccountStore.BeginPurchase`, `C_AccountStore.GetCategories`, `C_AccountStore.GetCategoryInfo`, `C_AccountStore.GetCategoryItems`, `C_AccountStore.GetCurrencyAvailable`, `C_AccountStore.GetCurrencyIDForStore`, `C_AccountStore.GetCurrencyInfo`, `C_AccountStore.GetItemInfo`, `C_AccountStore.GetStoreFrontState`, `C_AccountStore.RefundItem`, `C_AccountStore.RequestStoreFrontInfoUpdate`, `C_AchievementInfo.GetRewardItemID`, `C_AchievementInfo.GetSupercedingAchievements`, `C_AchievementInfo.IsGuildAchievement`, `C_AchievementInfo.IsValidAchievement`, `C_AchievementInfo.SetPortraitTexture`, `C_AchievementTelemetry.LinkAchievementInClub`, `C_AchievementTelemetry.LinkAchievementInWhisper`, `C_ActionBar.EnableActionRangeCheck`, `C_ActionBar.FindAssistedCombatActionButtons`, `C_ActionBar.FindFlyoutActionButtons`, `C_ActionBar.FindPetActionButtons`, `C_ActionBar.ForceUpdateAction`, `C_ActionBar.GetActionAutocast`, `C_ActionBar.GetActionChargeDuration`, `C_ActionBar.GetActionCharges`, `C_ActionBar.GetActionCooldown`, `C_ActionBar.GetActionCooldownDuration`, `C_ActionBar.GetActionDisplayCount`, `C_ActionBar.GetActionLossOfControlCooldownDuration`, `C_ActionBar.GetActionLossOfControlCooldownInfo`, `C_ActionBar.GetActionText`, `C_ActionBar.GetActionTexture`, `C_ActionBar.GetActionUseCount`, `C_ActionBar.GetBonusBarIndexForSlot`, `C_ActionBar.GetItemActionOnEquipSpellID`, `C_ActionBar.GetPetActionPetBarIndices`, `C_ActionBar.GetProfessionQuality`, `C_ActionBar.GetProfessionQualityInfo`, `C_ActionBar.GetSpell`, `C_ActionBar.HasAction`, `C_ActionBar.HasAssistedCombatActionButtons`, `C_ActionBar.HasFlyoutActionButtons`, `C_ActionBar.HasPetActionButtons`, `C_ActionBar.HasPetActionPetBarIndices`, `C_ActionBar.HasRangeRequirements`, `C_ActionBar.IsActionInRange`, `C_ActionBar.IsAssistedCombatAction`, `C_ActionBar.IsAttackAction`, `C_ActionBar.IsAutoCastPetAction`, `C_ActionBar.IsAutoRepeatAction`, `C_ActionBar.IsConsumableAction`, `C_ActionBar.IsCurrentAction`, `C_ActionBar.IsEnabledAutoCastPetAction`, `C_ActionBar.IsEquippedAction`, `C_ActionBar.IsEquippedGearOutfitAction`, `C_ActionBar.IsHarmfulAction`, `C_ActionBar.IsHelpfulAction`, `C_ActionBar.IsHighestSpellRank`, `C_ActionBar.IsInterruptAction`, `C_ActionBar.IsItemAction`, `C_ActionBar.IsMacroActionWithShowTooltip`, `C_ActionBar.IsStackableAction`, `C_ActionBar.IsUsableAction`, `C_ActionBar.PutActionInSlot`, `C_ActionBar.RegisterActionUIButton`, `C_ActionBar.SetActionBarPage`, `C_ActionBar.ToggleAutoCastPetAction`, `C_ActionBar.UnregisterActionUIButton`, `C_ActionBar.UsesActionText`, `C_AddOnProfiler.AddMeasuredCallEvent`, `C_AddOnProfiler.AddPerformanceMessageShown`, `C_AddOnProfiler.GetAddOnMetric`, `C_AddOnProfiler.GetApplicationMetric`, `C_AddOnProfiler.GetOverallMetric`, `C_AddOnProfiler.GetTopKAddOnsForMetric`, `C_AddOnProfiler.MeasureCall`, `C_AddOns.DisableAddOn`, `C_AddOns.DisableAllAddOns`, `C_AddOns.DoesAddOnExist`, `C_AddOns.DoesAddOnHaveLoadError`, `C_AddOns.EnableAddOn`, `C_AddOns.EnableAllAddOns`, `C_AddOns.GetAddOnDependencies`, `C_AddOns.GetAddOnEnableState`, `C_AddOns.GetAddOnInfo`, `C_AddOns.GetAddOnInterfaceVersion`, `C_AddOns.GetAddOnLocalTable`, `C_AddOns.GetAddOnMetadata`, `C_AddOns.GetAddOnName`, `C_AddOns.GetAddOnNotes`, `C_AddOns.GetAddOnOptionalDependencies`, `C_AddOns.GetAddOnSecurity`, `C_AddOns.GetAddOnTitle` ... (+3566)

## MayReturnNothing (670)

`C_ActionBar.FindAssistedCombatActionButtons`, `C_ActionBar.FindFlyoutActionButtons`, `C_ActionBar.FindPetActionButtons`, `C_ActionBar.FindSpellActionButtons`, `C_ActionBar.GetActionText`, `C_ActionBar.GetPetActionPetBarIndices`, `C_AddOnProfiler.CheckForPerformanceMessage`, `C_AdventureMap.GetQuestPortraitInfo`, `C_AlliedRaces.GetAllRacialAbilitiesFromID`, `C_AlliedRaces.GetRaceInfoByID`, `C_AnimaDiversion.GetAnimaDiversionNodes`, `C_AreaPoiInfo.GetAreaPOIInfo`, `C_AreaPoiInfo.GetAreaPOISecondsLeft`, `C_ArtifactUI.GetAppearanceInfo`, `C_ArtifactUI.GetAppearanceInfoByID`, `C_ArtifactUI.GetAppearanceSetInfo`, `C_ArtifactUI.GetArtifactArtInfo`, `C_ArtifactUI.GetArtifactInfo`, `C_ArtifactUI.GetArtifactItemID`, `C_ArtifactUI.GetArtifactXPRewardTargetInfo`, `C_ArtifactUI.GetEquippedArtifactArtInfo`, `C_ArtifactUI.GetEquippedArtifactInfo`, `C_ArtifactUI.GetEquippedArtifactItemID`, `C_ArtifactUI.GetEquippedArtifactRelicInfo`, `C_ArtifactUI.GetItemLevelIncreaseProvidedByRelic`, `C_ArtifactUI.GetPowerInfo`, `C_ArtifactUI.GetPowers`, `C_ArtifactUI.GetRelicInfo`, `C_ArtifactUI.GetRelicInfoByItemID`, `C_ArtifactUI.GetRelicSlotType`, `C_ArtifactUI.GetRespecArtifactArtInfo`, `C_ArtifactUI.GetRespecArtifactInfo`, `C_ArtifactUI.GetTotalPowerCost`, `C_AuctionHouse.GetExtraBrowseInfo`, `C_AuctionHouse.GetItemKeyRequiredLevel`, `C_AuctionHouse.GetReplicateItemBattlePetInfo`, `C_AzeriteEmpoweredItem.GetPowerInfo`, `C_AzeriteEmpoweredItem.GetPowerText`, `C_AzeriteEmpoweredItem.GetSpecsForPower`, `C_AzeriteEssence.GetEssenceInfo`, `C_AzeriteEssence.GetEssences`, `C_AzeriteEssence.GetMilestoneEssence`, `C_AzeriteEssence.GetMilestoneInfo`, `C_AzeriteEssence.GetMilestoneSpell`, `C_AzeriteEssence.GetMilestones`, `C_AzeriteItem.FindActiveAzeriteItem`, `C_AzeriteItem.GetAzeriteItemXPInfo`, `C_BarberShop.GetAvailableCustomizations`, `C_BarberShop.GetCurrentCharacterData`, `C_BattleNet.GetCustomTitleFriendName`, `C_BattleNet.GetDefaultTitleWhisperTarget`, `C_Calendar.ContextMenuGetEventIndex`, `C_Calendar.EventGetInvite`, `C_Calendar.EventGetInviteResponseTime`, `C_Calendar.GetDayEvent`, `C_Calendar.GetEventIndex`, `C_Calendar.GetEventInfo`, `C_Calendar.GetGuildEventInfo`, `C_Calendar.GetGuildEventSelectionInfo`, `C_Calendar.GetHolidayInfo`, `C_Calendar.GetRaidInfo`, `C_ChallengeMode.GetAffixInfo`, `C_ChallengeMode.GetDeathCount`, `C_ChallengeMode.GetGuildLeaders`, `C_ChallengeMode.GetMapScoreInfo`, `C_ChallengeMode.GetMapUIInfo`, `C_ChallengeMode.GetPowerLevelDamageHealthMod`, `C_ChallengeMode.GetSlottedKeystoneInfo`, `C_ChatInfo.GetChannelInfoFromIdentifier`, `C_ChatInfo.GetChannelRosterInfo`, `C_ClassColor.GetClassColor`, `C_ClassTalents.GetHeroTalentSpecsForClassSpec`, `C_Club.GetInfoFromLastCommunityChatLine`, `C_Club.GetLastTicketResponse`, `C_ClubFinder.GetClubTypeFromFinderGUID`, `C_ClubFinder.PlayerGetClubInvitationList`, `C_CombatAudioAlert.SpeakText`, `C_CombatText.GetActiveUnit`, `C_Commentator.FindSpectatedUnit`, `C_Commentator.GetAdditionalCameraWeightByToken`, `C_Commentator.GetCamera`, `C_Commentator.GetCameraPosition`, `C_Commentator.GetInstanceInfo`, `C_Commentator.GetMapInfo`, `C_Commentator.GetNumPlayers`, `C_Commentator.GetPlayerAuraInfo`, `C_Commentator.GetPlayerAuraInfoByUnit`, `C_Commentator.GetPlayerCooldownInfo`, `C_Commentator.GetPlayerCooldownInfoByUnit`, `C_Commentator.GetPlayerCrowdControlInfo`, `C_Commentator.GetPlayerCrowdControlInfoByUnit`, `C_Commentator.GetPlayerItemCooldownInfo`, `C_Commentator.GetPlayerItemCooldownInfoByUnit`, `C_Commentator.GetPlayerOverrideName`, `C_Commentator.GetPlayerSpellCharges`, `C_Commentator.GetPlayerSpellChargesByUnit`, `C_Commentator.GetStartLocation`, `C_Commentator.GetWargameInfo`, `C_ConfigurationWarnings.GetConfigurationWarningString`, `C_Container.ContainerIDToInventoryID`, `C_Container.GetContainerFreeSlots`, `C_Container.GetContainerItemDurability`, `C_Container.GetContainerItemID`, `C_Container.GetContainerItemInfo`, `C_Container.GetContainerItemPurchaseCurrency`, `C_Container.GetContainerItemPurchaseInfo`, `C_Container.GetContainerItemPurchaseItem`, `C_Container.GetItemCooldown`, `C_ContentTracking.GetCurrentTrackingTarget`, `C_ContentTracking.GetEncounterTrackingInfo`, `C_ContentTracking.GetObjectiveText`, `C_ContentTracking.GetTitle`, `C_ContentTracking.GetVendorTrackingInfo`, `C_ContentTracking.GetWaypointText`, `C_ContributionCollector.GetRequiredContributionCurrency`, `C_ContributionCollector.GetRequiredContributionItem`, `C_CooldownViewer.GetCooldownViewerCooldownInfo`, `C_CovenantPreview.GetCovenantInfoForPlayerChoiceResponseID`, `C_CurrencyInfo.FetchCurrencyDataFromAccountCharacters`, `C_CurrencyInfo.GetBackpackCurrencyInfo` ... (+550)

## HasRestrictions (281)

`AddAccessRestrictions`, `AddForbiddenAspects`, `AddSecretAspect`, `AssistUnit`, `C_AchievementTelemetry.LinkAchievementInClub`, `C_AchievementTelemetry.LinkAchievementInWhisper`, `C_AddOnProfiler.AddPerformanceMessageShown`, `C_AnimaDiversion.SelectAnimaNode`, `C_AuctionHouse.CancelAuction`, `C_AuctionHouse.ConfirmPostCommodity`, `C_AuctionHouse.ConfirmPostItem`, `C_AuctionHouse.PlaceBid`, `C_AuctionHouse.PostCommodity`, `C_AuctionHouse.PostItem`, `C_AuctionHouse.StartCommoditiesPurchase`, `C_AzeriteEssence.ActivateEssence`, `C_AzeriteEssence.SetPendingActivationEssence`, `C_Bank.PurchaseBankTab`, `C_BattleNet.InstallHighResTextures`, `C_BattleNet.SearchFriends`, `C_BattleNet.SendTitleFriendInviteByName`, `C_BattleNet.SendWhisper`, `C_BattleNet.SetAFK`, `C_BattleNet.SetAppearOffline`, `C_BattleNet.SetBlocked`, `C_BattleNet.SetCustomMessage`, `C_BattleNet.SetDND`, `C_Calendar.AddEvent`, `C_Calendar.UpdateEvent`, `C_CatalogShop.BulkPurchaseProducts`, `C_CatalogShop.GetProductInfo`, `C_CatalogShop.ProductDisplayedTelemetry`, `C_CatalogShop.ProductSelectedTelemetry`, `C_CatalogShop.PurchaseProduct`, `C_ChatInfo.PerformEmote`, `C_ChatInfo.SendChatMessage`, `C_ClassTalents.SwitchToLoadoutByIndex`, `C_ClassTalents.SwitchToLoadoutByName`, `C_ClassTalents.SwitchToSpecializationByIndex`, `C_ClassTalents.SwitchToSpecializationByName`, `C_ClickBindings.ExecuteBinding`, `C_ClickBindings.ResetCurrentProfile`, `C_ClickBindings.SetProfileByInfo`, `C_Club.AcceptInvitation`, `C_Club.AssignMemberRole`, `C_Club.CreateClub`, `C_Club.CreateStream`, `C_Club.CreateTicket`, `C_Club.DeclineInvitation`, `C_Club.DestroyClub`, `C_Club.DestroyMessage`, `C_Club.DestroyStream`, `C_Club.DestroyTicket`, `C_Club.EditClub`, `C_Club.EditMessage`, `C_Club.EditStream`, `C_Club.GetLastTicketResponse`, `C_Club.KickMember`, `C_Club.LeaveClub`, `C_Club.RedeemTicket`, `C_Club.RevokeInvitation`, `C_Club.SendCharacterInvitation`, `C_Club.SendInvitation`, `C_Club.SendMessage`, `C_Club.SendTitleFriendRequest`, `C_Club.SetAvatarTexture`, `C_Club.SetClubMemberNote`, `C_ClubFinder.ApplicantAcceptClubInvite`, `C_ClubFinder.ApplicantDeclineClubInvite`, `C_ClubFinder.CancelMembershipRequest`, `C_ClubFinder.PostClub`, `C_ClubFinder.RequestClubsList`, `C_ClubFinder.RequestMembershipToClub`, `C_ClubFinder.RespondToApplicant`, `C_CombatAudioAlert.AddToKnownTargetingList`, `C_CombatAudioAlert.RemoveFromKnownTargetingList`, `C_CombatLog.ApplyFilterSettings`, `C_CombatLogSecure.AddEventFilter`, `C_CombatLogSecure.ClearEventFilters`, `C_CombatLogSecure.CreateCombatLogMessage`, `C_CombatLogSecure.GetCurrentEntryInfo`, `C_CombatLogSecure.GetCurrentEventInfo`, `C_CombatLogSecure.GetEntryCount`, `C_CombatLogSecure.SeekToNewestEntry`, `C_CombatLogSecure.SeekToPreviousEntry`, `C_CombatLogSecure.ShouldShowCurrentEntry`, `C_CraftingOrders.ClaimOrder`, `C_CraftingOrders.PlaceNewOrder`, `C_CurrencyInfo.RequestCurrencyFromAccountCharacter`, `C_CurrencyInfo.SetCurrencyFilter`, `C_Discord.Authorize`, `C_Discord.GetDiscordChannelName`, `C_Discord.GetDiscordUserID`, `C_Discord.GetDiscordUserName`, `C_Discord.GetDisplayNameType`, `C_Discord.GetGuildLinkStatus`, `C_Discord.GetNumDiscordChannels`, `C_Discord.GetNumDiscordServers`, `C_Discord.GetServerLinkableChannels`, `C_Discord.GetServerName`, `C_Discord.GuildLink`, `C_Discord.GuildUnlink`, `C_Discord.IsGuildChannelLinked`, `C_Discord.IsGuildSettingSet`, `C_Discord.IsUserOAuthed`, `C_Discord.RefreshAuth`, `C_Discord.SetGuildSetting`, `C_Discord.UpdateDiscordServers`, `C_Discord.UpdateGuildLobby`, `C_EncounterJournal.OnClose`, `C_EncounterJournal.OnOpen`, `C_EncounterJournal.SetTab`, `C_ExpansionTrial.OnTrialLevelUpDialogClicked`, `C_ExpansionTrial.OnTrialLevelUpDialogShown`, `C_ExternalEventURL.LaunchURL`, `C_FriendList.AddFriend`, `C_FriendList.AddOrRemoveFriend`, `C_FriendList.SendWho`, `C_GamePad.AddSDLMapping`, `C_GamePad.ApplyConfigs` ... (+161)

## SecretArguments=AllowedWhenTainted (176)

`AbbreviateLargeNumbers`, `AbbreviateNumbers`, `Ambiguate`, `BreakUpLargeNumbers`, `C_ActionBar.FindSpellActionButtons`, `C_ActionBar.HasSpellActionButtons`, `C_ActionBar.IsOnBarOrSpecialBar`, `C_ChatInfo.IsTimerunningPlayer`, `C_ChatInfo.ReplaceIconAndGroupExpressions`, `C_ClassColor.GetClassColor`, `C_ClickBindings.CanSpellBeClickBound`, `C_ColorUtil.GenerateTextColorCode`, `C_ColorUtil.WrapTextInColor`, `C_ColorUtil.WrapTextInColorCode`, `C_CurveUtil.EvaluateColorFromBoolean`, `C_CurveUtil.EvaluateColorValueFromBoolean`, `C_DelvesUI.GetCurioLink`, `C_Flyout.FlyoutHasSpell`, `C_Flyout.GetFlyoutID`, `C_Flyout.GetFlyoutInfo`, `C_Flyout.GetFlyoutSlotInfo`, `C_Flyout.GetFlyoutTexture`, `C_Intl.CompareStrings`, `C_Intl.FindBreaks`, `C_Intl.FindStringMatches`, `C_Intl.FoldCase`, `C_Intl.FormatCurrency`, `C_Intl.FormatDate`, `C_Intl.FormatDateTime`, `C_Intl.FormatNumber`, `C_Intl.FormatTime`, `C_Intl.GetCharacterProperties`, `C_Intl.GetCurrencyFractionDigits`, `C_Intl.GetCurrencyName`, `C_Intl.GetDisplayName`, `C_Intl.GetSortKey`, `C_Intl.IsNormalized`, `C_Intl.Length`, `C_Intl.Normalize`, `C_Intl.ParseCurrency`, `C_Intl.ParseNumber`, `C_Intl.SelectPlural`, `C_Intl.ToLower`, `C_Intl.ToTitle`, `C_Intl.ToUpper`, `C_Intl.TransformLocale`, `C_Intl.Transliterate`, `C_MountJournal.GetMountFromSpell`, `C_Spell.GetBaseSpell`, `C_Spell.GetDeadlyDebuffInfo`, `C_Spell.GetItemCooldown`, `C_Spell.GetLastCategoryCooldownSource`, `C_Spell.GetMawPowerLinkBySpellID`, `C_Spell.GetMawPowerRarityInfoBySpellID`, `C_Spell.GetSchoolString`, `C_Spell.GetSpellAutoCast`, `C_Spell.GetSpellCastCount`, `C_Spell.GetSpellChargeDuration`, `C_Spell.GetSpellCharges`, `C_Spell.GetSpellCooldown`, `C_Spell.GetSpellCooldownDuration`, `C_Spell.GetSpellDescription`, `C_Spell.GetSpellDescriptionForItemLocation`, `C_Spell.GetSpellIDForSpellIdentifier`, `C_Spell.GetSpellInfo`, `C_Spell.GetSpellLevelLearned`, `C_Spell.GetSpellLink`, `C_Spell.GetSpellLossOfControlCooldownDuration`, `C_Spell.GetSpellLossOfControlCooldownInfo`, `C_Spell.GetSpellMaxCumulativeAuraApplications`, `C_Spell.GetSpellName`, `C_Spell.GetSpellPowerCost`, `C_Spell.GetSpellSkillLineAbilityRank`, `C_Spell.GetSpellSubtext`, `C_Spell.GetSpellTexture`, `C_Spell.GetSpellTradeSkillLink`, `C_Spell.IsActiveSpell`, `C_Spell.IsAutoAttackSpell`, `C_Spell.IsAutoRepeatSpell`, `C_Spell.IsClassTalentSpell`, `C_Spell.IsConsumableSpell`, `C_Spell.IsCurrentSpell`, `C_Spell.IsPressHoldReleaseSpell`, `C_Spell.IsPvPTalentSpell`, `C_Spell.IsRangedAutoAttackSpell`, `C_Spell.IsSpellDisabled`, `C_Spell.IsSpellHarmful`, `C_Spell.IsSpellHelpful`, `C_Spell.IsSpellImportant`, `C_Spell.IsSpellInRange`, `C_Spell.IsSpellPassive`, `C_Spell.IsSpellUsable`, `C_Spell.SpellHasRange`, `C_StringUtil.EscapeDecimalNonPrintables`, `C_StringUtil.EscapeLuaFormatString`, `C_StringUtil.EscapeLuaPatterns`, `C_StringUtil.EscapeQuotedCodes`, `C_StringUtil.FloorToNearestString`, `C_StringUtil.RemoveContiguousSpaces`, `C_StringUtil.RoundToNearestString`, `C_StringUtil.StripHyperlinks`, `C_StringUtil.StripTextureMarkupForLooseFiles`, `C_StringUtil.TruncateWhenZero`, `C_StringUtil.WrapString`, `C_TooltipInfo.GetMountBySpellID`, `C_TooltipInfo.GetSpellByID`, `C_UnitAuras.AuraIsBigDefensive`, `C_UnitAuras.AuraIsPrivate`, `C_UnitAuras.GetAuraBaseDuration`, `C_UnitAuras.GetAuraCasterGUID`, `C_UnitAuras.GetCooldownAuraBySpellID`, `C_UnitAuras.GetPlayerAuraBySpellID`, `C_UnitAuras.GetRefreshCarryOverDuration`, `C_UnitAuras.GetRefreshExtendedDuration`, `C_UnitAuras.GetUnitAuraBySpellID`, `C_VoiceChat.SpeakText`, `CompareStrings`, `FindBreaks`, `FindStringMatches`, `FoldCase` ... (+56)

## SecretReturnsForAspect (93)

`CalculateScreenAreaFromCharacterSpan`, `CanBeAccessedInContext`, `CanChangeAttribute`, `CanChangeProtectedState`, `ClearAttribute`, `ExecuteAttribute`, `FindCharacterIndexAtCoordinate`, `GetAccessRestrictions`, `GetAlpha`, `GetAlpha`, `GetAlpha`, `GetAttribute`, `GetButtonState`, `GetChildren`, `GetCooldownDisplayDuration`, `GetCooldownDuration`, `GetCooldownTimes`, `GetCursorPosition`, `GetDesaturation`, `GetDisplayText`, `GetDrawBling`, `GetDrawEdge`, `GetDrawSwipe`, `GetEffectiveAlpha`, `GetEffectiveScale`, `GetEffectiveScale`, `GetForbiddenAspects`, `GetFrameLevel`, `GetFrameStrata`, `GetFromAlpha`, `GetHorizontalScroll`, `GetHorizontalScrollRange`, `GetID`, `GetInheritableForbiddenAspects`, `GetInterpolatedValue`, `GetMaskTexture`, `GetMinMaxValues`, `GetMinimumWidth`, `GetName`, `GetNumChildren`, `GetNumMaskTextures`, `GetNumRegions`, `GetNumber`, `GetObjectType`, `GetPadding`, `GetParent`, `GetRadialProgressBarPercent`, `GetRegions`, `GetRotation`, `GetScale`, `GetScale`, `GetSourceLocation`, `GetStatusBarColor`, `GetStatusBarDesaturation`, `GetTexCoord`, `GetText`, `GetText`, `GetText`, `GetTextColor`, `GetTextData`, `GetToAlpha`, `GetUTF8CursorPosition`, `GetValue`, `GetVertexColor`, `GetVerticalScroll`, `GetVerticalScrollRange`, `HasAccessConstraints`, `HasAnyAccessRestrictions`, `HasAnyForbiddenAspects`, `HasAnySecretAspect`, `HasScript`, `HasScript`, `HasScript`, `HasSecretAspect`, `HasSecretValues`, `IsAnchoringRestricted`, `IsAnchoringSecret`, `IsDesaturated`, `IsEnabled`, `IsForbidden`, `IsInterpolating`, `IsObjectType`, `IsPreventingSecretValues`, `IsProtected`, `IsSecureText`, `IsShown`, `IsShown`, `IsStatusBarDesaturated`, `IsToplevel`, `IsVisible`, `IsVisible`, `SetAttribute`, `SetAttributeNoHandler`

## SecretArguments=NotAllowed (92)

`AddAccessRestrictions`, `AddForbiddenAspects`, `C_CVar.GetCVar`, `C_CVar.GetCVarBitfield`, `C_CVar.GetCVarBool`, `C_CVar.GetCVarDefault`, `C_CVar.GetCVarInfo`, `C_CVar.RegisterCVar`, `C_CVar.RemoveTempCVar`, `C_CVar.SetCVar`, `C_CVar.SetCVarBitfield`, `C_CVar.SetTempCVar`, `C_ChatInfo.SendAddonMessage`, `C_ChatInfo.SendAddonMessageLogged`, `C_EncounterEvents.SetEventColor`, `C_EncounterEvents.SetEventSound`, `C_EncounterTimeline.AddScriptEvent`, `C_EncounterTimeline.CancelScriptEvent`, `C_EncounterTimeline.FinishScriptEvent`, `C_EncounterTimeline.GetEventColor`, `C_EncounterTimeline.GetEventInfo`, `C_EncounterTimeline.GetEventState`, `C_EncounterTimeline.GetEventTimeElapsed`, `C_EncounterTimeline.GetEventTimeRemaining`, `C_EncounterTimeline.GetEventTimer`, `C_EncounterTimeline.GetEventTrack`, `C_EncounterTimeline.GetSortedEventList`, `C_EncounterTimeline.GetTrackInfo`, `C_EncounterTimeline.GetTrackMaxEventDuration`, `C_EncounterTimeline.GetTrackType`, `C_EncounterTimeline.IsEventBlocked`, `C_EncounterTimeline.PauseScriptEvent`, `C_EncounterTimeline.ResumeScriptEvent`, `C_EncounterTimeline.SetViewType`, `C_EncounterWarnings.SetPlayCustomSoundsWhenHidden`, `C_EncounterWarnings.SetWarningsShown`, `C_NamePlateManager.SetNamePlateHitTestInsets`, `ClearAttribute`, `Click`, `CreateAbbreviateConfig`, `CreateAnimation`, `CreateAnimationGroup`, `CreateControlPoint`, `CreateFontString`, `CreateLine`, `CreateMaskTexture`, `CreateTexture`, `CreateVectorGraphics`, `DesaturateHierarchy`, `EnableGamePadButton`, `EnableGamePadStick`, `EnableKeyboard`, `EnableMouse`, `EnableMouseMotion`, `EnableMouseWheel`, `FocusEnter`, `FocusExit`, `GetInheritableForbiddenAspects`, `MouseDown`, `MouseUp`, `RegisterForClicks`, `RegisterForMouse`, `SetAbbreviateNumberData`, `SetClampedToScreen`, `SetCollapsesLayout`, `SetColorAlpha`, `SetColorHSV`, `SetColorRGB`, `SetDamageAbsorbClampMode`, `SetEndDelay`, `SetHealAbsorbClampMode`, `SetHealAbsorbMode`, `SetHitRectInsets`, `SetHyperlinksEnabled`, `SetIgnoreParentScale`, `SetIgnoreParentScale`, `SetIncomingHealClampMode`, `SetIncomingHealOverflowPercent`, `SetIsFrameBuffer`, `SetLooping`, `SetMaximumHealthMode`, `SetMouseClickEnabled`, `SetMouseMotionEnabled`, `SetOrder`, `SetParent`, `SetPassThroughButtons`, `SetPlaying`, `SetPropagateMouseClicks`, `SetPropagateMouseMotion`, `SetRoundLayoutToNearestPixel`, `SetScaleAnimationMode`, `SetSmoothProgress`

## RequiresClubsInitialized (84)

`C_Club.AcceptInvitation`, `C_Club.AddClubStreamChatChannel`, `C_Club.AdvanceStreamViewMarker`, `C_Club.AreMembersReady`, `C_Club.AssignMemberRole`, `C_Club.CanResolvePlayerLocationFromClubMessageData`, `C_Club.ClearAutoAdvanceStreamViewMarker`, `C_Club.ClearClubPresenceSubscription`, `C_Club.CompareBattleNetDisplayName`, `C_Club.CreateClub`, `C_Club.CreateStream`, `C_Club.CreateTicket`, `C_Club.DeclineInvitation`, `C_Club.DestroyClub`, `C_Club.DestroyMessage`, `C_Club.DestroyStream`, `C_Club.DestroyTicket`, `C_Club.DoesAnyCommunityHaveUnreadMessages`, `C_Club.DoesCommunityHaveMembersOfTheOppositeFaction`, `C_Club.EditClub`, `C_Club.EditMessage`, `C_Club.EditStream`, `C_Club.Flush`, `C_Club.FocusCommunityStreams`, `C_Club.FocusMembers`, `C_Club.FocusStream`, `C_Club.GetAssignableRoles`, `C_Club.GetAvatarIdList`, `C_Club.GetClubCapacity`, `C_Club.GetClubInfo`, `C_Club.GetClubLimits`, `C_Club.GetClubMembers`, `C_Club.GetClubPrivileges`, `C_Club.GetClubStreamNotificationSettings`, `C_Club.GetCommunityNameResultText`, `C_Club.GetGuildClubId`, `C_Club.GetInfoFromLastCommunityChatLine`, `C_Club.GetInvitationCandidates`, `C_Club.GetInvitationInfo`, `C_Club.GetInvitationsForClub`, `C_Club.GetInvitationsForSelf`, `C_Club.GetLastTicketResponse`, `C_Club.GetMemberInfo`, `C_Club.GetMemberInfoForSelf`, `C_Club.GetMessageInfo`, `C_Club.GetMessageRanges`, `C_Club.GetMessagesBefore`, `C_Club.GetMessagesInRange`, `C_Club.GetStreamInfo`, `C_Club.GetStreamViewMarker`, `C_Club.GetStreams`, `C_Club.GetSubscribedClubs`, `C_Club.GetTickets`, `C_Club.IsAccountMuted`, `C_Club.IsBeginningOfStream`, `C_Club.IsEnabled`, `C_Club.IsRestricted`, `C_Club.IsSubscribedToStream`, `C_Club.KickMember`, `C_Club.LeaveClub`, `C_Club.RedeemTicket`, `C_Club.RequestInvitationsForClub`, `C_Club.RequestMoreMessagesBefore`, `C_Club.RequestTicket`, `C_Club.RequestTickets`, `C_Club.RevokeInvitation`, `C_Club.SendBattleTagFriendRequest`, `C_Club.SendCharacterInvitation`, `C_Club.SendInvitation`, `C_Club.SendMessage`, `C_Club.SendTitleFriendRequest`, `C_Club.SetAutoAdvanceStreamViewMarker`, `C_Club.SetAvatarTexture`, `C_Club.SetClubMemberNote`, `C_Club.SetClubPresenceSubscription`, `C_Club.SetClubStreamNotificationSettings`, `C_Club.SetCommunityID`, `C_Club.SetFavorite`, `C_Club.SetSocialQueueingEnabled`, `C_Club.ShouldAllowClubType`, `C_Club.UnfocusAllStreams`, `C_Club.UnfocusMembers`, `C_Club.UnfocusStream`, `C_Club.ValidateText`

## IsProtectedFunction (74)

`AddRoleset`, `AdjustPointsOffset`, `C_TooltipComparison.CompareItem`, `Clear`, `ClearAllPoints`, `ClearAllPoints`, `ClearAttribute`, `ClearAttributes`, `ClearPoint`, `ClearPointsOffset`, `Disable`, `Enable`, `EnableGamePadButton`, `EnableGamePadStick`, `EnableKeyboard`, `EnableMouse`, `EnableMouseMotion`, `EnableMouseWheel`, `FocusEnter`, `FocusExit`, `Hide`, `Lower`, `MouseDown`, `MouseUp`, `Raise`, `RegisterForClicks`, `RegisterForMouse`, `RemoveRoleset`, `ResizeToBoundsRect`, `SetAllPoints`, `SetClampRectInsets`, `SetClampedToScreen`, `SetCollapsesLayout`, `SetCooldown`, `SetCooldownDuration`, `SetCooldownFromDurationObject`, `SetCooldownFromExpirationTime`, `SetCooldownUNIX`, `SetEnabled`, `SetFixedFrameLevel`, `SetFixedFrameStrata`, `SetFrameLevel`, `SetFrameStrata`, `SetHeight`, `SetHitRectInsets`, `SetHorizontalScroll`, `SetHyperlinksEnabled`, `SetID`, `SetIgnoreParentScale`, `SetIgnoreParentScale`, `SetMouseClickEnabled`, `SetMouseMotionEnabled`, `SetParent`, `SetPassThroughButtons`, `SetPoint`, `SetPointsOffset`, `SetPropagateMouseClicks`, `SetPropagateMouseMotion`, `SetRolesets`, `SetRoundLayoutToNearestPixel`, `SetScale`, `SetScale`, `SetScrollChild`, `SetShown`, `SetSize`, `SetToDefaults`, `SetToplevel`, `SetUsingParentLevel`, `SetVerticalScroll`, `SetWidth`, `Show`, `StartMoving`, `StartSizing`, `StopMovingOrSizing`

## SecretWhenUnitStatsRestricted (63)

`GetArmorPenetration`, `GetAttackPowerForStat`, `GetAvoidance`, `GetBlockChance`, `GetCombatRating`, `GetCombatRatingBonus`, `GetCritChance`, `GetCritChanceFromStat`, `GetDodgeChance`, `GetDodgeChanceFromAttribute`, `GetExpertise`, `GetExpertisePercent`, `GetGlancingBlowChance`, `GetGlancingBlowPenalty`, `GetHaste`, `GetHitModifier`, `GetLifesteal`, `GetManaRegen`, `GetMastery`, `GetMasteryEffect`, `GetMeleeHaste`, `GetModResilienceDamageReduction`, `GetOffhandHitModifier`, `GetOverrideAPBySpellPower`, `GetOverrideSpellPowerByAP`, `GetParryChance`, `GetParryChanceFromAttribute`, `GetPetCritChance`, `GetPetDodgeChance`, `GetPetHitChanceModifier`, `GetPetMeleeHaste`, `GetPetSpellBonusDamage`, `GetPetSpellHitChanceModifier`, `GetPowerRegen`, `GetPowerRegenForPowerType`, `GetPvpPowerDamage`, `GetPvpPowerHealing`, `GetRangedAttackPowerForStat`, `GetRangedCritChance`, `GetRangedHaste`, `GetRangedHitModifier`, `GetShieldBlock`, `GetSpeed`, `GetSpellBonusDamage`, `GetSpellBonusHealing`, `GetSpellCritChance`, `GetSpellCritChanceFromStat`, `GetSpellHitModifier`, `GetSpellPenetration`, `GetSturdiness`, `GetUnitSpeed`, `GetVersatilityBonus`, `PlayerEffectiveAttackPower`, `UnitArmor`, `UnitAttackPower`, `UnitAttackSpeed`, `UnitDamage`, `UnitDefenseSkill`, `UnitRangedAttackPower`, `UnitRangedDamage`, `UnitSpellHaste`, `UnitStat`, `UnitWeaponAttackPower`

## ChecksForbiddenAspects (59)

`AddFontStrings`, `ClearFocus`, `ClearSVG`, `ClearScripts`, `ClearText`, `Click`, `CreateAnimation`, `FocusEnter`, `FocusExit`, `GetElapsed`, `GetElapsed`, `GetLoopState`, `GetProgress`, `GetProgress`, `GetRotation`, `GetScript`, `GetScript`, `GetScript`, `GetSmoothProgress`, `HasFocus`, `HookScript`, `HookScript`, `HookScript`, `IsDelaying`, `IsDone`, `IsDone`, `IsEventRegistered`, `IsMouseMotionFocus`, `IsPaused`, `IsPaused`, `IsPendingFinish`, `IsPlaying`, `IsPlaying`, `IsReverse`, `IsStopped`, `MouseDown`, `MouseUp`, `RegisterAllEvents`, `RegisterEvent`, `RegisterEventCallback`, `RegisterUnitEvent`, `RegisterUnitEventCallback`, `SetChildKey`, `SetColorTexture`, `SetCursorPosition`, `SetFocus`, `SetHyperlinkPropagateToParent`, `SetParent`, `SetSVG`, `SetScript`, `SetScript`, `SetScript`, `SetTarget`, `SetTargetKey`, `SetTargetName`, `SetTargetParent`, `SetToDefaults`, `UnregisterAllEvents`, `UnregisterEvent`

## SecretArgumentsAddAspect (56)

`Insert`, `SetAlpha`, `SetAlpha`, `SetAlpha`, `SetAlphaFromBoolean`, `SetAlphaFromBoolean`, `SetButtonState`, `SetCooldown`, `SetCooldownDuration`, `SetCooldownFromExpirationTime`, `SetCooldownUNIX`, `SetCursorPosition`, `SetDesaturated`, `SetDesaturation`, `SetDrawBling`, `SetDrawEdge`, `SetDrawSwipe`, `SetEdgeColor`, `SetEnabled`, `SetFormattedText`, `SetFormattedText`, `SetFrameLevel`, `SetFrameStrata`, `SetFromAlpha`, `SetHorizontalScroll`, `SetID`, `SetMinMaxValues`, `SetMinimumWidth`, `SetNumber`, `SetPadding`, `SetRadialProgressBarPercent`, `SetRotation`, `SetScale`, `SetScale`, `SetSecureText`, `SetShown`, `SetShown`, `SetSpriteSheetCell`, `SetStatusBarColor`, `SetStatusBarDesaturated`, `SetStatusBarDesaturation`, `SetSwipeColor`, `SetTexCoord`, `SetText`, `SetText`, `SetText`, `SetText`, `SetText`, `SetTextColor`, `SetTextToFit`, `SetToAlpha`, `SetToplevel`, `SetValue`, `SetVertexColor`, `SetVertexColorFromBoolean`, `SetVerticalScroll`

## RequiresActiveCommentator (53)

`C_Commentator.AddTrackedDefensiveAuras`, `C_Commentator.AddTrackedOffensiveAuras`, `C_Commentator.ClearCameraTarget`, `C_Commentator.ClearFollowTarget`, `C_Commentator.ClearLookAtTarget`, `C_Commentator.FindSpectatedUnit`, `C_Commentator.FollowPlayer`, `C_Commentator.FollowUnit`, `C_Commentator.ForceFollowTransition`, `C_Commentator.GetAdditionalCameraWeight`, `C_Commentator.GetAdditionalCameraWeightByToken`, `C_Commentator.GetAllPlayerOverrideNames`, `C_Commentator.GetCamera`, `C_Commentator.GetCameraPosition`, `C_Commentator.GetCombatEventInfo`, `C_Commentator.GetCommentatorMatchDataState`, `C_Commentator.GetIndirectSpellID`, `C_Commentator.GetNumPlayers`, `C_Commentator.GetPlayerAuraInfo`, `C_Commentator.GetPlayerAuraInfoByUnit`, `C_Commentator.GetPlayerCooldownInfo`, `C_Commentator.GetPlayerCooldownInfoByUnit`, `C_Commentator.GetPlayerCrowdControlInfo`, `C_Commentator.GetPlayerCrowdControlInfoByUnit`, `C_Commentator.GetPlayerData`, `C_Commentator.GetPlayerFlagInfo`, `C_Commentator.GetPlayerFlagInfoByUnit`, `C_Commentator.GetPlayerItemCooldownInfo`, `C_Commentator.GetPlayerItemCooldownInfoByUnit`, `C_Commentator.GetPlayerSpellCharges`, `C_Commentator.GetPlayerSpellChargesByUnit`, `C_Commentator.GetSmoothFollowTransitioning`, `C_Commentator.GetTrackedSpellID`, `C_Commentator.GetTrackedSpells`, `C_Commentator.GetTrackedSpellsByUnit`, `C_Commentator.GetUnitData`, `C_Commentator.HasTrackedAuras`, `C_Commentator.IsTrackedDefensiveAura`, `C_Commentator.IsTrackedOffensiveAura`, `C_Commentator.IsTrackedSpell`, `C_Commentator.IsTrackedSpellByUnit`, `C_Commentator.LookAtPlayer`, `C_Commentator.RequestPlayerCooldownInfo`, `C_Commentator.ResetTrackedAuras`, `C_Commentator.SetAdditionalCameraWeight`, `C_Commentator.SetAdditionalCameraWeightByToken`, `C_Commentator.SetCamera`, `C_Commentator.SetCameraCollision`, `C_Commentator.SetCameraPosition`, `C_Commentator.SetFollowCameraSpeeds`, `C_Commentator.SetSmoothFollowTransitioning`, `C_Commentator.SetTargetHeightOffset`, `C_Commentator.SnapCameraLookAtPoint`

## ConstSecretAccessor (46)

`CanApproximate`, `Evaluate`, `Evaluate`, `EvaluateDesiredUnitCount`, `EvaluateMaxInterval`, `EvaluateMinInterval`, `EvaluateUnpacked`, `Format`, `FormatNumber`, `FormatZero`, `GetAttribute`, `GetDebugName`, `GetFont`, `GetFontObject`, `GetFontObjectForAlphabet`, `GetFontStringByID`, `GetHeight`, `GetHighestFrameLevel`, `GetIndentedWordWrap`, `GetJustifyH`, `GetJustifyV`, `GetMaskTexture`, `GetPoint`, `GetPoint`, `GetPoint`, `GetPointByName`, `GetScript`, `GetScript`, `GetScript`, `GetShadowColor`, `GetShadowOffset`, `GetSignalTime`, `GetSize`, `GetSpacing`, `GetTextColor`, `GetVertexOffset`, `GetWidth`, `HasScript`, `HasScript`, `HasScript`, `HasSecretAspect`, `HasSignal`, `IsDrawLayerEnabled`, `IsEventRegistered`, `IsMouseOver`, `IsObjectType`

## SecretInChatMessagingLockdown (38)

`C_Calendar.EventGetInvite`, `C_Calendar.EventGetInviteResponseTime`, `C_Calendar.GetClubCalendarEvents`, `C_Calendar.GetDayEvent`, `C_ChatInfo.GetChatLineSenderGUID`, `C_ChatInfo.GetChatLineSenderName`, `C_ChatInfo.GetChatLineText`, `C_Club.GetClubInfo`, `C_Club.GetClubMembers`, `C_Club.GetInfoFromLastCommunityChatLine`, `C_Club.GetMemberInfo`, `C_Club.GetMessageInfo`, `C_Club.GetMessageRanges`, `C_Club.GetMessagesBefore`, `C_Club.GetMessagesInRange`, `C_Club.GetStreamInfo`, `C_Club.GetStreams`, `C_Club.GetSubscribedClubs`, `C_Club.IsBeginningOfStream`, `C_Club.RequestMoreMessagesBefore`, `C_LFGList.GetActiveEntryInfo`, `C_LFGList.GetApplicantInfo`, `C_LFGList.GetSearchResultInfo`, `C_LFGList.GetSearchResultLeaderInfo`, `C_LFGList.GetSearchResultPlayerInfo`, `C_VoiceChat.GetChannel`, `C_VoiceChat.GetChannelForChannelType`, `C_VoiceChat.GetChannelForCommunityStream`, `C_VoiceChat.GetMemberGUID`, `C_VoiceChat.GetMemberID`, `C_VoiceChat.GetMemberInfo`, `C_VoiceChat.GetMemberName`, `C_VoiceChat.IsMemberMutedForAll`, `C_VoiceChat.IsMemberSilenced`, `GetNextAvailableRaidTargetMarkerIndex`, `IsRaidMarkerActive`, `UnitIsAFK`, `UnitIsDND`

## RequiresFriendList (32)

`C_FriendList.AddFriend`, `C_FriendList.AddIgnore`, `C_FriendList.AddOrDelIgnore`, `C_FriendList.AddOrRemoveFriend`, `C_FriendList.DelIgnore`, `C_FriendList.DelIgnoreByIndex`, `C_FriendList.GetFriendInfo`, `C_FriendList.GetFriendInfoByIndex`, `C_FriendList.GetIgnoreName`, `C_FriendList.GetNumFriends`, `C_FriendList.GetNumIgnores`, `C_FriendList.GetNumOnlineFriends`, `C_FriendList.GetNumWhoResults`, `C_FriendList.GetSelectedFriend`, `C_FriendList.GetSelectedIgnore`, `C_FriendList.GetWhoInfo`, `C_FriendList.GetWhoRaceFilters`, `C_FriendList.IsFriend`, `C_FriendList.IsIgnored`, `C_FriendList.IsIgnoredByGuid`, `C_FriendList.IsLegacyFriendSystemEnabled`, `C_FriendList.IsOnIgnoredList`, `C_FriendList.RemoveFriend`, `C_FriendList.RemoveFriendByIndex`, `C_FriendList.SendWho`, `C_FriendList.SetFriendNotes`, `C_FriendList.SetFriendNotesByIndex`, `C_FriendList.SetSelectedFriend`, `C_FriendList.SetSelectedIgnore`, `C_FriendList.SetWhoToUi`, `C_FriendList.ShowFriends`, `C_FriendList.SortWho`

## SecretWhenUnitIdentityRestricted (32)

`C_ScenarioInfo.GetUnitCriteriaProgressValues`, `C_SpecializationInfo.GetInspectSpecialization`, `C_Spell.IsActiveSpell`, `UnitClass`, `UnitClassBase`, `UnitCreatureFamily`, `UnitCreatureID`, `UnitCreatureType`, `UnitFullName`, `UnitGUID`, `UnitGetAvailableRoles`, `UnitGroupRolesAssigned`, `UnitGroupRolesAssignedEnum`, `UnitHasEffectivelyTankAura`, `UnitHonorLevel`, `UnitInRaid`, `UnitIsGroupAssistant`, `UnitIsGroupLeader`, `UnitIsOwnerOrControllerOfUnit`, `UnitIsPVP`, `UnitIsRaidOfficer`, `UnitLeadsAnyGroup`, `UnitNameFromGUID`, `UnitNameUnmodified`, `UnitOwnerGUID`, `UnitPVPName`, `UnitPhaseReason`, `UnitRace`, `UnitResistance`, `UnitSex`, `UnitSexBase`, `UnitTokenFromGUID`

## SecureHooksAllowed=False (26)

`C_RestrictedActions.CheckAllowProtectedFunctions`, `CreateFromMixins`, `CreateSecureDelegate`, `GetForbiddenObjectTable`, `Mixin`, `RegisterEventCallback`, `RegisterUnitEventCallback`, `UnregisterEventCallback`, `UnregisterUnitEventCallback`, `canaccessallvalues`, `canaccesssecrets`, `canaccesstable`, `canaccessvalue`, `dropsecretaccess`, `dumpobject`, `hasanysecretvalues`, `issecrettable`, `issecretvalue`, `mapvalues`, `scrub`, `scrubsecretvalues`, `secretunwrap`, `secretwrap`, `securecallmethod`, `securecopy`, `settablesecurity`

## RequiresValidActionSlot (25)

`C_ActionBar.GetActionAutocast`, `C_ActionBar.GetActionChargeDuration`, `C_ActionBar.GetActionCharges`, `C_ActionBar.GetActionCooldown`, `C_ActionBar.GetActionCooldownDuration`, `C_ActionBar.GetActionDisplayCount`, `C_ActionBar.GetActionLossOfControlCooldownDuration`, `C_ActionBar.GetActionLossOfControlCooldownInfo`, `C_ActionBar.GetActionText`, `C_ActionBar.GetActionTexture`, `C_ActionBar.GetActionUseCount`, `C_ActionBar.HasAction`, `C_ActionBar.HasRangeRequirements`, `C_ActionBar.IsActionInRange`, `C_ActionBar.IsAttackAction`, `C_ActionBar.IsAutoRepeatAction`, `C_ActionBar.IsConsumableAction`, `C_ActionBar.IsCurrentAction`, `C_ActionBar.IsEquippedAction`, `C_ActionBar.IsItemAction`, `C_ActionBar.IsMacroActionWithShowTooltip`, `C_ActionBar.IsStackableAction`, `C_ActionBar.IsUsableAction`, `C_ActionBar.RegisterActionUIButton`, `C_ActionBar.UsesActionText`

## RequiresUnitAuraAccess (24)

`C_TooltipInfo.GetUnitAura`, `C_TooltipInfo.GetUnitAuraByAuraInstanceID`, `C_TooltipInfo.GetUnitBuff`, `C_TooltipInfo.GetUnitBuffByAuraInstanceID`, `C_TooltipInfo.GetUnitDebuff`, `C_TooltipInfo.GetUnitDebuffByAuraInstanceID`, `C_UnitAuras.CancelAuraByInstanceID`, `C_UnitAuras.DoesAuraHaveExpirationTime`, `C_UnitAuras.GetAuraApplicationDisplayCount`, `C_UnitAuras.GetAuraBaseDuration`, `C_UnitAuras.GetAuraCasterGUID`, `C_UnitAuras.GetAuraDataByAuraInstanceID`, `C_UnitAuras.GetAuraDataByIndex`, `C_UnitAuras.GetAuraDataBySlot`, `C_UnitAuras.GetAuraDispelTypeColor`, `C_UnitAuras.GetAuraDuration`, `C_UnitAuras.GetAuraSlots`, `C_UnitAuras.GetBuffDataByIndex`, `C_UnitAuras.GetDebuffDataByIndex`, `C_UnitAuras.GetRefreshCarryOverDuration`, `C_UnitAuras.GetRefreshExtendedDuration`, `C_UnitAuras.GetUnitAuraInstanceIDs`, `C_UnitAuras.GetUnitAuras`, `C_UnitAuras.IsAuraFilteredOutByInstanceID`

## SecretWhenAnchoringSecret (23)

`CalculateScreenAreaFromCharacterSpan`, `FindCharacterIndexAtCoordinate`, `GetBottom`, `GetCenter`, `GetHeight`, `GetLeft`, `GetNumLines`, `GetPoint`, `GetPointByName`, `GetRect`, `GetRight`, `GetScaledRect`, `GetSize`, `GetStringHeight`, `GetStringWidth`, `GetTop`, `GetUnboundedStringWidth`, `GetUnboundedStringWidthForText`, `GetWidth`, `GetWrappedWidth`, `Intersects`, `IsMouseOver`, `IsTruncated`

## SecretWhenUnitAuraRestricted (23)

`C_Spell.GetSpellMaxCumulativeAuraApplications`, `C_Spell.IsActiveSpell`, `C_TooltipInfo.GetUnitAura`, `C_TooltipInfo.GetUnitAuraByAuraInstanceID`, `C_TooltipInfo.GetUnitBuff`, `C_TooltipInfo.GetUnitBuffByAuraInstanceID`, `C_TooltipInfo.GetUnitDebuff`, `C_TooltipInfo.GetUnitDebuffByAuraInstanceID`, `C_UnitAuras.DoesAuraHaveExpirationTime`, `C_UnitAuras.GetAuraApplicationDisplayCount`, `C_UnitAuras.GetAuraBaseDuration`, `C_UnitAuras.GetAuraCasterGUID`, `C_UnitAuras.GetAuraDataByAuraInstanceID`, `C_UnitAuras.GetAuraDataByIndex`, `C_UnitAuras.GetAuraDataBySlot`, `C_UnitAuras.GetAuraDataBySpellName`, `C_UnitAuras.GetAuraDispelTypeColor`, `C_UnitAuras.GetBuffDataByIndex`, `C_UnitAuras.GetDebuffDataByIndex`, `C_UnitAuras.GetPlayerAuraBySpellID`, `C_UnitAuras.GetRefreshCarryOverDuration`, `C_UnitAuras.GetRefreshExtendedDuration`, `C_UnitAuras.GetUnitAuraBySpellID`

## CheckAllowChangeParent (20)

`AddFontStrings`, `SetCheckedTexture`, `SetColorAlphaTexture`, `SetColorAlphaThumbTexture`, `SetColorValueTexture`, `SetColorValueThumbTexture`, `SetColorWheelTexture`, `SetColorWheelThumbTexture`, `SetDisabledCheckedTexture`, `SetDisabledTexture`, `SetFontString`, `SetHighlightTexture`, `SetNormalTexture`, `SetParent`, `SetParent`, `SetParent`, `SetPushedTexture`, `SetScrollChild`, `SetStatusBarTexture`, `SetThumbTexture`

## SecretReturns (19)

`C_CombatText.GetCurrentEventInfo`, `C_PvP.GetArenaOpponentSpec`, `C_SpellDiminish.ShouldTrackSpellDiminishCategory`, `ClosestGameObjectPosition`, `ClosestUnitPosition`, `GetRaidTargetIndex`, `PlayerIsSpellTarget`, `UnitCastingDuration`, `UnitGetIncomingHeals`, `UnitGetTotalAbsorbs`, `UnitGetTotalHealAbsorbs`, `UnitHealth`, `UnitHealthMissing`, `UnitHealthPercent`, `UnitInRange`, `UnitPercentHealthFromGUID`, `UnitPowerBarTimerInfo`, `UnitSpellTargetClass`, `UnitSpellTargetName`

## ReturnsNeverSecret (16)

`Copy`, `Copy`, `Copy`, `Copy`, `Copy`, `Copy`, `GetDamageAbsorbClampMode`, `GetHealAbsorbClampMode`, `GetHealAbsorbMode`, `GetIncomingHealClampMode`, `GetIncomingHealOverflowPercent`, `GetMaximumHealthMode`, `HasSecretValues`, `HasSecretValues`, `HasSecretValues`, `HasSecretValues`

## SecretWhenCooldownsRestricted (15)

`C_ActionBar.GetActionCharges`, `C_ActionBar.GetActionCooldown`, `C_ActionBar.GetActionDisplayCount`, `C_ActionBar.GetActionLossOfControlCooldownInfo`, `C_ActionBar.GetActionUseCount`, `C_Spell.GetLastCategoryCooldownSource`, `C_Spell.GetSpellCastCount`, `C_Spell.GetSpellCharges`, `C_Spell.GetSpellCooldown`, `C_Spell.GetSpellDisplayCount`, `C_Spell.GetSpellLossOfControlCooldownInfo`, `C_SpellBook.GetSpellBookItemCastCount`, `C_SpellBook.GetSpellBookItemCharges`, `C_SpellBook.GetSpellBookItemCooldown`, `C_SpellBook.GetSpellBookItemLossOfControlCooldownInfo`

## RequiresRecentAllies (12)

`C_RecentAllies.CanSetRecentAllyNote`, `C_RecentAllies.GetRecentAllies`, `C_RecentAllies.GetRecentAllyByFullName`, `C_RecentAllies.GetRecentAllyByGUID`, `C_RecentAllies.IsRecentAllyByFullName`, `C_RecentAllies.IsRecentAllyByGUID`, `C_RecentAllies.IsRecentAllyDataReady`, `C_RecentAllies.IsRecentAllyPinned`, `C_RecentAllies.SearchRecentAllies`, `C_RecentAllies.SetRecentAllyNote`, `C_RecentAllies.SetRecentAllyPinned`, `C_RecentAllies.TryRequestRecentAlliesData`

## RequiresValidTimelineEvent (12)

`C_EncounterTimeline.CancelScriptEvent`, `C_EncounterTimeline.FinishScriptEvent`, `C_EncounterTimeline.GetEventColor`, `C_EncounterTimeline.GetEventInfo`, `C_EncounterTimeline.GetEventState`, `C_EncounterTimeline.GetEventTimeElapsed`, `C_EncounterTimeline.GetEventTimeRemaining`, `C_EncounterTimeline.GetEventTrack`, `C_EncounterTimeline.IsEventBlocked`, `C_EncounterTimeline.PauseScriptEvent`, `C_EncounterTimeline.ResumeScriptEvent`, `C_EncounterTimeline.SetEventIconTextures`

## RequiresCommentator (10)

`C_Commentator.EnterInstance`, `C_Commentator.ExitInstance`, `C_Commentator.GetCurrentMapID`, `C_Commentator.GetInstanceInfo`, `C_Commentator.GetMapInfo`, `C_Commentator.GetWargameInfo`, `C_Commentator.SetMapAndInstanceIndex`, `C_Commentator.StartWargame`, `C_Commentator.UpdateMapInfo`, `C_Commentator.UpdatePlayerInfo`

## RequiresTimedSignalMapAccess (8)

`CancelAllSignals`, `CancelSignal`, `GetNextSignal`, `GetSignalCount`, `GetSignalTime`, `HasSignal`, `SignalAfter`, `SignalAt`

## RequiresValidUnitAuraInstance (8)

`C_UnitAuras.DoesAuraHaveExpirationTime`, `C_UnitAuras.GetAuraApplicationDisplayCount`, `C_UnitAuras.GetAuraBaseDuration`, `C_UnitAuras.GetAuraCasterGUID`, `C_UnitAuras.GetAuraDispelTypeColor`, `C_UnitAuras.GetAuraDuration`, `C_UnitAuras.GetRefreshCarryOverDuration`, `C_UnitAuras.GetRefreshExtendedDuration`

## SecretWhenCurveSecret (8)

`C_UnitAuras.GetAuraDispelTypeColor`, `EvaluateElapsedDuration`, `EvaluateElapsedPercent`, `EvaluateRemainingDuration`, `EvaluateRemainingPercent`, `EvaluateTotalDuration`, `UnitHealthPercent`, `UnitPowerPercent`

## AddsForbiddenAspects (7)

`RegisterAllEvents`, `RegisterEvent`, `RegisterEventCallback`, `RegisterUnitEvent`, `RegisterUnitEventCallback`, `UnregisterAllEvents`, `UnregisterEvent`

## RequiresAssignableScript (6)

`HookScript`, `HookScript`, `HookScript`, `SetScript`, `SetScript`, `SetScript`

## SecretWhenUnitPowerRestricted (6)

`GetComboPoints`, `GetUnitChargedPowerPoints`, `UnitPartialPower`, `UnitPower`, `UnitPowerMissing`, `UnitPowerPercent`

## RequiresLimitedInput (5)

`SetCursorPosition`, `SimulateMouseClick`, `SimulateMouseDown`, `SimulateMouseUp`, `SimulateMouseWheel`

## RequiresValidAndPublicCVar (5)

`C_CVar.GetCVarDefault`, `C_CVar.RemoveTempCVar`, `C_CVar.SetCVar`, `C_CVar.SetCVarBitfield`, `C_CVar.SetTempCVar`

## RequiresValidFontAsset (5)

`SetFont`, `SetFont`, `SetFont`, `SetFont`, `SetFont`

## RequiresValidFontHeight (5)

`SetFont`, `SetFont`, `SetFont`, `SetFont`, `SetFont`

## SecretWhenUnitSpellCastRestricted (5)

`GetUnitEmpowerHoldAtMaxTime`, `GetUnitEmpowerMinHoldTime`, `GetUnitEmpowerStageDuration`, `UnitCastingInfo`, `UnitChannelInfo`

## MouseFocusValidForLimitedInput (4)

`SimulateMouseClick`, `SimulateMouseDown`, `SimulateMouseUp`, `SimulateMouseWheel`

## RequiresNonReadOnlyCVar (4)

`C_CVar.RemoveTempCVar`, `C_CVar.SetCVar`, `C_CVar.SetCVarBitfield`, `C_CVar.SetTempCVar`

## RequiresNonSecureCVar (4)

`C_CVar.RemoveTempCVar`, `C_CVar.SetCVar`, `C_CVar.SetCVarBitfield`, `C_CVar.SetTempCVar`

## RequiresValidInviteTarget (4)

`C_PartyInfo.ConfirmInviteUnit`, `C_PartyInfo.ConfirmRequestInviteFromUnit`, `C_PartyInfo.InviteUnit`, `C_PartyInfo.RequestInviteFromUnit`

## SecretWhenInCombat (4)

`C_DamageMeter.GetCombatSessionFromID`, `C_DamageMeter.GetCombatSessionFromType`, `C_DamageMeter.GetCombatSessionSourceFromID`, `C_DamageMeter.GetCombatSessionSourceFromType`

## RequiresCanChangeHitTestPoints (3)

`ClearAllHitTestPoints`, `SetAllHitTestPoints`, `SetHitTestPoints`

## RequiresDeclassifiedUnitIdentity (3)

`C_CombatText.SetActiveUnit`, `SetModelByUnit`, `SetUnit`

## RequiresNonSecretAura (3)

`C_UnitAuras.GetAuraDataBySpellName`, `C_UnitAuras.GetPlayerAuraBySpellID`, `C_UnitAuras.GetUnitAuraBySpellID`

## RequiresSpellDiminishUI (3)

`C_SpellDiminish.GetAllSpellDiminishCategories`, `C_SpellDiminish.GetSpellDiminishCategoryInfo`, `C_SpellDiminish.ShouldTrackSpellDiminishCategory`

## RequiresSupportedScript (3)

`GetScript`, `GetScript`, `GetScript`

## SecretWhenLuaTableHasSecretKeys (3)

`table.count`, `table.getcountinfo`, `table.isempty`

## SecretWhenNumericFormatterSecret (3)

`FormatElapsedDuration`, `FormatRemainingDuration`, `FormatTotalDuration`

## CheckAllowInheritForbiddenLayoutAspects (2)

`SetAllPoints`, `SetPoint`

## RequiresFontStringTextAccess (2)

`CalculateScreenAreaFromCharacterSpan`, `FindCharacterIndexAtCoordinate`

## RequiresRestrictedAbbreviationBreakpoints (2)

`CreateAbbreviateConfig`, `SetAbbreviateNumberData`

## RequiresValidAbbreviationBreakpoints (2)

`AddBreakpoint`, `SetBreakpoints`

## RestrictedForMacroChatMessages (2)

`C_BattleNet.SendWhisper`, `C_ChatInfo.SendChatMessage`

## SecretInActivePvPMatch (2)

`C_PvP.GetScoreInfo`, `C_PvP.GetScoreInfoByPlayerGuid`

## SecretWhenEncounterEvent (2)

`C_EncounterTimeline.GetEventColor`, `C_EncounterTimeline.GetEventInfo`

## SecretWhenLossOfControlRestricted (2)

`C_LossOfControl.GetActiveLossOfControlData`, `C_LossOfControl.GetActiveLossOfControlDataByUnit`

## SecretWhenTotemSlotSecret (2)

`GetTotemInfo`, `GetTotemTimeLeft`

## SecretWhenUnitPossessionRestricted (2)

`UnitIsCharmed`, `UnitIsPossessed`

## SecretWhenUnitThreatStateRestricted (2)

`UnitThreatLeadSituation`, `UnitThreatSituation`

## SecretWhenUnitThreatValuesRestricted (2)

`UnitDetailedThreatSituation`, `UnitThreatPercentageOfLead`

## RequireNPERestricted (1)

`C_Tutorial.GetCombatEventInfo`

## RequiresComparableUnitTokens (1)

`UnitIsUnit`

## RequiresIndexInRange (1)

`C_CVar.SetCVarBitfield`

## RequiresPlayerPositionAccess (1)

`C_Navigation.GetDistance`

## RequiresScriptObjectAlphaAccess (1)

`GetEffectiveAlpha`

## RequiresScriptObjectDesaturationAccess (1)

`IsDesaturated`

## RequiresStatusBarDesaturationAccess (1)

`IsStatusBarDesaturated`

## RequiresUnitIdentityAccess (1)

`UnitCreatureID`

## SecretWhenLossOfControlInfoRestricted (1)

`C_PvP.GetArenaCrowdControlInfo`

## SecretWhenUnitComparisonRestricted (1)

`UnitIsUnit`

## SecretWhenUnitHealthMaxRestricted (1)

`UnitHealthMax`

## SecretWhenUnitNameIdentityRestricted (1)

`UnitName`

## SecretWhenUnitPowerMaxRestricted (1)

`UnitPowerMax`

## TransliteratorAllowed (1)

`C_Intl.Transliterate`
