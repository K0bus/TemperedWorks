---
title: Ref API - C_Covenants
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Covenant` (namespace `C_Covenants`) : 3 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Covenants.GetActiveCovenantID() -> covenantID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (Soulbinds, LandingSoulbinds, GarrisonUI)
- Retours : covenantID: number

### `C_Covenants.GetCovenantData(covenantID) -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (CovenantToasts, GarrisonUI, Soulbinds)
- Arguments : covenantID: number
- Retours : data: CovenantData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Covenants.GetCovenantIDs() -> covenantID`
- Statut : **verifie en jeu : present**
- Retours : covenantID: table<number>

## Evenements

### `COVENANT_CHOSEN`
- Arguments : covenantID: number

## Types

### `CovenantData` (Structure)
- Champs : ID: number; textureKit: textureKit; celebrationSoundKit: number; animaChannelSelectSoundKit: number; animaChannelActiveSoundKit: number; animaGemsFullSoundKit: number; animaNewGemSoundKit: number; animaReinforceSelectSoundKit: number; upgradeTabSelectSoundKitID: number; reservoirFullSoundKitID: number; beginResearchSoundKitID: number; renownFanfareSoundKitID: number; factionID: number; name: cstring; soulbindIDs: table<number>

