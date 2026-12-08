---
title: Ref API - C_ActionBar
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ActionBar` (namespace `C_ActionBar`) : 73 fonctions, 15 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ActionBar.EnableActionRangeCheck(actionID, enable)`
- Statut : **verifie en jeu : present**
- Role : Used in conjunction with ActionRangeCheckUpdate to inform the UI when an action goes in or out of range with its current target.
- Usage dans l'UI Blizzard : 2 appels (ActionBar)
- Arguments : actionID: luaIndex; enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.FindAssistedCombatActionButtons(setToSearch) -> slots`
- Statut : **verifie en jeu : present**
- Role : Returns the list of action bar slots that contain the Assisted Combat action spell.
- Arguments : setToSearch: ActionBarSet = All
- Retours : slots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.FindFlyoutActionButtons(flyoutID, setToSearch) -> slots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar)
- Arguments : flyoutID: number; setToSearch: ActionBarSet = All
- Retours : slots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.FindPetActionButtons(petActionID, setToSearch) -> slots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar)
- Arguments : petActionID: number; setToSearch: ActionBarSet = All
- Retours : slots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.FindSpellActionButtons(spellID, setToSearch) -> slots`
- Statut : **verifie en jeu : present**
- Role : Returns the list of action bar slots that contain a specified spell.
- Usage dans l'UI Blizzard : 3 appels (ActionBar)
- Arguments : spellID: SpellIdentifier; setToSearch: ActionBarSet = All
- Retours : slots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_ActionBar.ForceUpdateAction(slotID, suppressEvents)`
- Statut : **verifie en jeu : present**
- Role : Force updates some internals for an action button slot.
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : slotID: luaIndex; suppressEvents: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionAutocast(actionID) -> autocastAllowed, autocastEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : autocastAllowed: bool; autocastEnabled: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionBarPage() -> currentPage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (ActionBar, FrameXML, ActionBarController)
- Retours : currentPage: luaIndex

### `C_ActionBar.GetActionChargeDuration(actionID) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active recharge time for an action.
- Arguments : actionID: luaIndex
- Retours : duration: LuaDurationObject
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionCharges(actionID) -> chargeInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : actionID: luaIndex
- Retours : chargeInfo: SpellChargeInfo
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_ActionBar.GetActionCooldown(actionID) -> cooldownInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : actionID: luaIndex
- Retours : cooldownInfo: SpellCooldownInfo
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_ActionBar.GetActionCooldownDuration(actionID, ignoreGCD) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active cooldown duration for an action.
- Arguments : actionID: luaIndex; ignoreGCD: bool = False
- Retours : duration: LuaDurationObject
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionDisplayCount(actionID, maxDisplayCount, replacementString) -> displayCount`
- Statut : **verifie en jeu : present**
- Role : Depending on the action type, return a string that is either the use count or number of charges. If value is beyond the display count parameter, returns the replacementString (defaults to '*').
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : actionID: luaIndex; maxDisplayCount: number = 9999; replacementString: cstring = *
- Retours : displayCount: string
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_ActionBar.GetActionLossOfControlCooldownDuration(actionID) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active loss of control cooldown duration for an action.
- Arguments : actionID: luaIndex
- Retours : duration: LuaDurationObject
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionLossOfControlCooldownInfo(actionID) -> lossOfControlInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : actionID: luaIndex
- Retours : lossOfControlInfo: SpellLossOfControlInfo
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_ActionBar.GetActionText(actionID) -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : text: string
- Restrictions : MayReturnNothing, RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionTexture(actionID) -> textureFileID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (ActionBar, SpellPickUpIndicator, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : textureFileID: fileID
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetActionUseCount(actionID) -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : count: number
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_ActionBar.GetBonusBarIndex() -> bonusBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Tutorials, FrameXML, DeprecatedActionBar)
- Retours : bonusBarIndex: luaIndex

### `C_ActionBar.GetBonusBarIndexForSlot(slotID) -> bonusBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : slotID: luaIndex
- Retours : bonusBarIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetBonusBarOffset() -> bonusBarOffset`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials, DeprecatedActionBar)
- Retours : bonusBarOffset: number

### `C_ActionBar.GetExtraBarIndex() -> extraBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, DeprecatedActionBar)
- Retours : extraBarIndex: luaIndex

### `C_ActionBar.GetItemActionOnEquipSpellID(actionID) -> onEquipSpellID`
- Statut : **verifie en jeu : present**
- Arguments : actionID: luaIndex
- Retours : onEquipSpellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetMultiCastBarIndex() -> multiCastBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, DeprecatedActionBar)
- Retours : multiCastBarIndex: luaIndex

### `C_ActionBar.GetOverrideBarIndex() -> overrideBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (OverrideActionBar, DeprecatedActionBar, ActionBarController)
- Retours : overrideBarIndex: luaIndex

