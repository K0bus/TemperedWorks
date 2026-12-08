---
title: Ref API - SimpleButtonAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleButtonAPI` (fonctions globales) : 42 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearDisabledTexture()`
- Statut : **verifie en jeu : present**

### `ClearHighlightTexture()`
- Statut : **verifie en jeu : present**

### `ClearNormalTexture()`
- Statut : **verifie en jeu : present**

### `ClearPushedTexture()`
- Statut : **verifie en jeu : present**

### `Click(button, isDown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SecureTransferUI)
- Arguments : button: cstring = LeftButton; isDown: bool = False
- Restrictions : ChecksForbiddenAspects, SecretArguments=NotAllowed

### `Disable()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `Enable()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `GetButtonState() -> buttonState`
- Statut : **verifie en jeu : present**
- Retours : buttonState: SimpleButtonStateToken
- Restrictions : SecretReturnsForAspect

### `GetDisabledFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetDisabledTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetFontString() -> fontString`
- Statut : **verifie en jeu : present**
- Retours : fontString: SimpleFontString

### `GetHighlightFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetHighlightTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetMotionScriptsWhileDisabled() -> motionScriptsWhileDisabled`
- Statut : **verifie en jeu : present**
- Retours : motionScriptsWhileDisabled: bool

### `GetNormalFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetNormalTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetPushedTextOffset() -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : offsetX: uiUnit; offsetY: uiUnit

### `GetPushedTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetText() -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (GroupFinder, Communities, UIPanels_Game)
- Retours : text: cstring
- Restrictions : SecretReturnsForAspect

### `GetTextHeight() -> height`
- Statut : **verifie en jeu : present**
- Retours : height: uiUnit

### `GetTextWidth() -> width`
- Statut : **verifie en jeu : present**
- Retours : width: uiUnit

### `IsEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Retours : isEnabled: bool
- Restrictions : SecretReturnsForAspect

### `RegisterForClicks(buttons)`
- Statut : **verifie en jeu : present**
- Arguments : buttons: ClickButton
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `RegisterForMouse(buttons)`
- Statut : **verifie en jeu : present**
- Arguments : buttons: ClickButton
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetButtonState(buttonState, lock)`
- Statut : **verifie en jeu : present**
- Arguments : buttonState: SimpleButtonStateToken; lock: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetDisabledAtlas(atlas)`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDisabledFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDisabledTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetFontString(fontString)`
- Statut : **verifie en jeu : present**
- Arguments : fontString: SimpleFontString
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetFormattedText(text)`
- Statut : **verifie en jeu : present**
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetHighlightAtlas(atlas, blendMode)`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas; blendMode: BlendMode?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHighlightFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHighlightTexture(asset, blendMode)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset; blendMode: BlendMode?
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetMotionScriptsWhileDisabled(motionScriptsWhileDisabled)`
- Statut : **verifie en jeu : present**
- Arguments : motionScriptsWhileDisabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNormalAtlas(atlas)`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNormalFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNormalTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetPushedAtlas(atlas)`
- Statut : **verifie en jeu : present**
- Arguments : atlas: textureAtlas
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPushedTextOffset(offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : offsetX: uiUnit; offsetY: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPushedTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetText(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : text: cstring = 
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

