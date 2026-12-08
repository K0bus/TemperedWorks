---
title: Ref API - C_Spell
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Spell` (namespace `C_Spell`) : 71 fonctions, 6 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Spell.CancelAutoRepeatSpell() -> wasCancelled`
- Statut : **verifie en jeu : present**
- Role : Cancels the player's active auto repeat spell, if any
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Retours : wasCancelled: bool
- Restrictions : HasRestrictions

### `C_Spell.CancelItemTempEnchantment(weaponSlot, enchantmentType)`
- Statut : **verifie en jeu : present**
- Role : Cancel a temporary enchantment on an item
- Arguments : weaponSlot: WeaponSlot; enchantmentType: ItemEnchantType
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Spell.CancelSpellByID(spellID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GamepadActionBars, ChatFrameBase)
- Arguments : spellID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Spell.DoesSpellExist(spellIdentifier) -> spellExists`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell exists, regardless of whether the player has learned it
- Usage dans l'UI Blizzard : 3 appels (Deprecated, ChatFrameBase, ObjectAPI)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : spellExists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.EnableSpellRangeCheck(spellIdentifier, enable)`
- Statut : **verifie en jeu : present**
- Role : Used in conjunction with SpellRangeCheckUpdate to inform the UI when a spell goes in or out of range with the current target.
- Usage dans l'UI Blizzard : 2 appels (CooldownViewer)
- Arguments : spellIdentifier: SpellIdentifier; enable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.GetAuraStatChanges(spellID) -> healthChange, powerTypeChanges`
- Statut : **verifie en jeu : present**
- Arguments : spellID: number
- Retours : healthChange: number; powerTypeChanges: table<PowerTypeChange>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.GetBaseSpell(spellIdentifier, spec) -> baseSpellID`
- Statut : **verifie en jeu : present**
- Arguments : spellIdentifier: SpellIdentifier; spec: number = 0
- Retours : baseSpellID: number
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.GetDeadlyDebuffInfo(spellIdentifier) -> deadlyDebuffInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BuffFrame)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : deadlyDebuffInfo: DeadlyDebuffInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetItemCooldown(itemID) -> spellCooldownInfo`
- Statut : **verifie en jeu : present**
- Role : Returns nil if the item is not found or on cooldown
- Usage dans l'UI Blizzard : 2 appels (CooldownViewer, Collections)
- Arguments : itemID: number
- Retours : spellCooldownInfo: SpellCooldownInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetItemModifiedAppearancesApplied(spellID) -> itemModifiedAppearanceIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedTalentUI)
- Arguments : spellID: number
- Retours : itemModifiedAppearanceIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.GetLastCategoryCooldownSource(spellCategory) -> spellID, itemID`
- Statut : **verifie en jeu : present**
- Role : Searches for the most recent spellID and itemID that started a cooldown in this category
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : spellCategory: number
- Retours : spellID: number?; itemID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted, SecretWhenCooldownsRestricted

### `C_Spell.GetMawPowerLinkBySpellID(spellID) -> link`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier
- Retours : link: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetMawPowerRarityInfoBySpellID(spellID) -> rarityID, rarityBorderAtlas`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MawBuffs, Deprecated)
- Arguments : spellID: SpellIdentifier
- Retours : rarityID: number; rarityBorderAtlas: textureAtlas
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetOverrideSpell(spellIdentifier, spec, onlyKnown, ignoreOverrideSpellID) -> overrideSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedTalentUI, ActionBar, PlayerSpells)
- Arguments : spellIdentifier: SpellIdentifier; spec: number = 0; onlyKnown: bool = True; ignoreOverrideSpellID: number = 0
- Retours : overrideSpellID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.GetSchoolString(schoolMask) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, CombatLogBase)
- Arguments : schoolMask: number
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellAutoCast(spellIdentifier) -> autoCastAllowed, autoCastEnabled`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : autoCastAllowed: bool; autoCastEnabled: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellCastCount(spellIdentifier) -> castCount`
- Statut : **verifie en jeu : present**
- Role : Returns number of times a spell can be cast, typically based on availability of things like required reagent items; Returns 0 if spell is not found
- Usage dans l'UI Blizzard : 3 appels (ZoneAbility, Deprecated, CooldownViewer)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : castCount: number
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenCooldownsRestricted

### `C_Spell.GetSpellChargeDuration(spellIdentifier) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active recharge time for a spell.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellCharges(spellIdentifier) -> chargeInfo`
- Statut : **verifie en jeu : present**
- Role : Returns a table of info about the charges of a charge-accumulating spell; May return nil if spell is not found or is not charge-based
- Usage dans l'UI Blizzard : 5 appels (ZoneAbility, Deprecated, CooldownViewer)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : chargeInfo: SpellChargeInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted, SecretWhenCooldownsRestricted

### `C_Spell.GetSpellCooldown(spellIdentifier) -> spellCooldownInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 11 appels (ActionBar, ZoneAbility, Transmog)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : spellCooldownInfo: SpellCooldownInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted, SecretWhenCooldownsRestricted

