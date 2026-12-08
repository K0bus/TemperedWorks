---
title: Ref API - C_ReportSystem
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ReportSystem` (namespace `C_ReportSystem`) : 12 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ReportSystem.CanReportPlayer(playerLocation) -> canReport`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared, UnitPopup)
- Arguments : playerLocation: PlayerLocation
- Retours : canReport: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.CanReportPlayerForLanguage(playerLocation) -> canReport`
- Statut : **verifie en jeu : present**
- Arguments : playerLocation: PlayerLocation
- Retours : canReport: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.GetMajorCategoriesForReportType(reportType) -> majorCategories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : reportType: ReportType
- Retours : majorCategories: table<ReportMajorCategory>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.GetMajorCategoryString(majorCategory) -> majorCategoryString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : majorCategory: ReportMajorCategory
- Retours : majorCategoryString: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.GetMinorCategoriesForReportTypeAndMajorCategory(reportType, majorCategory) -> minorCategories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : reportType: ReportType; majorCategory: ReportMajorCategory
- Retours : minorCategories: table<ReportMinorCategory>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.GetMinorCategoryString(minorCategory) -> minorCategoryString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : minorCategory: ReportMinorCategory
- Retours : minorCategoryString: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.ReportServerLag()`
- Statut : **verifie en jeu : present**

### `C_ReportSystem.ReportStuckInCombat()`
- Statut : **verifie en jeu : present**

### `C_ReportSystem.RequiresScreenshotForReportType(reportType, majorCategory) -> requiresScreenshot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : reportType: ReportType; majorCategory: ReportMajorCategory
- Retours : requiresScreenshot: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.SendReport(reportInfo, playerLocation)`
- Statut : **verifie en jeu : present**
- Role : Not allowed to be called by addons
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : reportInfo: ReportInfo; playerLocation: PlayerLocation?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.SetScreenshotPreviewTexture(textureObject)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : textureObject: SimpleTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ReportSystem.TakeReportScreenshot()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)

## Evenements

### `REPORT_PLAYER_RESULT`
- Arguments : result: SendReportResult; reportType: ReportType

### `REPORT_SCREENSHOT_READY`
- Arguments : aucun documente