### `C_ActionBar.GetOverrideBarSkin() -> textureFileID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (OverrideActionBar, ActionBarController, DeprecatedActionBar)
- Retours : textureFileID: fileID?

### `C_ActionBar.GetPetActionPetBarIndices(petActionID, setToSearch) -> slots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar)
- Arguments : petActionID: number; setToSearch: ActionBarSet = All
- Retours : slots: table<luaIndex>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetProfessionQuality(actionID) -> quality`
- Statut : **verifie en jeu : present**
- Arguments : actionID: luaIndex
- Retours : quality: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetProfessionQualityInfo(actionID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : actionID: luaIndex
- Retours : info: CraftingQualityInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetSpell(actionID) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : actionID: luaIndex
- Retours : spellID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.GetTempShapeshiftBarIndex() -> tempShapeshiftBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (DeprecatedActionBar, ActionBarController, ActionBar)
- Retours : tempShapeshiftBarIndex: luaIndex

### `C_ActionBar.GetVehicleBarIndex() -> vehicleBarIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (OverrideActionBar, DeprecatedActionBar, ActionBarController)
- Retours : vehicleBarIndex: luaIndex

### `C_ActionBar.HasAction(actionID) -> hasAction`
- Statut : **verifie en jeu : present**
- Role : Returns true if an actionbar slot is populated with an action.
- Usage dans l'UI Blizzard : 15 appels (ActionBar, SpellPickUpIndicator, GamepadActionBars)
- Arguments : actionID: luaIndex
- Retours : hasAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasAssistedCombatActionButtons(setToSearch) -> hasButtons`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ActionBar, PlayerSpells)
- Arguments : setToSearch: ActionBarSet = All
- Retours : hasButtons: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasBonusActionBar() -> hasBonusActionBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ActionBarController, ActionBar, GamepadActionBars)
- Retours : hasBonusActionBar: bool

### `C_ActionBar.HasExtraActionBar() -> hasExtraActionBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ActionBar, DeprecatedActionBar)
- Retours : hasExtraActionBar: bool

### `C_ActionBar.HasFlyoutActionButtons(flyoutID, setToSearch) -> hasFlyoutActionButtons`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : flyoutID: number; setToSearch: ActionBarSet = All
- Retours : hasFlyoutActionButtons: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasOverrideActionBar() -> hasOverrideActionBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ActionBarController, DeprecatedActionBar, ActionBar)
- Retours : hasOverrideActionBar: bool

### `C_ActionBar.HasPetActionButtons(petActionID, setToSearch) -> hasPetActionButtons`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : petActionID: number; setToSearch: ActionBarSet = All
- Retours : hasPetActionButtons: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasPetActionPetBarIndices(petActionID, setToSearch) -> hasPetActionPetBarIndices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : petActionID: number; setToSearch: ActionBarSet = All
- Retours : hasPetActionPetBarIndices: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasRangeRequirements(actionID) -> hasRangeRequirements`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : hasRangeRequirements: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.HasSpellActionButtons(spellID, setToSearch) -> hasSpellActionButtons`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier; setToSearch: ActionBarSet = All
- Retours : hasSpellActionButtons: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ActionBar.HasTempShapeshiftActionBar() -> hasTempShapeshiftActionBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ActionBarController, DeprecatedActionBar, ActionBar)
- Retours : hasTempShapeshiftActionBar: bool

### `C_ActionBar.HasVehicleActionBar() -> hasVehicleActionBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (ActionBarController, OverrideActionBar, ZoneAbility)
- Retours : hasVehicleActionBar: bool

