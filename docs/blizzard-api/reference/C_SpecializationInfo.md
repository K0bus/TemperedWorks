---
title: Ref API - C_SpecializationInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SpecializationInfo` (namespace `C_SpecializationInfo`) : 31 fonctions, 10 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SpecializationInfo.CanPlayerUsePVPTalentUI() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, InspectUI, MicroMenu)
- Retours : canUse: bool; failureReason: string

### `C_SpecializationInfo.CanPlayerUseTalentSpecUI() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Tutorials, PlayerSpells, MicroMenu)
- Retours : canUse: bool; failureReason: string

### `C_SpecializationInfo.CanPlayerUseTalentUI() -> canUse, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, MicroMenu)
- Retours : canUse: bool; failureReason: string

### `C_SpecializationInfo.GetActiveSpecGroup(isInspect, isPet) -> groupIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (FrameXML, PlayerSpells, StaticPopup_Game)
- Arguments : isInspect: bool?; isPet: bool?
- Retours : groupIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetAllClassIDs() -> allClassIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Communities, Collections, GroupFinder_VanillaStyle)
- Retours : allClassIDs: table<number>

### `C_SpecializationInfo.GetAllSelectedPvpTalentIDs() -> selectedPvpTalentIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SpellSearch, PlayerSpells)
- Retours : selectedPvpTalentIDs: table<number>

