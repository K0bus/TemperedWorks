---
title: Ref API - SimpleFrameAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleFrameAPI` (fonctions globales) : 126 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AbortDrag()`
- Statut : **verifie en jeu : present**

### `AddRoleset(roleset)`
- Statut : **verifie en jeu : present**
- Role : Adds a roleset tag to this frame without removing existing ones.
- Arguments : roleset: string
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `CanChangeAttribute() -> canChangeAttributes`
- Statut : **verifie en jeu : present**
- Retours : canChangeAttributes: bool
- Restrictions : SecretReturnsForAspect

### `ClearAlphaGradient()`
- Statut : **verifie en jeu : present**

### `ClearAttribute(attributeName) -> cleared`
- Statut : **verifie en jeu : present**
- Arguments : attributeName: cstring
- Retours : cleared: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed, SecretReturnsForAspect

### `ClearAttributes()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `CreateFontString(name, drawLayer, templateName) -> line`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?
- Retours : line: SimpleFontString
- Restrictions : SecretArguments=NotAllowed

### `CreateLine(name, drawLayer, templateName, subLevel) -> line`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (MapCanvas)
- Arguments : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?; subLevel: number?
- Retours : line: SimpleLine
- Restrictions : SecretArguments=NotAllowed

### `CreateMaskTexture(name, drawLayer, templateName, subLevel) -> maskTexture`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?; subLevel: number?
- Retours : maskTexture: SimpleMaskTexture
- Restrictions : SecretArguments=NotAllowed

### `CreateTexture(name, drawLayer, templateName, subLevel) -> texture`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?; subLevel: number?
- Retours : texture: SimpleTexture
- Restrictions : SecretArguments=NotAllowed

### `CreateVectorGraphics(name, drawLayer, templateName, subLevel) -> vectorGraphics`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?; subLevel: number?
- Retours : vectorGraphics: SimpleVectorGraphics
- Restrictions : SecretArguments=NotAllowed

### `DesaturateHierarchy(desaturation, excludeRoot)`
- Statut : **verifie en jeu : present**
- Arguments : desaturation: number; excludeRoot: bool = False
- Restrictions : SecretArguments=NotAllowed

### `DisableDrawLayer(layer)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Restrictions : SecretArguments=AllowedWhenUntainted

### `DoesClipChildren() -> clipsChildren`
- Statut : **verifie en jeu : present**
- Retours : clipsChildren: bool

### `DoesHyperlinkPropagateToParent() -> canPropagate`
- Statut : **verifie en jeu : present**
- Role : Returns whether hyperlink events (ex. OnHyperlinkEnter, OnHyperlinkLeave, OnHyperlinkClick) are propagated to this frame's parent.
- Retours : canPropagate: bool

### `EnableDrawLayer(layer)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Restrictions : SecretArguments=AllowedWhenUntainted

### `EnableGamePadButton(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `EnableGamePadStick(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `EnableKeyboard(enable)`
- Statut : **verifie en jeu : present**
- Arguments : enable: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `ExecuteAttribute(attributeName, arguments) -> success, returns`
- Statut : **verifie en jeu : present**
- Arguments : attributeName: cstring; arguments: cstring?
- Retours : success: bool; returns: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `GetAlpha() -> alpha`
- Statut : **verifie en jeu : present**
- Retours : alpha: SingleColorValue
- Restrictions : SecretReturnsForAspect

### `GetAttribute(attributeName) -> value`
- Statut : **verifie en jeu : present**
- Arguments : attributeName: cstring
- Retours : value: cstring
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `GetBoundsRect() -> left, bottom, width, height`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; bottom: uiUnit; width: uiUnit; height: uiUnit

### `GetChildren() -> children`
- Statut : **verifie en jeu : present**
- Retours : children: SimpleFrame
- Restrictions : SecretReturnsForAspect

### `GetClampRectInsets() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit

### `GetDontSavePosition() -> dontSave`
- Statut : **verifie en jeu : present**
- Retours : dontSave: bool

### `GetEffectiveAlpha() -> effectiveAlpha`
- Statut : **verifie en jeu : present**
- Retours : effectiveAlpha: SingleColorValue
- Restrictions : RequiresScriptObjectAlphaAccess, SecretReturnsForAspect

### `GetEffectiveScale() -> effectiveScale`
- Statut : **verifie en jeu : present**
- Retours : effectiveScale: number
- Restrictions : SecretReturnsForAspect

