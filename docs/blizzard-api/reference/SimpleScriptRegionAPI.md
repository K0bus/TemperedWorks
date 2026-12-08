---
title: Ref API - SimpleScriptRegionAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleScriptRegionAPI` (fonctions globales) : 55 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanChangeProtectedState() -> canChange`
- Statut : **verifie en jeu : present**
- Retours : canChange: bool
- Restrictions : SecretReturnsForAspect

### `CanPropagateMouseClicks() -> canPropagate`
- Statut : **verifie en jeu : present**
- Retours : canPropagate: bool

### `CanPropagateMouseMotion() -> canPropagate`
- Statut : **verifie en jeu : present**
- Retours : canPropagate: bool

### `ClearScripts()`
- Statut : **verifie en jeu : present**
- Role : Remove all script handlers set through Scripts in XML or SetScript in Lua
- Restrictions : ChecksForbiddenAspects

### `CollapsesLayout() -> collapsesLayout`
- Statut : **verifie en jeu : present**
- Retours : collapsesLayout: bool

### `EnableMouse(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `EnableMouseMotion(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `EnableMouseWheel(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `FocusEnter(fromMouseMotion)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : fromMouseMotion: bool = True
- Restrictions : ChecksForbiddenAspects, IsProtectedFunction, SecretArguments=NotAllowed

### `FocusExit(fromMouseMotion)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : fromMouseMotion: bool = True
- Restrictions : ChecksForbiddenAspects, IsProtectedFunction, SecretArguments=NotAllowed

### `GetBottom() -> bottom`
- Statut : **verifie en jeu : present**
- Retours : bottom: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetCenter() -> x, y`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : x: uiUnit; y: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetHeight(ignoreRect) -> height`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : ignoreRect: bool = False
- Retours : height: uiUnit
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `GetLeft() -> left`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : left: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetRect() -> left, bottom, width, height`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; bottom: uiUnit; width: uiUnit; height: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetRight() -> right`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : right: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetRoundLayoutToNearestPixel() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `GetScaledRect() -> left, bottom, width, height`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; bottom: uiUnit; width: uiUnit; height: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetScript(scriptTypeName, bindingType) -> script`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; bindingType: ScriptBindingType = Extrinsic
- Retours : script: LuaFunctionReference
- Restrictions : ChecksForbiddenAspects, ConstSecretAccessor, RequiresSupportedScript, SecretArguments=AllowedWhenUntainted

### `GetSize(ignoreRect) -> width, height`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (SharedXML)
- Arguments : ignoreRect: bool = False
- Retours : width: uiUnit; height: uiUnit
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `GetSourceLocation() -> location`
- Statut : **verifie en jeu : present**
- Retours : location: string
- Restrictions : SecretReturnsForAspect

### `GetTop() -> top`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Menu)
- Retours : top: uiUnit
- Restrictions : MayReturnNothing, SecretWhenAnchoringSecret

### `GetWidth(ignoreRect) -> width`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, UIPanels_Game)
- Arguments : ignoreRect: bool = False
- Retours : width: uiUnit
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `HasScript(scriptName) -> hasScript`
- Statut : **verifie en jeu : present**
- Arguments : scriptName: cstring
- Retours : hasScript: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `Hide()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)

### `HookScript(scriptTypeName, script, bindingType) -> success`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; script: LuaFunctionReference; bindingType: ScriptBindingType = Extrinsic
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, RequiresAssignableScript, SecretArguments=AllowedWhenUntainted

### `Intersects(region) -> intersects`
- Statut : **verifie en jeu : present**
- Arguments : region: ScriptRegion
- Retours : intersects: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `IsAnchoringRestricted() -> isRestricted`
- Statut : **verifie en jeu : present**
- Retours : isRestricted: bool
- Restrictions : SecretReturnsForAspect

### `IsAnchoringSecret() -> isSecret`
- Statut : **verifie en jeu : present**
- Retours : isSecret: bool
- Restrictions : SecretReturnsForAspect

### `IsCollapsed() -> isCollapsed`
- Statut : **verifie en jeu : present**
- Retours : isCollapsed: bool

### `IsDragging() -> isDragging`
- Statut : **verifie en jeu : present**
- Retours : isDragging: bool

### `IsMouseClickEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsMouseEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsMouseMotionEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsMouseMotionFocus() -> isMouseMotionFocus`
- Statut : **verifie en jeu : present**
- Retours : isMouseMotionFocus: bool
- Restrictions : ChecksForbiddenAspects

### `IsMouseOver(offsetTop, offsetBottom, offsetLeft, offsetRight) -> isMouseOver`
- Statut : **verifie en jeu : present**
- Arguments : offsetTop: uiUnit = 0; offsetBottom: uiUnit = 0; offsetLeft: uiUnit = 0; offsetRight: uiUnit = 0
- Retours : isMouseOver: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `IsMouseWheelEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsProtected() -> isProtected, isProtectedExplicitly`
- Statut : **verifie en jeu : present**
- Retours : isProtected: bool; isProtectedExplicitly: bool
- Restrictions : SecretReturnsForAspect

### `IsRectValid() -> isValid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LegacySystem)
- Retours : isValid: bool

### `IsShown() -> isShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isShown: bool
- Restrictions : SecretReturnsForAspect

### `IsVisible() -> isVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isVisible: bool
- Restrictions : SecretReturnsForAspect

### `MouseDown(button)`
- Statut : **verifie en jeu : present**
- Arguments : button: cstring = LeftButton
- Restrictions : ChecksForbiddenAspects, IsProtectedFunction, SecretArguments=NotAllowed

### `MouseUp(button)`
- Statut : **verifie en jeu : present**
- Arguments : button: cstring = LeftButton
- Restrictions : ChecksForbiddenAspects, IsProtectedFunction, SecretArguments=NotAllowed

### `SetCollapsesLayout(collapsesLayout)`
- Statut : **verifie en jeu : present**
- Arguments : collapsesLayout: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetMouseClickEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetMouseMotionEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetParent(parent)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Menu)
- Arguments : parent: SimpleFrame?
- Restrictions : CheckAllowChangeParent, IsProtectedFunction, SecretArguments=NotAllowed

### `SetPassThroughButtons(buttons)`
- Statut : **verifie en jeu : present**
- Arguments : buttons: MouseButton
- Restrictions : HasRestrictions, IsProtectedFunction, SecretArguments=NotAllowed

### `SetPropagateMouseClicks(propagate)`
- Statut : **verifie en jeu : present**
- Arguments : propagate: bool
- Restrictions : HasRestrictions, IsProtectedFunction, SecretArguments=NotAllowed

### `SetPropagateMouseMotion(propagate)`
- Statut : **verifie en jeu : present**
- Arguments : propagate: bool
- Restrictions : HasRestrictions, IsProtectedFunction, SecretArguments=NotAllowed

### `SetRoundLayoutToNearestPixel(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetScript(scriptTypeName, script)`
- Statut : **verifie en jeu : present**
- Arguments : scriptTypeName: ScriptTypeName; script: LuaFunctionReference?
- Restrictions : ChecksForbiddenAspects, RequiresAssignableScript, SecretArguments=AllowedWhenUntainted

### `SetShown(show)`
- Statut : **verifie en jeu : present**
- Arguments : show: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `ShouldButtonPassThrough(button) -> shouldPassThrough`
- Statut : **verifie en jeu : present**
- Arguments : button: MouseButton
- Retours : shouldPassThrough: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Show()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterWarnings, UnitFrame)