### `C_SpecializationInfo.GetClassIDFromSpecID(specID) -> classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specID: number
- Retours : classID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetCombatConfigIDForSpecGroup(groupIndex) -> configID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : groupIndex: luaIndex
- Retours : configID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetInspectSelectedPvpTalent(inspectedUnit, talentIndex) -> selectedTalentID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells, InspectUI)
- Arguments : inspectedUnit: UnitToken; talentIndex: number
- Retours : selectedTalentID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetInspectSpecialization(unit) -> specializationID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, InspectUI)
- Arguments : unit: UnitToken
- Retours : specializationID: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `C_SpecializationInfo.GetNumSpecializationsForClassID(classID) -> specCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Communities, CharacterCreate, ClassMenu)
- Arguments : classID: number
- Retours : specCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetPvpTalentAlertStatus() -> hasUnspentSlot, hasNewTalent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MicroMenu)
- Retours : hasUnspentSlot: bool; hasNewTalent: bool

### `C_SpecializationInfo.GetPvpTalentInfo(talentID) -> talentInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (PlayerSpells)
- Arguments : talentID: number
- Retours : talentInfo: PvpTalentInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetPvpTalentSlotInfo(talentIndex) -> slotInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (PlayerSpells, FrameXML, FrameXMLBase)
- Arguments : talentIndex: number
- Retours : slotInfo: PvpTalentSlotInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetPvpTalentSlotUnlockLevel(talentIndex) -> requiredLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML, PlayerSpells)
- Arguments : talentIndex: number
- Retours : requiredLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetPvpTalentUnlockLevel(talentID) -> requiredLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : talentID: number
- Retours : requiredLevel: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetSpecIDs(specSetID) -> specIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Soulbinds)
- Arguments : specSetID: number
- Retours : specIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetSpecialization(isInspect, isPet, specGroupIndex) -> specializationIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 54 appels (UIPanels_Game, PersonalResourceDisplay, UnitFrame)
- Arguments : isInspect: bool?; isPet: bool?; specGroupIndex: luaIndex?
- Retours : specializationIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetSpecializationInfo(specializationIndex, isInspect, isPet, inspectTarget, sex, groupIndex, classID) -> specId, name, description, icon, role, primaryStat, pointsSpent, background, previewPointsSpent, isUnlocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 35 appels (UIPanels_Game, DeprecatedSpecialization, EncounterJournal)
- Arguments : specializationIndex: luaIndex; isInspect: bool = False; isPet: bool = False; inspectTarget: string?; sex: number?; groupIndex: luaIndex?; classID: number?
- Retours : specId: number; name: string?; description: string?; icon: fileID?; role: string?; primaryStat: luaIndex?; pointsSpent: number; background: string?; previewPointsSpent: number; isUnlocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetSpecializationMasterySpells(specializationIndex, isInspect, isPet) -> spellIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (DeprecatedSpecialization, UIPanels_Game)
- Arguments : specializationIndex: luaIndex; isInspect: bool?; isPet: bool?
- Retours : spellIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetSpellsDisplay(specializationID) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specializationID: number
- Retours : spellID: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.GetTalentInfo(query) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (DeprecatedSpecialization, FrameXML, FrameXMLBase)
- Arguments : query: TalentInfoQuery
- Retours : result: TalentInfoResult?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.HasPlayerEarnedATalentPoint() -> hasEarned`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MicroMenu)
- Retours : hasEarned: bool

### `C_SpecializationInfo.IsInitialized() -> isSpecializationDataInitialized`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Retours : isSpecializationDataInitialized: bool

### `C_SpecializationInfo.IsPvpTalentLocked(talentID) -> locked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : talentID: number
- Retours : locked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.IsSpecSelectionEnabled(classID) -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PlayerSpells, UIPanels_Game)
- Arguments : classID: number
- Retours : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.MatchesCurrentSpecSet(specSetID) -> matches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Soulbinds)
- Arguments : specSetID: number
- Retours : matches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.SetActiveSpecGroup(groupIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : groupIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.SetPetSpecialization(specIndex, petNumber)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StableUI)
- Arguments : specIndex: luaIndex; petNumber: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.SetPvpTalentLocked(talentID, locked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : talentID: number; locked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SpecializationInfo.SetSpecialization(specIndex) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specIndex: luaIndex
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTIVE_TALENT_GROUP_CHANGED`
- Arguments : curr: number; prev: number

### `CONFIRM_PET_UNLEARN`
- Arguments : cost: number

### `CONFIRM_TALENT_WIPE`
- Arguments : cost: number; respecType: number

### `PET_SPECIALIZATION_CHANGED`
- Arguments : aucun documente

### `PLAYER_LEARN_PVP_TALENT_FAILED`
- Arguments : aucun documente

### `PLAYER_LEARN_TALENT_FAILED`
- Arguments : aucun documente

### `PLAYER_PVP_TALENT_UPDATE`
- Arguments : aucun documente

### `PLAYER_TALENT_UPDATE`
- Arguments : aucun documente

### `SPEC_INVOLUNTARILY_CHANGED`
- Arguments : isPet: bool

### `TALENTS_INVOLUNTARILY_RESET`
- Arguments : isPetTalents: bool

## Types

### `PvpTalentInfo` (Structure)
- Champs : talentID: number; name: string; icon: number; selected: bool; available: bool; spellID: number; unlocked: bool; known: bool; grantedByAura: bool; dependenciesUnmet: bool; dependenciesUnmetReason: string?

### `PvpTalentSlotInfo` (Structure)
- Champs : enabled: bool; level: number; selectedTalentID: number?; availableTalentIDs: table<number>

### `SpecializationInfoOutput` (Structure)
- Champs : specId: number = 0; name: string?; description: string?; icon: fileID?; role: string?; primaryStat: luaIndex?; pointsSpent: number = 0; background: string?; previewPointsSpent: number = 0; isUnlocked: bool = True

### `SpecializationInfoQuery` (Structure)
- Champs : specializationIndex: luaIndex; isInspect: bool = False; isPet: bool = False; inspectTarget: string?; sex: number?; groupIndex: luaIndex?; classID: number?

### `TalentInfoQuery` (Structure)
- Champs : groupIndex: luaIndex?; isInspect: bool = False; tier: luaIndex?; column: luaIndex?; target: UnitToken?; specializationIndex: luaIndex?; talentIndex: luaIndex?; isPet: bool = False

### `TalentInfoResult` (Structure)
- Champs : talentID: number = 0; name: string; icon: fileID; tier: luaIndex; column: luaIndex; selected: bool = False; available: bool = False; spellID: number = 0; isPVPTalentUnlocked: bool = False; known: bool = False; grantedByAura: bool = False; rank: luaIndex; maxRank: luaIndex; meetsPrereq: bool = False; previewRank: luaIndex; meetsPreviewPrereq: bool = False; isExceptional: bool = False; hasGoldBorder: bool = False

