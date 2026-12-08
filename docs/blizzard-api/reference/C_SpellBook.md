---
title: Ref API - C_SpellBook
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SpellBook` (namespace `C_SpellBook`) : 51 fonctions, 19 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SpellBook.AbortSpellIntro(spellID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Arguments : spellID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.CastSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank, targetSelf)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsBook, PlayerSpells, ProfessionsTemplates)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank; targetSelf: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.ContainsAnyDisenchantSpell() -> contains`
- Statut : **verifie en jeu : present**
- Role : Returns true if player knows any Disenchant spells
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)
- Retours : contains: bool

### `C_SpellBook.FindBaseSpellByID(spellID) -> baseSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TutorialManager, DeprecatedSpellBook, CooldownBroadcaster)
- Arguments : spellID: number
- Retours : baseSpellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.FindFlyoutSlotBySpellID(spellID) -> flyoutSlot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (DeprecatedSpellBook)
- Arguments : spellID: number
- Retours : flyoutSlot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.FindSpellBookSlotForSpell(spellIdentifier, includeHidden, includeFlyouts, includeFutureSpells, includeOffSpec) -> spellBookItemSlotIndex, spellBookItemSpellBank`
- Statut : **verifie en jeu : present**
- Role : If found, returns the first slot position of a SpellBookItem matching the specified spell and criteria
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : spellIdentifier: SpellIdentifier; includeHidden: bool = False; includeFlyouts: bool = True; includeFutureSpells: bool = False; includeOffSpec: bool = False
- Retours : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.FindSpellOverrideByID(spellID) -> overrideSpellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ZoneAbility, TutorialManager, DeprecatedSpellBook)
- Arguments : spellID: number
- Retours : overrideSpellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetClassSkillLineInfo() -> skillLineInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : skillLineInfo: SpellBookSkillLineInfo
- Restrictions : MayReturnNothing

### `C_SpellBook.GetCurrentLevelSpells(level) -> spellIDs`
- Statut : **verifie en jeu : present**
- Role : Returns general, class, and active spec spells that are learned at the specified level
- Arguments : level: number
- Retours : spellIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetNumSpellBookSkillLines() -> numSpellBookSkillLines`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PlayerSpells, Deprecated, FrameXMLBase)
- Retours : numSpellBookSkillLines: number

### `C_SpellBook.GetSkillLineIndexByID(skillLineID) -> skillIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : skillLineID: number
- Retours : skillIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemAutoCast(spellBookItemSlotIndex, spellBookItemSpellBank) -> autoCastAllowed, autoCastEnabled`
- Statut : **verifie en jeu : present**
- Role : Returns nothing if item doesn't exist or isn't a spell
- Usage dans l'UI Blizzard : 2 appels (Deprecated, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : autoCastAllowed: bool; autoCastEnabled: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemCastCount(spellBookItemSlotIndex, spellBookItemSpellBank) -> castCount`
- Statut : **verifie en jeu : present**
- Role : Returns number of times a SpellBookItem can be cast, typically based on availability of things like required reagent items; Always returns 0 if item is not found or is not a spell
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : castCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_SpellBook.GetSpellBookItemChargeDuration(spellBookItemSlotIndex, spellBookItemSpellBank) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active recharge time for a spellbook item.
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemCharges(spellBookItemSlotIndex, spellBookItemSpellBank) -> chargeInfo`
- Statut : **verifie en jeu : present**
- Role : Returns a table of info about the charges of a charge-accumulating SpellBookItem; May return nil if item is not found or is not charge-based
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : chargeInfo: SpellChargeInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_SpellBook.GetSpellBookItemCooldown(spellBookItemSlotIndex, spellBookItemSpellBank) -> spellCooldownInfo`
- Statut : **verifie en jeu : present**
- Role : Returns nil if item doesn't exist or if this kind of item doesn't display cooldowns (ex: future or offspec spells)
- Usage dans l'UI Blizzard : 4 appels (ProfessionsBook, Deprecated, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : spellCooldownInfo: SpellCooldownInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_SpellBook.GetSpellBookItemCooldownDuration(spellBookItemSlotIndex, spellBookItemSpellBank, ignoreGCD) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active cooldown duration for a spellbook item.
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank; ignoreGCD: bool = False
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemDescription(spellBookItemSlotIndex, spellBookItemSpellBank) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SpellSearch)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : description: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemInfo(spellBookItemSlotIndex, spellBookItemSpellBank) -> spellBookItemInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 7 appels (ProfessionsBook, PlayerSpells, SpellSearch)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : spellBookItemInfo: SpellBookItemInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemLevelLearned(spellBookItemSlotIndex, spellBookItemSpellBank) -> levelLearned`
- Statut : **verifie en jeu : present**
- Role : Returns the level the spell is learned at; May return a different value if the player is currently Level Linked with another player; Returns 0 if item is not a Spell
- Usage dans l'UI Blizzard : 3 appels (Deprecated, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : levelLearned: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemLink(spellBookItemSlotIndex, spellBookItemSpellBank, glyphID) -> spellLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsBook, Professions, Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank; glyphID: number?
- Retours : spellLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemLossOfControlCooldownDuration(spellBookItemSlotIndex, spellBookItemSpellBank) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a duration object describing the active loss of control cooldown duration for a spellbook item.
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : duration: LuaDurationObject
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemLossOfControlCooldownInfo(spellBookItemSlotIndex, spellBookItemSpellBank) -> lossOfControlInfo`
- Statut : **verifie en jeu : present**
- Role : Returns nil if item doesn't exist or if this kind of item doesn't display cooldowns (ex: future or offspec spells)
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : lossOfControlInfo: SpellLossOfControlInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenCooldownsRestricted

