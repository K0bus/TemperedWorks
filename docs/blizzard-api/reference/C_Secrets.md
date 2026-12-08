---
title: Ref API - C_Secrets
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SecretUtil` (namespace `C_Secrets`) : 27 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

'How is it a secret if we can C it?'

## Fonctions

### `C_Secrets.CanCompareUnitTokens(unit1, unit2) -> isUnitComparisonPermitted`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries to compare two input unit tokens are permitted. If this returns false, APIs guarded by the RequiresComparableUnitTokens predicate will fail.
- Arguments : unit1: UnitToken; unit2: UnitToken
- Retours : isUnitComparisonPermitted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.GetPowerTypeSecrecy(powerType) -> secrecy`
- Statut : **verifie en jeu : present**
- Role : Queries the base secrecy for a power type.
- Arguments : powerType: PowerType
- Retours : secrecy: SecrecyLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.GetSpellAuraSecrecy(spellIdentifier) -> secrecy`
- Statut : **verifie en jeu : present**
- Role : Queries the base secrecy for a spell if queried as an aura.
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Arguments : spellIdentifier: SpellIdentifier
- Retours : secrecy: SecrecyLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.GetSpellCastSecrecy(spellIdentifier) -> secrecy`
- Statut : **verifie en jeu : present**
- Role : Queries the base secrecy for a spell if queried as a cast.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : secrecy: SecrecyLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.GetSpellCooldownSecrecy(spellIdentifier) -> secrecy`
- Statut : **verifie en jeu : present**
- Role : Queries the base secrecy for a spell if queried as a cooldown.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : secrecy: SecrecyLevel
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.HasSecretRestrictions() -> hasSecretRestrictions`
- Statut : **verifie en jeu : present**
- Role : Returns true if this client build has secret value restrictions enabled. If false, all APIs that are tagged as potentially returning secrets will never do so.
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Retours : hasSecretRestrictions: bool

### `C_Secrets.ShouldActionCooldownBeSecret(actionID) -> isCooldownSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given action bar slot ID will produce secret values for cooldowns if queried.
- Arguments : actionID: luaIndex
- Retours : isCooldownSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldAurasBeSecret() -> hasSecretAuras`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for aura data will generally produce secret values.
- Retours : hasSecretAuras: bool

### `C_Secrets.ShouldCooldownsBeSecret() -> hasSecretCooldowns`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for cooldown data will generally produce secret values.
- Retours : hasSecretCooldowns: bool

### `C_Secrets.ShouldSpellAuraBeSecret(spellIdentifier) -> isAuraSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given spell identifier would, if applied as an aura, produce secret values when queried.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isAuraSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldSpellBookItemCooldownBeSecret(spellBookItemSlotIndex, spellBookItemSpellBank) -> isCooldownSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given spellbook item will produce secret values for cooldowns if queried.
- Arguments : spellBookItemSlotIndex: luaIndex; spellBookItemSpellBank: SpellBookSpellBank
- Retours : isCooldownSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldSpellCooldownBeSecret(spellIdentifier) -> isCooldownSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given spell identifier will produce secret values for cooldowns if queried.
- Arguments : spellIdentifier: SpellIdentifier
- Retours : isCooldownSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldTotemSlotBeSecret(slot) -> isTotemSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if information about a totem slot will produce secret values if queried.
- Arguments : slot: luaIndex
- Retours : isTotemSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldTotemSpellBeSecret(spellID) -> isTotemSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if information about a spell when associated with a totem slot will produce secret values if queried.
- Arguments : spellID: number
- Retours : isTotemSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitAuraIndexBeSecret(unit, index, filter) -> isAuraSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given aura index will produce secret values if queried.
- Arguments : unit: UnitToken; index: luaIndex; filter: AuraFilters?
- Retours : isAuraSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitAuraInstanceBeSecret(unit, auraInstanceID) -> isAuraSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given aura instance ID will produce secret values if queried.
- Arguments : unit: UnitToken; auraInstanceID: number
- Retours : isAuraSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitAuraSlotBeSecret(unit, slot) -> isAuraSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a given aura slot ID will produce secret values if queried.
- Arguments : unit: UnitToken; slot: number
- Retours : isAuraSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitComparisonBeSecret(unit1, unit2) -> isUnitComparisonSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries that compare units will produce secret values.
- Arguments : unit1: UnitToken; unit2: UnitToken
- Retours : isUnitComparisonSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitHealthMaxBeSecret(unit) -> isUnitHealthMaxSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for maximum unit health will produce secret values.
- Arguments : unit: UnitToken
- Retours : isUnitHealthMaxSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitIdentityBeSecret(unit) -> isUnitIdentitySecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for unit identity (such as name or GUID) will produce secret values.
- Usage dans l'UI Blizzard : 4 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : isUnitIdentitySecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitPowerBeSecret(unit, powerType) -> isUnitPowerSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for unit power will produce secret values.
- Arguments : unit: UnitToken; powerType: PowerType?
- Retours : isUnitPowerSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitPowerMaxBeSecret(unit, powerType) -> isUnitPowerMaxSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for maximum unit power will produce secret values.
- Arguments : unit: UnitToken; powerType: PowerType?
- Retours : isUnitPowerMaxSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitSpellCastBeSecret(unit, spellIdentifier) -> isSpellCastSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for spell casting information for a unit would produce secret values when queried.
- Arguments : unit: UnitToken; spellIdentifier: SpellIdentifier
- Retours : isSpellCastSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitSpellCastingBeSecret(unit) -> isSpellCastingSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for spell casting information for a specific unit will generally produce secret values.
- Arguments : unit: UnitToken
- Retours : isSpellCastingSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitStatsBeSecret() -> hasSecretStats`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for unit statistics will produce secret values.
- Retours : hasSecretStats: bool

### `C_Secrets.ShouldUnitThreatStateBeSecret(unit, mobUnit) -> isUnitThreatSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for unit threat status will produce secret values.
- Arguments : unit: UnitToken; mobUnit: UnitToken?
- Retours : isUnitThreatSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Secrets.ShouldUnitThreatValuesBeSecret(unit, mobUnit) -> isUnitThreatSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if queries for unit threat values will produce secret values.
- Arguments : unit: UnitToken; mobUnit: UnitToken
- Retours : isUnitThreatSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

