---
title: Ref API - C_SplashScreen
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SplashScreen` (namespace `C_SplashScreen`) : 5 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SplashScreen.AcknowledgeSplash()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SplashFrame)

### `C_SplashScreen.CanViewSplashScreen() -> canView`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : canView: bool

### `C_SplashScreen.RequestLatestSplashScreen(fromGameMenu)`
- Statut : **verifie en jeu : present**
- Arguments : fromGameMenu: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_SplashScreen.SendSplashScreenActionLaunchedTelem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SplashFrame)
- Restrictions : HasRestrictions

### `C_SplashScreen.SendSplashScreenCloseTelem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SplashFrame)
- Restrictions : HasRestrictions

## Evenements

### `OPEN_SPLASH_SCREEN`
- Arguments : info: SplashScreenInfo?

## Types

### `SplashScreenInfo` (Structure)
- Champs : textureKit: textureKit; minDisplayCharLevel: number; minQuestDisplayLevel: number; soundKitID: number; allianceQuestID: number?; hordeQuestID: number?; header: string; topLeftFeatureTitle: string; topLeftFeatureDesc: string; bottomLeftFeatureTitle: string; bottomLeftFeatureDesc: string; rightFeatureTitle: string; rightFeatureDesc: string; shouldShowQuest: bool; screenType: SplashScreenType; gameMenuRequest: bool