### `C_SpellBook.GetSpellBookItemName(spellBookItemSlotIndex, spellBookItemSpellBank) -> name, subName`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (ProfessionsBook, Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : name: string; subName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemPowerCost(spellBookItemSlotIndex, spellBookItemSpellBank) -> powerCosts`
- Statut : **verifie en jeu : present**
- Role : Returns a table containing one or more SpellPowerCostInfos, one for each power type a SpellBookItem costs; May return nil if item is not found or has no resource costs
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : powerCosts: table<SpellPowerCostInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemSkillLineIndex(spellBookItemSlotIndex, spellBookItemSpellBank) -> skillLineIndex`
- Statut : **verifie en jeu : present**
- Role : Get the index of the SkillLine this SpellBookItem is part of
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : skillLineIndex: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemTexture(spellBookItemSlotIndex, spellBookItemSpellBank) -> iconID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Deprecated, FrameXMLBase, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : iconID: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemTradeSkillLink(spellBookItemSlotIndex, spellBookItemSpellBank) -> spellLink`
- Statut : **verifie en jeu : present**
- Role : Returns nil if SpellBookItem is not associated with a trade skill
- Usage dans l'UI Blizzard : 4 appels (ProfessionsBook, Professions, Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : spellLink: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookItemType(spellBookItemSlotIndex, spellBookItemSpellBank) -> itemType, actionID, spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ProfessionsBook, Deprecated, FrameXMLBase)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : itemType: SpellBookItemType; actionID: number; spellID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex) -> skillLineInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (PlayerSpells, Deprecated, FrameXMLBase)
- Arguments : skillLineIndex: luaIndex
- Retours : skillLineInfo: SpellBookSkillLineInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_SpellBook.HasPetSpells() -> numPetSpells, petNameToken`
- Statut : **verifie en jeu : present**
- Role : Returns nothing if player has no pet spells
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells, Deprecated)
- Retours : numPetSpells: number; petNameToken: string
- Restrictions : MayReturnNothing

### `C_SpellBook.IsAutoAttackSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank) -> isAutoAttack`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem is the player's melee Auto Attack spell
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isAutoAttack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsClassTalentSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank) -> isClassTalent`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem comes from a Class Talent
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isClassTalent: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsPvPTalentSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank) -> isPvPTalent`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem comes from a PvP Talent
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isPvPTalent: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsRangedAutoAttackSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank) -> isRangedAutoAttack`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem is the player's ranged Auto Attack spell (ex: Shoot, Auto Shot, etc)
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isRangedAutoAttack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemHarmful(spellBookItemSlotIndex, spellBookItemSpellBank) -> isHarmful`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookIem can be cast on hostile targets
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isHarmful: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemHelpful(spellBookItemSlotIndex, spellBookItemSpellBank) -> isHelpful`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookIem can be cast on the player or other friendly targets
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isHelpful: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemInRange(spellBookItemSlotIndex, spellBookItemSpellBank, targetUnit) -> inRange`
- Statut : **verifie en jeu : present**
- Role : Returns true if the current target is within range of the SpellBookIem; False if out of range; Nil if range check was invalid
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank; targetUnit: UnitToken?
- Retours : inRange: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemLooseFlyoutMember(spellBookItemSlotIndex, spellBookItemSpellBank) -> isFlyoutMember`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem is represented in a Flyout.
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isFlyoutMember: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemLowRank(spellBookItemSlotIndex, spellBookItemSpellBank) -> isLowRank`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem is a lower rank of a known higher rank spell.  Returns false if there is only a single rank or it is the highest rank known.
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isLowRank: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemOffSpec(spellBookItemSlotIndex, spellBookItemSpellBank) -> isOffSpec`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem belongs to a non-active class specialization
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isOffSpec: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemPassive(spellBookItemSlotIndex, spellBookItemSpellBank) -> isPassive`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookItem is a passive spell; Will always return false if it is not a spell
- Usage dans l'UI Blizzard : 3 appels (ProfessionsBook, Deprecated, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isPassive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellBookItemUsable(spellBookItemSlotIndex, spellBookItemSpellBank) -> isUsable, insufficientPower`
- Statut : **verifie en jeu : present**
- Role : Returns whether the SpellBookIem is currently castable; Typically based on things like learned status, required resources, etc
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isUsable: bool; insufficientPower: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellInSpellBook(spellID, spellBank, includeOverrides) -> isInSpellBook`
- Statut : **verifie en jeu : present**
- Role : Returns true if a spell should be found in the spellbook. This function can also return true for spells that aren't known, such as override spells granted by an aura linked to class talents
- Usage dans l'UI Blizzard : 16 appels (NewPlayerExperience, UIPanels_Game, DeprecatedSpellBook)
- Arguments : spellID: number; spellBank: SpellBookSpellBank = Player; includeOverrides: bool = True
- Retours : isInSpellBook: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellKnown(spellID, spellBank) -> isKnown`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns true if a player knows a spell. This function can also return true for spells that aren't in the spellbook, such as temporarily-granted abilities
- Usage dans l'UI Blizzard : 5 appels (CooldownBroadcaster, UnitPopupShared, DeprecatedSpellBook)
- Arguments : spellID: number; spellBank: SpellBookSpellBank = Player
- Retours : isKnown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.IsSpellKnownOrInSpellBook(spellID, spellBank, includeOverrides) -> isKnownOrInSpellBook`
- Statut : **verifie en jeu : present**
- Role : Returns true if a spell is considered to be known or present in the spellbook
- Usage dans l'UI Blizzard : 1 appels (CooldownBroadcaster)
- Arguments : spellID: number; spellBank: SpellBookSpellBank = Player; includeOverrides: bool = True
- Retours : isKnownOrInSpellBook: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.PickupSpellBookItem(spellBookItemSlotIndex, spellBookItemSpellBank)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsBook, PlayerSpells, Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.SetBarSlotFromIntro(spellID, slotIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : spellID: number; slotIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.SetSpellBookItemAutoCastEnabled(spellBookItemSlotIndex, spellBookItemSpellBank, enabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank; enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.SpellBookItemHasRange(spellBookItemSlotIndex, spellBookItemSpellBank) -> hasRange`
- Statut : **verifie en jeu : present**
- Role : Returns true if the SpellBookIem has a min and/or max range greater than 0; Will always return false if it is not a spell
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : hasRange: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpellBook.ToggleSpellBookItemAutoCast(spellBookItemSlotIndex, spellBookItemSpellBank)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Deprecated, PlayerSpells)
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CURRENT_SPELL_CAST_CHANGED`
- Arguments : cancelledCast: bool

### `LEARNED_SPELL_IN_SKILL_LINE`
- Arguments : spellID: number; skillLineIndex: luaIndex; isGuildPerkSpell: bool

### `MAX_SPELL_START_RECOVERY_OFFSET_CHANGED`
- Arguments : clampedNewQueueWindowMs: number

### `PLAYER_TOTEM_UPDATE`
- Arguments : totemSlot: luaIndex

### `SPELL_FLYOUT_UPDATE`
- Arguments : flyoutID: number?; spellID: number?; isLearned: bool?
- Restrictions : UniqueEvent

### `SPELL_PUSHED_TO_ACTIONBAR`
- Arguments : spellID: number; slot: luaIndex; page: luaIndex

### `SPELL_PUSHED_TO_FLYOUT_ON_ACTIONBAR`
- Arguments : spellID: number; flyoutSlot: luaIndex; flyoutPage: luaIndex

### `SPELL_UPDATE_CHARGES`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `SPELL_UPDATE_COOLDOWN`
- Arguments : spellID: number?; baseSpellID: number?; category: number?; startRecoveryCategory: number?; itemID: number?
- Restrictions : UniqueEvent

### `SPELL_UPDATE_ICON`
- Arguments : spellID: number?
- Restrictions : UniqueEvent

### `SPELL_UPDATE_USABLE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `SPELL_UPDATE_USES`
- Arguments : spellID: number; baseSpellID: number?
- Restrictions : UniqueEvent

### `SPELLS_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `START_AUTOREPEAT_SPELL`
- Arguments : aucun documente

### `STOP_AUTOREPEAT_SPELL`
- Arguments : aucun documente

### `UPDATE_SHAPESHIFT_COOLDOWN`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `UPDATE_SHAPESHIFT_FORM`
- Arguments : aucun documente

### `UPDATE_SHAPESHIFT_FORMS`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `UPDATE_SHAPESHIFT_USABLE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `SpellBookItemInfo` (Structure)
- Champs : actionID: number; spellID: number?; itemType: SpellBookItemType; name: string; subName: string; iconID: fileID; isPassive: bool; isOffSpec: bool; skillLineIndex: luaIndex?

### `SpellBookSkillLineInfo` (Structure)
- Champs : name: string; iconID: fileID; itemIndexOffset: number; numSpellBookItems: number; isGuild: bool; shouldHide: bool; specID: number?; offSpecID: number?

