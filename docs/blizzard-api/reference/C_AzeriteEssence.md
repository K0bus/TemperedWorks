---
title: Ref API - C_AzeriteEssence
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AzeriteEssence` (namespace `C_AzeriteEssence`) : 21 fonctions, 8 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AzeriteEssence.ActivateEssence(essenceID, milestoneID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteEssenceUI)
- Arguments : essenceID: number; milestoneID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.CanActivateEssence(essenceID, milestoneID) -> canActivate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteEssenceUI)
- Arguments : essenceID: number; milestoneID: number
- Retours : canActivate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.CanDeactivateEssence(milestoneID) -> canDeactivate`
- Statut : **verifie en jeu : present**
- Arguments : milestoneID: number
- Retours : canDeactivate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.CanOpenUI() -> canOpen`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, AzeriteEssenceUI)
- Retours : canOpen: bool

### `C_AzeriteEssence.ClearPendingActivationEssence()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AzeriteEssenceUI)

### `C_AzeriteEssence.CloseForge()`
- Statut : **verifie en jeu : present**

### `C_AzeriteEssence.GetEssenceHyperlink(essenceID, rank) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteEssenceUI)
- Arguments : essenceID: number; rank: number
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.GetEssenceInfo(essenceID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AzeriteEssenceUI, PTRFeedback)
- Arguments : essenceID: number
- Retours : info: AzeriteEssenceInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.GetEssences() -> essences`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteEssenceUI)
- Retours : essences: table<AzeriteEssenceInfo>
- Restrictions : MayReturnNothing

### `C_AzeriteEssence.GetMilestoneEssence(milestoneID) -> essenceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AzeriteEssenceUI)
- Arguments : milestoneID: number
- Retours : essenceID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.GetMilestoneInfo(milestoneID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteEssenceUI)
- Arguments : milestoneID: number
- Retours : info: AzeriteMilestoneInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.GetMilestoneSpell(milestoneID) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AzeriteEssenceUI, FrameXMLUtil)
- Arguments : milestoneID: number
- Retours : spellID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.GetMilestones() -> milestones`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, AzeriteEssenceUI)
- Retours : milestones: table<AzeriteMilestoneInfo>
- Restrictions : MayReturnNothing

### `C_AzeriteEssence.GetNumUnlockedEssences() -> numUnlockedEssences`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteEssenceUI)
- Retours : numUnlockedEssences: number

### `C_AzeriteEssence.GetNumUsableEssences() -> numUsableEssences`
- Statut : **verifie en jeu : present**
- Retours : numUsableEssences: number

### `C_AzeriteEssence.GetPendingActivationEssence() -> essenceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AzeriteEssenceUI)
- Retours : essenceID: number

### `C_AzeriteEssence.HasNeverActivatedAnyEssences() -> hasNeverActivatedAnyEssences`
- Statut : **verifie en jeu : present**
- Retours : hasNeverActivatedAnyEssences: bool

### `C_AzeriteEssence.HasPendingActivationEssence() -> hasEssence`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteEssenceUI)
- Retours : hasEssence: bool

### `C_AzeriteEssence.IsAtForge() -> isAtForge`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AzeriteEssenceUI)
- Retours : isAtForge: bool

### `C_AzeriteEssence.SetPendingActivationEssence(essenceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AzeriteEssenceUI)
- Arguments : essenceID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AzeriteEssence.UnlockMilestone(milestoneID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AzeriteEssenceUI)
- Arguments : milestoneID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `AZERITE_ESSENCE_ACTIVATED`
- Arguments : slot: AzeriteEssenceSlot; essenceID: number

### `AZERITE_ESSENCE_ACTIVATION_FAILED`
- Arguments : slot: AzeriteEssenceSlot; essenceID: number

### `AZERITE_ESSENCE_CHANGED`
- Arguments : essenceID: number; newRank: number

### `AZERITE_ESSENCE_FORGE_CLOSE`
- Arguments : aucun documente

### `AZERITE_ESSENCE_FORGE_OPEN`
- Arguments : aucun documente

### `AZERITE_ESSENCE_MILESTONE_UNLOCKED`
- Arguments : milestoneID: number

### `AZERITE_ESSENCE_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PENDING_AZERITE_ESSENCE_CHANGED`
- Arguments : essenceID: number?

## Types

### `AzeriteEssenceInfo` (Structure)
- Champs : ID: number; name: cstring; rank: number; unlocked: bool; valid: bool; icon: fileID

### `AzeriteMilestoneInfo` (Structure)
- Champs : ID: number; requiredLevel: number; canUnlock: bool; unlocked: bool; rank: number?; slot: AzeriteEssenceSlot?