### `C_Spell.GetSpellCooldownDuration(spellIdentifier, ignoreGCD) -> duration`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns a duration object describing the active cooldown duration for a spell.
- Arguments : spellIdentifier: SpellIdentifier; ignoreGCD: bool = False
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellDescription(spellIdentifier) -> description`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 9 appels (SpellSearch, SharedTalentUI, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : description: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellDescriptionForItemLocation(spellIdentifier, itemLocation) -> description`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : spellIdentifier: SpellIdentifier; itemLocation: ItemLocation
- Retours : description: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellDisplayCount(spellIdentifier, maxDisplayCount, replacementString) -> displayCount`
- Statut : **verifie en jeu : present**
- Role : Depending on the spell, return a string that is either the use count or number of charges. If value is beyond the display count parameter, returns the replacementString (defaults to '*').
- Usage dans l'UI Blizzard : 2 appels (GamepadActionBars, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier; maxDisplayCount: number = 9999; replacementString: cstring = *
- Retours : displayCount: string
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_Spell.GetSpellIDForSpellIdentifier(spellIdentifier) -> spellID`
- Statut : **verifie en jeu : present**
- Role : Meant primarily for getting a spell id from a spell name or link; Returns nothing if spell does not exist
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : spellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellInfo(spellIdentifier) -> spellInfo`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 26 appels (BoostTutorial, PlayerSpells, StableUI)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : spellInfo: SpellInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellLevelLearned(spellIdentifier) -> levelLearned`
- Statut : **verifie en jeu : present**
- Role : Returns the level the spell is learned at; May return a different value if the player is currently Level Linked with another player
- Usage dans l'UI Blizzard : 3 appels (Deprecated, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : levelLearned: number
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellLink(spellIdentifier, glyphID) -> spellLink`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 15 appels (SharedTalentUI, Communities, CombatLog)
- Arguments : spellIdentifier: SpellIdentifier; glyphID: number?
- Retours : spellLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellLossOfControlCooldownDuration(spellIdentifier) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active loss of control cooldown duration for a spell.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellLossOfControlCooldownInfo(spellIdentifier) -> lossOfControlInfo`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 2 appels (DeprecatedSpellScript, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : lossOfControlInfo: SpellLossOfControlInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted, SecretWhenCooldownsRestricted

### `C_Spell.GetSpellMaxCumulativeAuraApplications(spellID) -> cumulativeAura`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame, PersonalResourceDisplay)
- Arguments : spellID: SpellIdentifier
- Retours : cumulativeAura: number
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_Spell.GetSpellName(spellIdentifier) -> name`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 24 appels (SpellPickUpIndicator, SharedTalentUI, PTRFeedback)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : name: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellPowerCost(spellIdentifier) -> powerCosts`
- Statut : **verifie en jeu : present**
- Role : Returns a table containing one or more SpellPowerCostInfos, one for each power type this spell costs; May return nil if spell is not found or has no resource costs
- Usage dans l'UI Blizzard : 7 appels (ActionBar, PersonalResourceDisplay, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : powerCosts: table<SpellPowerCostInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellQueueWindow() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number

### `C_Spell.GetSpellSkillLineAbilityRank(spellIdentifier) -> rank`
- Statut : **verifie en jeu : present**
- Role : Returns the rank of a spell that corresponds to an ability within a ranked SkillLine (ex: a crafting Recipe); Returns nil if spell is not found, or isn't part of a ranked SkillLine
- Usage dans l'UI Blizzard : 2 appels (Deprecated, FrameXML)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : rank: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellSubtext(spellIdentifier) -> subtext`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not found
- Usage dans l'UI Blizzard : 4 appels (SharedTalentUI, Deprecated, ChatFrameBase)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : subtext: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellTexture(spellIdentifier) -> iconID, originalIconID, conditionalIconID`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns nothing if spell is not found
- Usage dans l'UI Blizzard : 41 appels (ActionBar, GamepadActionBars, Commentator)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : iconID: fileID; originalIconID: fileID; conditionalIconID: fileID?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetSpellTradeSkillLink(spellIdentifier) -> spellLink`
- Statut : **verifie en jeu : present**
- Role : Returns nil if spell is not associated with a trade skill
- Usage dans l'UI Blizzard : 2 appels (Deprecated, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : spellLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Spell.GetTargetSpellID() -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : spellID: number

### `C_Spell.GetVisibilityInfo(spellID, visibilityType) -> hasCustom, alwaysShowMine, showForMySpec`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, DeprecatedSpellScript)
- Arguments : spellID: number; visibilityType: SpellAuraVisibilityType
- Retours : hasCustom: bool; alwaysShowMine: bool; showForMySpec: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Spell.IsActiveSpell(spellIdentifier, targetUnit) -> isActiveSpell`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is a currently active toggled spell
- Usage dans l'UI Blizzard : 5 appels (GamepadActionBars)
- Arguments : spellIdentifier: SpellIdentifier; targetUnit: UnitToken?
- Retours : isActiveSpell: bool
- Restrictions : SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted, SecretWhenUnitIdentityRestricted

### `C_Spell.IsAutoAttackSpell(spellIdentifier) -> isAutoAttack`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is the player's melee Auto Attack spell
- Usage dans l'UI Blizzard : 2 appels (SpellSearch, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isAutoAttack: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsAutoRepeatSpell(spellIdentifier) -> isAutoRepeat`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is an auto repeat player spell
- Usage dans l'UI Blizzard : 5 appels (GamepadActionBars, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isAutoRepeat: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsClassTalentSpell(spellIdentifier) -> isAutoRepeat`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell comes from a Class Talent
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isAutoRepeat: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsConsumableSpell(spellIdentifier) -> consumable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : consumable: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsCurrentSpell(spellIdentifier) -> isCurrentSpell`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is currently being cast or is queued to be cast
- Usage dans l'UI Blizzard : 5 appels (ActionBar, GamepadActionBars, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isCurrentSpell: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsExternalDefensive(spellID) -> isExternalDefensive`
- Statut : **verifie en jeu : present**
- Role : Returns true if an aura is considered an external defensive.
- Arguments : spellID: number
- Retours : isExternalDefensive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.IsPressHoldReleaseSpell(spellIdentifier) -> isPressHoldRelease`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is an 'empower' type spell that is cast by pressing and holding, with the on-release cast typically being affected by time held
- Usage dans l'UI Blizzard : 4 appels (ActionBar, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isPressHoldRelease: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsPriorityAura(spellID) -> isHighPriority`
- Statut : **verifie en jeu : present**
- Role : Returns true if an aura is considered high priority and should be ordered ahead of other auras in the UI.
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, DeprecatedSpellScript)
- Arguments : spellID: number
- Retours : isHighPriority: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.IsPvPTalentSpell(spellIdentifier) -> isAutoRepeat`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell comes from a PvP Talent
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isAutoRepeat: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsRangedAutoAttackSpell(spellIdentifier) -> isRangedAutoAttack`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is the player's ranged Auto Attack spell (ex: Shoot, Auto Shot, etc)
- Usage dans l'UI Blizzard : 2 appels (SpellSearch, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isRangedAutoAttack: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSelfBuff(spellID) -> hasSelfEffectsOnly`
- Statut : **verifie en jeu : present**
- Role : Returns true if an aura only applies effects to the player, and no other units.
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, DeprecatedSpellScript)
- Arguments : spellID: number
- Retours : hasSelfEffectsOnly: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.IsSpellCrowdControl(spellIdentifier) -> isCrowdControl`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell causes a crowd control effect when cast on a valid target.
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isCrowdControl: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.IsSpellDataCached(spellIdentifier) -> isCached`
- Statut : **verifie en jeu : present**
- Role : Returns true if data for the spell has already been loaded and cached this session
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isCached: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.IsSpellDisabled(spellIdentifier) -> disabled`
- Statut : **verifie en jeu : present**
- Arguments : spellIdentifier: SpellIdentifier
- Retours : disabled: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellHarmful(spellIdentifier) -> isHarmful`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell can be cast on hostile targets
- Usage dans l'UI Blizzard : 2 appels (GamepadTargeting, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isHarmful: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellHelpful(spellIdentifier) -> isHelpful`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell can be cast on the player or other friendly targets
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isHelpful: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellImportant(spellIdentifier) -> isImportant`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell is considered important. For example a spell that's lethal if not interrupted would be considered important.
- Usage dans l'UI Blizzard : 4 appels (FrameXMLUtil, NamePlates, UIPanels_Game)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isImportant: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellInRange(spellIdentifier, targetUnit) -> inRange`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns true if the current target is within range of the spell; False if out of range; Nil if range check was invalid
- Usage dans l'UI Blizzard : 3 appels (Deprecated, CooldownViewer, GamepadActionBars)
- Arguments : spellIdentifier: SpellIdentifier; targetUnit: UnitToken?
- Retours : inRange: bool?
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellPassive(spellIdentifier) -> isPassive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (PlayerSpells, SharedTalentUI, ActionBar)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isPassive: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.IsSpellUsable(spellIdentifier) -> isUsable, insufficientPower`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns whether the spell is currently castable; Typically based on things like learned status, required resources, etc
- Usage dans l'UI Blizzard : 6 appels (GamepadActionBars, Deprecated, CooldownViewer)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isUsable: bool; insufficientPower: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.PickupSpell(spellIdentifier)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (SharedTalentUI, PlayerSpells, ZoneAbility)
- Arguments : spellIdentifier: SpellIdentifier
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.PlaceTargetingSpellAtCursor()`
- Statut : **verifie en jeu : present**
- Restrictions : HasRestrictions

