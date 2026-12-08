---
title: Ref API - C_Texture
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TextureUtils` (namespace `C_Texture`) : 11 fonctions, 1 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Texture.ClearTitleIconTexture(texture)`
- Statut : **verifie en jeu : present**
- Arguments : texture: SimpleTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.GetAtlasElementID(atlas) -> elementID`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas
- Retours : elementID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.GetAtlasElements() -> atlases`
- Statut : **verifie en jeu : present**
- Retours : atlases: table<textureAtlas>

### `C_Texture.GetAtlasExists(atlas) -> atlasExists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, EncounterJournal)
- Arguments : atlas: textureAtlas
- Retours : atlasExists: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.GetAtlasID(atlas) -> atlasID`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas
- Retours : atlasID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.GetAtlasInfo(atlas) -> info`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 91 appels (SharedXML, UIWidgets, Professions)
- Arguments : atlas: textureAtlas
- Retours : info: AtlasInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Texture.GetFilenameFromFileDataID(fileDataID) -> filename`
- Statut : **verifie en jeu : present**
- Arguments : fileDataID: number
- Retours : filename: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.GetTitleIconTexture(titleID, version, callback, subIcon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (FriendsFrame, BNet, ChatFrameBase)
- Arguments : titleID: string; version: TitleIconVersion; callback: GetTitleIconTextureCallback; subIcon: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.IsTitleIconTextureReady(titleID, version, subIcon) -> ready`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FriendsFrame)
- Arguments : titleID: string; version: TitleIconVersion; subIcon: string?
- Retours : ready: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.SetTitleIconTexture(texture, titleID, version, subIcon)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame)
- Arguments : texture: SimpleTexture; titleID: string; version: TitleIconVersion; subIcon: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Texture.SetURLTexture(texture, url)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (CatalogShop, CatalogShopSharedTemplates)
- Arguments : texture: SimpleTexture; url: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `URL_TEXTURE_REQUEST_RESULT`
- Arguments : texture: SimpleTexture; result: UrlTextureResult

## Types

### `TitleIconVersion` (Enumeration)
- Valeurs : Small=0, Medium=1, Large=2

### `UrlTextureResult` (Enumeration)
- Valeurs : Found=1, NotFound=2, Requested=3, NotAllowed=4

### `AtlasInfo` (Structure)
- Champs : elementName: cstring; width: number; height: number; rawSize: vector2; leftTexCoord: number; rightTexCoord: number; topTexCoord: number; bottomTexCoord: number; tilesHorizontally: bool; tilesVertically: bool; file: fileID?; filename: string?; sliceData: UITextureSliceData?

### `GetTitleIconTextureCallback` (CallbackType)