### `GetEffectivelyFlattensRenderLayers() -> flatten`
- Statut : **verifie en jeu : present**
- Retours : flatten: bool

### `GetFlattensRenderLayers() -> flatten`
- Statut : **verifie en jeu : present**
- Retours : flatten: bool

### `GetFrameLevel() -> frameLevel`
- Statut : **verifie en jeu : present**
- Retours : frameLevel: number
- Restrictions : SecretReturnsForAspect

### `GetFrameStrata() -> strata`
- Statut : **verifie en jeu : present**
- Retours : strata: FrameStrata
- Restrictions : SecretReturnsForAspect

### `GetHighestFrameLevel(iterateAllChildren) -> frameLevel`
- Statut : **verifie en jeu : present**
- Role : Returns the highest framelevel of the frame and its first order children, or all children if iterateAllChildren is true.
- Arguments : iterateAllChildren: bool = False
- Retours : frameLevel: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetHitRectInsets() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit

### `GetHyperlinksEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `GetID() -> id`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Retours : id: number
- Restrictions : SecretReturnsForAspect

### `GetNumChildren() -> numChildren`
- Statut : **verifie en jeu : present**
- Retours : numChildren: number
- Restrictions : SecretReturnsForAspect

### `GetNumRegions() -> numRegions`
- Statut : **verifie en jeu : present**
- Retours : numRegions: number
- Restrictions : SecretReturnsForAspect

### `GetOnUpdateMode() -> onUpdateMode`
- Statut : **verifie en jeu : present**
- Role : Returns the currently configured OnUpdate script execution mode.
- Retours : onUpdateMode: OnUpdateMode

### `GetPropagateKeyboardInput() -> propagate`
- Statut : **verifie en jeu : present**
- Retours : propagate: bool

### `GetRaisedFrameLevel() -> frameLevel`
- Statut : **verifie en jeu : present**
- Retours : frameLevel: number

### `GetRegions() -> regions`
- Statut : **verifie en jeu : present**
- Retours : regions: SimpleRegion
- Restrictions : SecretReturnsForAspect

### `GetResizeBounds() -> minWidth, minHeight, maxWidth, maxHeight`
- Statut : **verifie en jeu : present**
- Retours : minWidth: uiUnit; minHeight: uiUnit; maxWidth: uiUnit; maxHeight: uiUnit

### `GetRolesetNames() -> rolesets`
- Statut : **verifie en jeu : present**
- Role : Returns the roleset tags assigned to this frame. Returns a list containing 'roleless' if none are assigned.
- Retours : rolesets: table<string>

### `GetScale() -> frameScale`
- Statut : **verifie en jeu : present**
- Retours : frameScale: number
- Restrictions : SecretReturnsForAspect

### `GetWindow() -> window`
- Statut : **verifie en jeu : present**
- Retours : window: SimpleWindow

### `HasAlphaGradient() -> hasAlphaGradient`
- Statut : **verifie en jeu : present**
- Retours : hasAlphaGradient: bool

### `HasFixedFrameLevel() -> isFixed`
- Statut : **verifie en jeu : present**
- Retours : isFixed: bool

### `HasFixedFrameStrata() -> isFixed`
- Statut : **verifie en jeu : present**
- Retours : isFixed: bool

### `Hide()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Restrictions : IsProtectedFunction