### `C_ActionBar.IsActionInRange(actionID, target) -> isInRange`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex; target: UnitToken?
- Retours : isInRange: bool?
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsAssistedCombatAction(slotID) -> isAssistedCombatAction`
- Statut : **verifie en jeu : present**
- Role : Returns whether the given action button contains the Assisted Combat action spell.
- Usage dans l'UI Blizzard : 4 appels (ActionBar)
- Arguments : slotID: luaIndex
- Retours : isAssistedCombatAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsAttackAction(actionID) -> isAttackAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ActionBar, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isAttackAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsAutoCastPetAction(slotID) -> isAutoCastPetAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ActionBar)
- Arguments : slotID: luaIndex
- Retours : isAutoCastPetAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsAutoRepeatAction(actionID) -> isAutoRepeatAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ActionBar, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isAutoRepeatAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsConsumableAction(actionID) -> isConsumableAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isConsumableAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsCurrentAction(actionID) -> isCurrentAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isCurrentAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsEnabledAutoCastPetAction(slotID) -> isEnabledAutoCastPetAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : slotID: luaIndex
- Retours : isEnabledAutoCastPetAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsEquippedAction(actionID) -> isEquippedAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : actionID: luaIndex
- Retours : isEquippedAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsEquippedGearOutfitAction(slotID) -> isEquippedGearOutfitAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : slotID: luaIndex
- Retours : isEquippedGearOutfitAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsHarmfulAction(actionID, useNeutral) -> isHarmful`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : actionID: luaIndex; useNeutral: bool
- Retours : isHarmful: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsHelpfulAction(actionID, useNeutral) -> isHelpful`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : actionID: luaIndex; useNeutral: bool
- Retours : isHelpful: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsHighestSpellRank(spellID) -> isHighestRank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : spellID: SpellIdentifier
- Retours : isHighestRank: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsInterruptAction(slotID) -> isInterruptAction`
- Statut : **verifie en jeu : present**
- Role : Returns whether the given action button contains a spell that can interrupt spellcasting.
- Usage dans l'UI Blizzard : 1 appels (Tutorials)
- Arguments : slotID: luaIndex
- Retours : isInterruptAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsItemAction(actionID) -> isItemAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : actionID: luaIndex
- Retours : isItemAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsMacroActionWithShowTooltip(actionID) -> isMacroActionWithShowTooltip`
- Statut : **verifie en jeu : present**
- Role : Returns whether the given action button contains a macro with an explicit #showtooltip directive.
- Usage dans l'UI Blizzard : 2 appels (SharedXML)
- Arguments : actionID: luaIndex
- Retours : isMacroActionWithShowTooltip: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsOnBarOrSpecialBar(spellID, setToSearch) -> isOnBarOrSpecialBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PlayerSpells, MicroMenu, UIPanels_Game)
- Arguments : spellID: SpellIdentifier; setToSearch: ActionBarSet = All
- Retours : isOnBarOrSpecialBar: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ActionBar.IsPossessBarVisible() -> isPossessBarVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ActionBar, DeprecatedActionBar)
- Retours : isPossessBarVisible: bool

### `C_ActionBar.IsStackableAction(actionID) -> isStackableAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isStackableAction: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.IsUsableAction(actionID) -> isUsable, isLackingResources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (NewPlayerExperience, ActionBar, DeprecatedActionBar)
- Arguments : actionID: luaIndex
- Retours : isUsable: bool; isLackingResources: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.PutActionInSlot(slotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ActionBar)
- Arguments : slotID: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.RegisterActionUIButton(checkboxFrame, actionID, cooldownFrame)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedActionBar, ActionBar)
- Arguments : checkboxFrame: SimpleCheckbox; actionID: luaIndex; cooldownFrame: CooldownFrame
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

### `C_ActionBar.SetActionBarPage(pageIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (FrameXML, ChatFrameBase, ActionBar)
- Arguments : pageIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.ShouldOverrideBarShowHealthBar() -> showHealthBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OverrideActionBar)
- Retours : showHealthBar: bool

### `C_ActionBar.ShouldOverrideBarShowManaBar() -> showManaBar`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (OverrideActionBar)
- Retours : showManaBar: bool

### `C_ActionBar.ShouldShowKeyring() -> isKeyringEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (UIPanels_Game, MainMenuBarBagButtons, FrameXMLUtil)
- Retours : isKeyringEnabled: bool

### `C_ActionBar.ToggleAutoCastPetAction(slotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ActionBar)
- Arguments : slotID: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.UnregisterActionUIButton(checkboxFrame)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (GamepadActionBars)
- Arguments : checkboxFrame: SimpleCheckbox
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ActionBar.UsesActionText(actionID) -> usesActionText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ActionBar)
- Arguments : actionID: luaIndex
- Retours : usesActionText: bool
- Restrictions : RequiresValidActionSlot, SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTION_RANGE_CHECK_UPDATE`
- Role : Used in conjunction with EnableActionRangeCheck to inform the UI when an action goes in or out of range with its current target.
- Arguments : slot: luaIndex; isInRange: bool; checksRange: bool

### `ACTION_USABLE_CHANGED`
- Arguments : changes: table<ActionUsableState>

### `ACTIONBAR_HIDEGRID`
- Arguments : aucun documente

### `ACTIONBAR_PAGE_CHANGED`
- Arguments : aucun documente

### `ACTIONBAR_SHOW_BOTTOMLEFT`
- Arguments : aucun documente

### `ACTIONBAR_SHOWGRID`
- Arguments : aucun documente

### `ACTIONBAR_SLOT_CHANGED`
- Arguments : slot: number

### `ACTIONBAR_UPDATE_COOLDOWN`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `ACTIONBAR_UPDATE_STATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `ACTIONBAR_UPDATE_USABLE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PET_BAR_UPDATE`
- Arguments : aucun documente

### `UPDATE_BONUS_ACTIONBAR`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `UPDATE_EXTRA_ACTIONBAR`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `UPDATE_MULTI_CAST_ACTIONBAR`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `UPDATE_OVERRIDE_ACTIONBAR`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `ActionBarSet` (Enumeration)
- Valeurs : None=0, Mkb=1, Gamepad=2, All=3

