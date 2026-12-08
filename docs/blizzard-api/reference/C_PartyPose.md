---
title: Ref API - C_PartyPose
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PartyPose` (namespace `C_PartyPose`) : 4 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PartyPose.ExtraAction(partyPoseID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MatchCelebrationPartyPoseUI)
- Arguments : partyPoseID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PartyPose.GetPartyPoseInfoByID(mapID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PartyPoseUI)
- Arguments : mapID: number
- Retours : info: PartyPoseInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PartyPose.GetPartyPoseInfoByMapID(mapID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PartyPoseUI)
- Arguments : mapID: number
- Retours : info: PartyPoseInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PartyPose.HasExtraAction(partyPoseID) -> hasExtraAction`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MatchCelebrationPartyPoseUI)
- Arguments : partyPoseID: number
- Retours : hasExtraAction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SHOW_PARTY_POSE_UI`
- Arguments : mapID: number; won: bool

## Types

### `PartyPoseInfo` (Structure)
- Champs : partyPoseID: number; mapID: number; widgetSetID: number?; victoryModelSceneID: number; defeatModelSceneID: number; victorySoundKitID: number; defeatSoundKitID: number; uiTextureKit: textureKit?; titleText: string?; extraButtonText: string?; flags: PartyPoseFlags