### `InterceptStartDrag(delegate) -> success`
- Statut : **verifie en jeu : present**
- Arguments : delegate: SimpleFrame
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsClampedToScreen() -> clampedToScreen`
- Statut : **verifie en jeu : present**
- Retours : clampedToScreen: bool

### `IsDrawLayerEnabled(layer) -> isEnabled`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Retours : isEnabled: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `IsEventRegistered(eventName) -> isRegistered, units`
- Statut : **verifie en jeu : present**
- Arguments : eventName: cstring
- Retours : isRegistered: bool; units: UnitTokenType?
- Restrictions : ChecksForbiddenAspects, ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `IsFrameBuffer() -> isFrameBuffer`
- Statut : **verifie en jeu : present**
- Retours : isFrameBuffer: bool

### `IsGamePadButtonEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsGamePadStickEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsHighlightLocked() -> locked`
- Statut : **verifie en jeu : present**
- Retours : locked: bool

### `IsIgnoringChildrenForBounds() -> ignore`
- Statut : **verifie en jeu : present**
- Retours : ignore: bool

### `IsIgnoringParentAlpha() -> ignore`
- Statut : **verifie en jeu : present**
- Retours : ignore: bool

### `IsIgnoringParentScale() -> ignore`
- Statut : **verifie en jeu : present**
- Retours : ignore: bool

### `IsKeyboardEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsMovable() -> isMovable`
- Statut : **verifie en jeu : present**
- Retours : isMovable: bool

### `IsObjectLoaded() -> isLoaded`
- Statut : **verifie en jeu : present**
- Retours : isLoaded: bool

### `IsResizable() -> resizable`
- Statut : **verifie en jeu : present**
- Retours : resizable: bool

### `IsRolesetFiltered() -> isRolesetFiltered`
- Statut : **verifie en jeu : present**
- Role : Returns whether this frame is hidden because of its rolesets being filtered.
- Retours : isRolesetFiltered: bool

### `IsShown() -> isShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isShown: bool
- Restrictions : SecretReturnsForAspect

### `IsToplevel() -> isTopLevel`
- Statut : **verifie en jeu : present**
- Retours : isTopLevel: bool
- Restrictions : SecretReturnsForAspect

### `IsUserPlaced() -> isUserPlaced`
- Statut : **verifie en jeu : present**
- Retours : isUserPlaced: bool

### `IsUsingParentLevel() -> usingParentLevel`
- Statut : **verifie en jeu : present**
- Retours : usingParentLevel: bool

### `IsVisible() -> isVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : isVisible: bool
- Restrictions : SecretReturnsForAspect

### `LockHighlight()`
- Statut : **verifie en jeu : present**

### `Lower()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `Raise()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `RegisterAllEvents()`
- Statut : **verifie en jeu : present**
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects

