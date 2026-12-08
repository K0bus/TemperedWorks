---
title: Ref API - C_PhotoSharing
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PhotoSharingUI` (namespace `C_PhotoSharing`) : 11 fonctions, 5 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PhotoSharing.BeginAuthorizationFlow()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame, PhotoSharing)

### `C_PhotoSharing.ClearAuthorization()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame)

### `C_PhotoSharing.CompleteAuthorizationFlow(callbackURL)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PhotoSharing)
- Arguments : callbackURL: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PhotoSharing.GetCropRatio() -> cropRatio`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PhotoSharing)
- Retours : cropRatio: number

### `C_PhotoSharing.GetPhotoSharingAuthURL() -> authUrl`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PhotoSharing)
- Retours : authUrl: cstring

### `C_PhotoSharing.GetStatus() -> status`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : status: PhotoSharingStatus

### `C_PhotoSharing.IsAuthorized() -> authorized`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Frame, PhotoSharing)
- Retours : authorized: bool

### `C_PhotoSharing.IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame, Settings_Shared)
- Retours : enabled: bool

### `C_PhotoSharing.SetScreenshotPreviewTexture(textureObject)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PhotoSharing)
- Arguments : textureObject: SimpleTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PhotoSharing.TakePhoto()`
- Statut : **verifie en jeu : present**

### `C_PhotoSharing.UploadPhotoToService(optionalTitle, optionalDescription)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PhotoSharing)
- Arguments : optionalTitle: cstring = ; optionalDescription: cstring = 
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PHOTO_SHARING_AUTHORIZATION_NEEDED`
- Arguments : aucun documente

### `PHOTO_SHARING_AUTHORIZATION_UPDATED`
- Arguments : showNotification: bool

### `PHOTO_SHARING_PHOTO_UPLOAD_STATUS`
- Arguments : uploadStatus: PhotoSharingUploadStatus

### `PHOTO_SHARING_SCREENSHOT_READY`
- Arguments : aucun documente

### `PHOTO_SHARING_THIRD_PARTY_AUTHORIZATION_NEEDED`
- Arguments : authUrl: string

