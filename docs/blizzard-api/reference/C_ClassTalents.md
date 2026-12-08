---
title: Ref API - C_ClassTalents
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ClassTalents` (namespace `C_ClassTalents`) : 31 fonctions, 8 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ClassTalents.CanChangeTalents() -> canChange, canAdd, changeError`
- Statut : **verifie en jeu : present**
- Role : Returns true only if the player has staged changes and can commit their talents in their current state.
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : canChange: bool; canAdd: bool; changeError: string?

### `C_ClassTalents.CanCreateNewConfig() -> canCreate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Retours : canCreate: bool

### `C_ClassTalents.CanEditTalents() -> canEdit, changeError`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player could switch talents if they staged a proper loadout.
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : canEdit: bool; changeError: cstring

### `C_ClassTalents.CommitConfig(savedConfigID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : savedConfigID: number?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.DeleteConfig(configID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.GetActiveConfigID() -> activeConfigID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PlayerSpells)
- Retours : activeConfigID: number?

### `C_ClassTalents.GetActiveHeroTalentSpec() -> heroSpecID`
- Statut : **verifie en jeu : present**
- Role : Returns the SubTreeID of the player's active Hero Talent Specialization SubTree.
- Usage dans l'UI Blizzard : 1 appels (MicroMenu)
- Retours : heroSpecID: number?

### `C_ClassTalents.GetConfigIDsBySpecID(specID) -> configIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specID: number?
- Retours : configIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.GetHasStarterBuild() -> hasStarterBuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Retours : hasStarterBuild: bool

### `C_ClassTalents.GetHeroTalentSpecsForClassSpec(configID, classSpecID) -> subTreeIDs, requiredPlayerLevel`
- Statut : **verifie en jeu : present**
- Role : Returns the SubTreeIDs of the Hero Talent Specializations available to a Class Specialization and config; Returns nothing if none available
- Usage dans l'UI Blizzard : 3 appels (Tutorials, MicroMenu, PlayerSpells)
- Arguments : configID: number?; classSpecID: number?
- Retours : subTreeIDs: table<number>?; requiredPlayerLevel: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.GetLastSelectedSavedConfigID(specID) -> configID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : specID: number
- Retours : configID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.GetNextStarterBuildPurchase() -> nodeID, entryID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Retours : nodeID: number?; entryID: number?

### `C_ClassTalents.GetStarterBuildActive() -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Retours : isActive: bool

### `C_ClassTalents.GetTraitTreeForSpec(specID) -> treeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specID: number
- Retours : treeID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.HasUnspentHeroTalentPoints() -> hasUnspentPoints, numHeroPoints`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player has any unspent talent points in their active hero talent tree. If hasUnspentPoints is true, numHeroPoints will be greater than zero.
- Usage dans l'UI Blizzard : 2 appels (MicroMenu, PlayerSpells)
- Retours : hasUnspentPoints: bool; numHeroPoints: number

### `C_ClassTalents.HasUnspentTalentPoints() -> hasUnspentPoints, numClassPoints, numSpecPoints`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player has any unspent talent points in their class or spec talent trees. If hasUnspentPoints is true, the number of unspent points for at least one of the trees will be greater than zero. Hero talent points are not included by this function.
- Usage dans l'UI Blizzard : 10 appels (Tutorials, MicroMenu, PlayerSpells)
- Retours : hasUnspentPoints: bool; numClassPoints: number; numSpecPoints: number

### `C_ClassTalents.ImportLoadout(configID, entries, name, importString) -> success, importError`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number; entries: table<ImportLoadoutEntryInfo>; name: string; importString: string?
- Retours : success: bool; importError: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.InitializeViewLoadout(specID, level)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : specID: number; level: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.IsConfigPopulated(configID) -> isPopulated`
- Statut : **verifie en jeu : present**
- Role : New configs may or may not be populated and ready to load immediately after creation. Avoid calling for configs intentionally created empty.
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number
- Retours : isPopulated: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.LoadConfig(configID, autoApply) -> result, changeError, newLearnedNodeIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number; autoApply: bool
- Retours : result: LoadConfigResult; changeError: string?; newLearnedNodeIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.RenameConfig(configID, name) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number; name: string
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.RequestNewConfig(name) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : name: string
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SaveConfig(configID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : configID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SetStarterBuildActive(active) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : active: bool
- Retours : result: LoadConfigResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SetUsesSharedActionBars(configID, usesShared)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : configID: number; usesShared: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SwitchToLoadoutByIndex(loadoutIndex)`
- Statut : **verifie en jeu : present**
- Role : Loads loadout for the current specialization by dropdown index. Indices start at 1.
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : loadoutIndex: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SwitchToLoadoutByName(loadoutName)`
- Statut : **verifie en jeu : present**
- Role : Loads loadout for the current specialization by name. Loads the first one found in the case of duplicate names.
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : loadoutName: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SwitchToSpecializationByIndex(specIndex)`
- Statut : **verifie en jeu : present**
- Role : Activates specialization for the current class by index in the order within the Specializations tab. Indices start at 1.
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : specIndex: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.SwitchToSpecializationByName(specName)`
- Statut : **verifie en jeu : present**
- Role : Activates specialization for the current class by spec name.
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : specName: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.UpdateLastSelectedSavedConfigID(specID, configID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells)
- Arguments : specID: number; configID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClassTalents.ViewLoadout(entries, importString) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PlayerSpells)
- Arguments : entries: table<ImportLoadoutEntryInfo>; importString: string?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTIVE_COMBAT_CONFIG_CHANGED`
- Arguments : configID: number

### `CLASS_TALENTS_SWITCH_TO_LOADOUT_BY_INDEX`
- Arguments : loadoutIndex: number
- Restrictions : CallbackEvent

### `CLASS_TALENTS_SWITCH_TO_LOADOUT_BY_NAME`
- Arguments : loadoutName: cstring
- Restrictions : CallbackEvent

### `CLASS_TALENTS_SWITCH_TO_SPECIALIZATION_BY_INDEX`
- Arguments : specIndex: number
- Restrictions : CallbackEvent

### `CLASS_TALENTS_SWITCH_TO_SPECIALIZATION_BY_NAME`
- Arguments : specName: cstring
- Restrictions : CallbackEvent

### `SELECTED_LOADOUT_CHANGED`
- Arguments : aucun documente

### `SPECIALIZATION_CHANGE_CAST_FAILED`
- Arguments : aucun documente

### `STARTER_BUILD_ACTIVATION_FAILED`
- Arguments : aucun documente

## Types

### `LoadConfigResult` (Enumeration)
- Valeurs : Error=0, NoChangesNecessary=1, LoadInProgress=2, Ready=3

### `ImportLoadoutEntryInfo` (Structure)
- Champs : nodeID: number; ranksGranted: number; ranksPurchased: number; selectionEntryID: number

