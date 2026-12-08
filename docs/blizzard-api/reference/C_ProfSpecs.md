---
title: Ref API - C_ProfSpecs
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ProfessionSpecUI` (namespace `C_ProfSpecs`) : 27 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ProfSpecs.CanRefundPath(pathID, configID) -> canRefund`
- Statut : **verifie en jeu : present**
- Arguments : pathID: number; configID: number
- Retours : canRefund: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.CanUnlockTab(tabTreeID, configID) -> canUnlock`
- Statut : **verifie en jeu : present**
- Arguments : tabTreeID: number; configID: number
- Retours : canUnlock: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetChildrenForPath(pathID) -> childIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : pathID: number
- Retours : childIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetConfigIDForSkillLine(skillLineID) -> configID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineID: number
- Retours : configID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetCurrencyInfoForSkillLine(skillLineID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineID: number
- Retours : info: SpecializationCurrencyInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetDefaultSpecSkillLine() -> defaultSpecSkillLine`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions)
- Retours : defaultSpecSkillLine: number?

### `C_ProfSpecs.GetDescriptionForPath(pathID) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : pathID: number
- Retours : description: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetDescriptionForPerk(perkID) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : perkID: number
- Retours : description: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetEntryIDForPerk(perkID) -> entryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : perkID: number
- Retours : entryID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetNewSpecReminderProfName() -> profName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Tutorials)
- Retours : profName: cstring?

### `C_ProfSpecs.GetPerksForPath(pathID) -> perkInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : pathID: number
- Retours : perkInfos: table<SpecPerkInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetRootPathForTab(tabTreeID) -> rootPathID`
- Statut : **verifie en jeu : present**
- Arguments : tabTreeID: number
- Retours : rootPathID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetSourceTextForPath(pathID, configID) -> sourceText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : pathID: number; configID: number
- Retours : sourceText: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetSpecTabIDsForSkillLine(skillLineID) -> specTabIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineID: number
- Retours : specTabIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetSpecTabInfo() -> specTabInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Retours : specTabInfo: SpecializationTabInfo

### `C_ProfSpecs.GetSpendCurrencyForPath(pathID) -> currencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Professions, ProfessionsTemplates)
- Arguments : pathID: number
- Retours : currencyID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetSpendEntryForPath(pathID) -> entryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : pathID: number
- Retours : entryID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetStateForPath(pathID, configID) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : pathID: number; configID: number
- Retours : state: ProfessionsSpecPathState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetStateForPerk(perkID, configID) -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : perkID: number; configID: number
- Retours : state: ProfessionsSpecPerkState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetStateForTab(tabTreeID, configID) -> tabInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Professions)
- Arguments : tabTreeID: number; configID: number
- Retours : tabInfo: ProfessionsSpecTabState
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetTabInfo(tabTreeID) -> tabInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions)
- Arguments : tabTreeID: number
- Retours : tabInfo: ProfTabInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetUnlockEntryForPath(pathID) -> entryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions)
- Arguments : pathID: number
- Retours : entryID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.GetUnlockRankForPerk(perkID) -> unlockRank`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : perkID: number
- Retours : unlockRank: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.ShouldShowPointsReminder() -> showReminder`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Tutorials)
- Retours : showReminder: bool

### `C_ProfSpecs.ShouldShowPointsReminderForSkillLine(skillLineID) -> showReminder`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ProfessionsBook, Professions, UIPanels_Game)
- Arguments : skillLineID: number
- Retours : showReminder: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ProfSpecs.ShouldShowSpecTab() -> showSpecTab`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : showSpecTab: bool

### `C_ProfSpecs.SkillLineHasSpecialization(skillLineID) -> hasSpecialization`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : skillLineID: number
- Retours : hasSpecialization: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SKILL_LINE_SPECS_RANKS_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `SKILL_LINE_SPECS_UNLOCKED`
- Arguments : skillLineID: number; tradeSkillID: number
- Restrictions : UniqueEvent