### `C_Spell.RequestLoadSpellData(spellIdentifier)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Requests data for the spell be loaded; Listen for SPELL_DATA_LOAD_RESULT to be notified when load is finished
- Usage dans l'UI Blizzard : 1 appels (AzeriteUI)
- Arguments : spellIdentifier: SpellIdentifier
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.SetSpellAutoCastEnabled(spellIdentifier, enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase, Deprecated)
- Arguments : spellIdentifier: SpellIdentifier; enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Spell.SpellHasRange(spellIdentifier) -> hasRange`
- Statut : **verifie en jeu : present**
- Role : Returns true if the spell has a min and/or max range greater than 0
- Usage dans l'UI Blizzard : 2 appels (Deprecated, CooldownViewer)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : hasRange: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_Spell.TargetSpellChecksItemCondition() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : result: bool

### `C_Spell.TargetSpellIsEnchanting() -> isEnchanting`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (HUDInventoryTemplates, FrameXMLUtil, ActionBar)
- Retours : isEnchanting: bool

### `C_Spell.TargetSpellJumpsUpgradeTrack() -> jumpsUpgradeTrack`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : jumpsUpgradeTrack: bool

### `C_Spell.TargetSpellReplacesBonusTree() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : result: bool

### `C_Spell.ToggleSpellAutoCast(spellIdentifier)`
- Statut : **verifie en jeu : present**
- Role : Toggles whether spell's autoCast is enabled
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells, Deprecated, ChatFrameBase)
- Arguments : spellIdentifier: SpellIdentifier
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ENCHANT_SPELL_COMPLETED`
- Arguments : successful: bool; enchantedItem: ItemLocation?

### `ENCHANT_SPELL_SELECTED`
- Arguments : aucun documente

### `SPELL_DATA_LOAD_RESULT`
- Arguments : spellID: number; success: bool

### `SPELL_RANGE_CHECK_UPDATE`
- Role : Used in conjunction with EnableSpellRangeCheck to inform the UI when a spell goes in or out of range with the current target.
- Arguments : spellIdentifier: SpellIdentifier; isInRange: bool; checksRange: bool

### `SPELL_TEXT_UPDATE`
- Arguments : spellID: number

### `UPDATE_SPELL_TARGET_ITEM_CONTEXT`
- Arguments : aucun documente

## Types

### `DeadlyDebuffInfo` (Structure)
- Champs : criticalTimeRemainingMs: number?; criticalStacks: number?; priority: number; warningText: string; soundKitID: number?

### `PowerTypeChange` (Structure)
- Champs : powerType: PowerType; amount: number

### `SpellInfo` (Structure)
- Champs : name: string; iconID: fileID; originalIconID: fileID; castTime: number; minRange: number; maxRange: number; spellID: number