### `RegisterEvent(eventName) -> registered`
- Statut : **verifie en jeu : present**
- Arguments : eventName: cstring
- Retours : registered: bool
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `RegisterEventCallback(eventName, cb) -> registered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ChatFrame, SharedXMLBase, SharedXMLGame)
- Arguments : eventName: cstring; cb: FrameEventCallbackType
- Retours : registered: bool
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `RegisterForDrag(buttons)`
- Statut : **verifie en jeu : present**
- Arguments : buttons: MouseButton
- Restrictions : SecretArguments=AllowedWhenUntainted

### `RegisterUnitEvent(eventName, units) -> registered`
- Statut : **verifie en jeu : present**
- Arguments : eventName: cstring; units: UnitTokenType
- Retours : registered: bool
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `RegisterUnitEventCallback(eventName, cb, units) -> registered`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : eventName: cstring; cb: FrameEventCallbackType; units: UnitTokenType
- Retours : registered: bool
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `RemoveRoleset(roleset)`
- Statut : **verifie en jeu : present**
- Role : Removes a roleset tag from this frame.
- Arguments : roleset: string
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `ResizeToBoundsRect()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `RotateTextures(radians, x, y)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number; x: number = 0.5; y: number = 0.5
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAlpha(alpha)`
- Statut : **verifie en jeu : present**
- Arguments : alpha: SingleColorValue
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetAlphaFromBoolean(value, alphaIfTrue, alphaIfFalse)`
- Statut : **verifie en jeu : present**
- Arguments : value: bool; alphaIfTrue: SingleColorValue = 255; alphaIfFalse: SingleColorValue = 0
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetAlphaGradient(index, gradient)`
- Statut : **verifie en jeu : present**
- Arguments : index: number; gradient: vector2
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAttribute(attributeName, value)`
- Statut : **verifie en jeu : present**
- Arguments : attributeName: cstring; value: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `SetAttributeNoHandler(attributeName, value)`
- Statut : **verifie en jeu : present**
- Arguments : attributeName: cstring; value: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `SetClampRectInsets(left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Arguments : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetClampedToScreen(clampedToScreen)`
- Statut : **verifie en jeu : present**
- Arguments : clampedToScreen: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetClipsChildren(clipsChildren)`
- Statut : **verifie en jeu : present**
- Arguments : clipsChildren: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDontSavePosition(dontSave)`
- Statut : **verifie en jeu : present**
- Arguments : dontSave: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDrawLayerEnabled(layer, isEnabled)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer; isEnabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFixedFrameLevel(isFixed)`
- Statut : **verifie en jeu : present**
- Arguments : isFixed: bool
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetFixedFrameStrata(isFixed)`
- Statut : **verifie en jeu : present**
- Arguments : isFixed: bool
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetFlattensRenderLayers(flatten)`
- Statut : **verifie en jeu : present**
- Arguments : flatten: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFrameLevel(frameLevel)`
- Statut : **verifie en jeu : present**
- Arguments : frameLevel: number
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetFrameStrata(strata)`
- Statut : **verifie en jeu : present**
- Arguments : strata: FrameStrata
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetHighlightLocked(locked)`
- Statut : **verifie en jeu : present**
- Arguments : locked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHitRectInsets(left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Arguments : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetHyperlinkPropagateToParent(canPropagate)`
- Statut : **verifie en jeu : present**
- Role : Enables or disables propagating hyperlink events (ex. OnHyperlinkEnter, OnHyperlinkLeave, OnHyperlinkClick) to this frame's parent.
- Arguments : canPropagate: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `SetHyperlinksEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetID(id)`
- Statut : **verifie en jeu : present**
- Arguments : id: number
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetIgnoreParentAlpha(ignore)`
- Statut : **verifie en jeu : present**
- Arguments : ignore: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIgnoreParentScale(ignore)`
- Statut : **verifie en jeu : present**
- Arguments : ignore: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetIgnoringChildrenForBounds(ignore)`
- Statut : **verifie en jeu : present**
- Arguments : ignore: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIsFrameBuffer(isFrameBuffer)`
- Statut : **verifie en jeu : present**
- Arguments : isFrameBuffer: bool
- Restrictions : SecretArguments=NotAllowed

### `SetMovable(movable)`
- Statut : **verifie en jeu : present**
- Arguments : movable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetOnUpdateMode(onUpdateMode)`
- Statut : **verifie en jeu : present**
- Role : Changes when OnUpdate scripts are executed for this object.
- Arguments : onUpdateMode: OnUpdateMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPropagateKeyboardInput(propagate)`
- Statut : **verifie en jeu : present**
- Arguments : propagate: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `SetResizable(resizable)`
- Statut : **verifie en jeu : present**
- Arguments : resizable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)`
- Statut : **verifie en jeu : present**
- Arguments : minWidth: uiUnit; minHeight: uiUnit; maxWidth: uiUnit?; maxHeight: uiUnit?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRolesets(rolesetsString)`
- Statut : **verifie en jeu : present**
- Role : Sets the roleset tags for this frame, used by the UI mode system to gate visibility. Supports comma-separated names to assign multiple rolesets. Pass nil to clear.
- Arguments : rolesetsString: cstring?
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetScale(scale)`
- Statut : **verifie en jeu : present**
- Arguments : scale: number
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetShown(shown)`
- Statut : **verifie en jeu : present**
- Arguments : shown: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetToplevel(topLevel)`
- Statut : **verifie en jeu : present**
- Arguments : topLevel: bool
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetUserPlaced(userPlaced)`
- Statut : **verifie en jeu : present**
- Arguments : userPlaced: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUsingParentLevel(usingParentLevel)`
- Statut : **verifie en jeu : present**
- Arguments : usingParentLevel: bool
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetWindow(window)`
- Statut : **verifie en jeu : present**
- Arguments : window: SimpleWindow?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Show()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterWarnings, UnitFrame)
- Restrictions : IsProtectedFunction

### `StartMoving(alwaysStartFromMouse)`
- Statut : **verifie en jeu : present**
- Arguments : alwaysStartFromMouse: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `StartSizing(resizePoint, alwaysStartFromMouse)`
- Statut : **verifie en jeu : present**
- Arguments : resizePoint: FramePoint?; alwaysStartFromMouse: bool = False
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `StopMovingOrSizing()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `UnlockHighlight()`
- Statut : **verifie en jeu : present**

### `UnregisterAllEvents()`
- Statut : **verifie en jeu : present**
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects

### `UnregisterEvent(eventName) -> registered`
- Statut : **verifie en jeu : present**
- Arguments : eventName: cstring
- Retours : registered: bool
- Restrictions : AddsForbiddenAspects, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

## Types

### `CreateRegionParams` (Structure)
- Champs : name: cstring?; drawLayer: DrawLayer?; templateName: cstring?; subLevel: number?

### `FrameEventCallbackType` (CallbackType)

