---
title: Ref API - C_UnitAuras
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UnitAuras` (namespace `C_UnitAuras`) : 38 fonctions, 6 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_UnitAuras.AddAuraSound(trigger, sound) -> auraSoundID`
- Statut : **verifie en jeu : present**
- Role : Registers a sound for an aura event. The sound is stopped after five seconds of playback. The throttleSeconds value must be between 0 and 5 seconds, inclusive.
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : trigger: UnitAuraSoundTrigger; sound: UnitAuraSoundInfo
- Retours : auraSoundID: number?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.AddBlockedAura(unit, auraInstanceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitTokenRestrictedForAddOns; auraInstanceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.AddPrivateAuraAnchor(args) -> anchorID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (BuffFrame, UnitFrame)
- Arguments : args: AddPrivateAuraAnchorArgs
- Retours : anchorID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.AuraIsBigDefensive(spellID) -> isBigDefensive`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier
- Retours : isBigDefensive: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_UnitAuras.AuraIsPrivate(spellID) -> isPrivate`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier
- Retours : isPrivate: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_UnitAuras.CancelAuraByInstanceID(unit, auraInstanceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : unit: UnitTokenRestrictedForAddOns; auraInstanceID: number
- Restrictions : HasRestrictions, RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.ClearBlockedAuras(unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Arguments : unit: UnitTokenRestrictedForAddOns
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.DoesAuraHaveExpirationTime(auraInstanceUnit, auraInstanceID) -> hasExpirationTime`
- Statut : **verifie en jeu : present**
- Role : Returns true if an aura instance will expire after a certain amount of time.
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number
- Retours : hasExpirationTime: bool
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraApplicationDisplayCount(auraInstanceUnit, auraInstanceID, minDisplayCount, maxDisplayCount) -> count`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Formats a string for displaying the number of applications an aura has present.
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number; minDisplayCount: number = 2; maxDisplayCount: number?
- Retours : count: string
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraBaseDuration(auraInstanceUnit, auraInstanceID, spellID) -> newDuration`
- Statut : **verifie en jeu : present**
- Role : Returns the base duration of the given spell (or aura). Takes an optional spellID to use as the new duration if that cannot be derived from the aura, if that value isn't supplied the aura's spellID will be used
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number; spellID: SpellIdentifier?
- Retours : newDuration: number?
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraCasterGUID(auraInstanceUnit, auraInstanceID) -> casterGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number
- Retours : casterGUID: WOWGUID?
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDataByAuraInstanceID(unit, auraInstanceID) -> aura`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 8 appels (NamePlates, UnitFrame, AuraContainer)
- Arguments : unit: UnitTokenRestrictedForAddOns; auraInstanceID: number
- Retours : aura: AuraData?
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDataByIndex(unit, index, filter) -> aura`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 5 appels (MawBuffs, Deprecated, PTRFeedback)
- Arguments : unit: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : aura: AuraData?
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDataBySlot(unit, slot) -> aura`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitTokenRestrictedForAddOns; slot: number
- Retours : aura: AuraData?
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDataBySpellName(unit, spellName, filter) -> aura`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitTokenRestrictedForAddOns; spellName: cstring; filter: AuraFilters?
- Retours : aura: AuraData?
- Restrictions : RequiresNonSecretAura, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDispelTypeColor(auraInstanceUnit, auraInstanceID, curve) -> dispelTypeColor`
- Statut : **verifie en jeu : present**
- Role : Queries the dispel type associated with an aura instance and remaps it to a color via a curve, with the dispel type ID used as the 'x' value.
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number; curve: LuaColorCurveObject
- Retours : dispelTypeColor: colorRGBA
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenUntainted, SecretWhenCurveSecret, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetAuraDuration(auraInstanceUnit, auraInstanceID) -> duration`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number
- Retours : duration: LuaDurationObject
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.GetAuraSlots(unit, filter, maxSlots, continuationToken) -> outContinuationToken, slots`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitTokenRestrictedForAddOns; filter: AuraFilters?; maxSlots: number?; continuationToken: number?
- Retours : outContinuationToken: number?; slots: number
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.GetBuffDataByIndex(unit, index, filter) -> aura`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Deprecated)
- Arguments : unit: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : aura: AuraData?
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetCooldownAuraBySpellID(spellID) -> cooldownSpellID`
- Statut : **verifie en jeu : present**
- Arguments : spellID: SpellIdentifier
- Retours : cooldownSpellID: number?
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_UnitAuras.GetDebuffDataByIndex(unit, index, filter) -> aura`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Deprecated)
- Arguments : unit: UnitTokenRestrictedForAddOns; index: luaIndex; filter: AuraFilters?
- Retours : aura: AuraData?
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetGroupBuffVisualAlerts() -> visualAlerts`
- Statut : **verifie en jeu : present**
- Role : Returns the alerts passed to SetGroupBuffVisualAlerts plus an entry for every linked rank spell of those group buffs.
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : visualAlerts: table<GroupBuffVisualAlertInfo>

### `C_UnitAuras.GetHiddenGroupBuffs() -> spellIDs`
- Statut : **verifie en jeu : present**
- Role : Returns the spell IDs passed to SetHiddenGroupBuffs plus every linked rank spell of those group buffs.
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : spellIDs: table<number>

### `C_UnitAuras.GetPlayerAuraBySpellID(spellID) -> aura`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 10 appels (UnitFrame, PersonalResourceDisplay, PTRFeedback)
- Arguments : spellID: SpellIdentifier
- Retours : aura: AuraData?
- Restrictions : RequiresNonSecretAura, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetRefreshCarryOverDuration(auraInstanceUnit, auraInstanceID, spellID) -> newDuration`
- Statut : **verifie en jeu : present**
- Role : Returns the client-predicted amount of time that a new spellcast of the same spell would carry over to the new application of that aura. Takes an optional spellID to use as the new duration if that cannot be derived from the aura, if that value isn't supplied the aura's spellID will be used
- Usage dans l'UI Blizzard : 2 appels (CooldownViewer, AuraContainer)
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number; spellID: SpellIdentifier?
- Retours : newDuration: number?
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetRefreshExtendedDuration(auraInstanceUnit, auraInstanceID, spellID) -> newDuration`
- Statut : **verifie en jeu : present**
- Role : Returns the client-predicted new duration of this aura if it were cast again right now. Takes an optional spellID to use as the new duration if that cannot be derived from the aura, if that value isn't supplied the aura's spellID will be used
- Arguments : auraInstanceUnit: UnitToken; auraInstanceID: number; spellID: SpellIdentifier?
- Retours : newDuration: number?
- Restrictions : RequiresUnitAuraAccess, RequiresValidUnitAuraInstance, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetUnitAuraBySpellID(unit, spellID) -> aura`
- Statut : **verifie en jeu : present**
- Role : Returns the first instance of an aura on a unit matching a given spell ID. Returns nil if no such aura is found. Additionally can return nil if querying a unit that is not visible (eg. party members on other maps).
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : unit: UnitTokenRestrictedForAddOns; spellID: SpellIdentifier
- Retours : aura: AuraData?
- Restrictions : RequiresNonSecretAura, SecretArguments=AllowedWhenTainted, SecretWhenUnitAuraRestricted

### `C_UnitAuras.GetUnitAuraInstanceIDs(unit, filter, maxCount, sortRule, sortDirection) -> auraInstanceIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : unit: UnitTokenRestrictedForAddOns; filter: AuraFilters; maxCount: number?; sortRule: UnitAuraSortRule = Unsorted; sortDirection: UnitAuraSortDirection = Normal
- Retours : auraInstanceIDs: table<number>
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.GetUnitAuras(unit, filter, maxCount, sortRule, sortDirection) -> auras`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (NamePlates, RestrictedAddOnEnvironment, CooldownViewer)
- Arguments : unit: UnitTokenRestrictedForAddOns; filter: AuraFilters; maxCount: number?; sortRule: UnitAuraSortRule = Unsorted; sortDirection: UnitAuraSortDirection = Normal
- Retours : auras: table<AuraData>
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.IsAuraFilteredOutByInstanceID(unit, auraInstanceID, filter) -> isFiltered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NamePlates, AuraContainer)
- Arguments : unit: UnitTokenRestrictedForAddOns; auraInstanceID: number; filter: AuraFilters
- Retours : isFiltered: bool
- Restrictions : RequiresUnitAuraAccess, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.RemoveAuraSound(auraSoundID)`
- Statut : **verifie en jeu : present**
- Arguments : auraSoundID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.RemovePrivateAuraAnchor(anchorID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (BuffFrame, UnitFrame)
- Arguments : anchorID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.ResetAuraDataProvider()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)

### `C_UnitAuras.SetGroupBuffVisualAlerts(visualAlerts)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : visualAlerts: table<GroupBuffVisualAlertInfo>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.SetHiddenGroupBuffs(spellIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CooldownViewer)
- Arguments : spellIDs: table<number>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.SetPrivateWarningTextAnchor(parent, anchor)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RaidWarning)
- Arguments : parent: SimpleFrame; anchor: AnchorBinding?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UnitAuras.SwitchAuraDataProvider()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)

### `C_UnitAuras.WantsAlteredForm(unit) -> wantsAlteredForm`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : unit: UnitToken
- Retours : wantsAlteredForm: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `AURA_DATA_PROVIDER_SWITCH`
- Arguments : useRealDataProvider: bool

### `GROUP_BUFF_VISUAL_ALERTS_CHANGED`
- Role : The payload matches GetGroupBuffVisualAlerts, including linked rank spells.
- Arguments : visualAlerts: table<GroupBuffVisualAlertInfo>

### `HIDDEN_GROUP_BUFFS_CHANGED`
- Role : The payload matches GetHiddenGroupBuffs, including linked rank spells.
- Arguments : spellIDs: table<number>

### `UNIT_AURA`
- Arguments : unitTarget: UnitTokenVariant; updateInfo: UnitAuraUpdateInfo
- Restrictions : SecretWhenAurasRestricted

### `UNIT_AURA_BLOCK_LIST_CLEARED`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_AURA_BLOCKED`
- Arguments : unitTarget: UnitTokenVariant; auraInstanceID: number

