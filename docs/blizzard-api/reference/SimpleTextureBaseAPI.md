---
title: Ref API - SimpleTextureBaseAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleTextureBaseAPI` (fonctions globales) : 52 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearRadialProgressBar()`
- Statut : **verifie en jeu : present**
- Role : Disable radial progress bar rendering and restore standard texture display.

### `ClearSVG()`
- Statut : **verifie en jeu : present**
- Restrictions : ChecksForbiddenAspects

### `ClearTextureSlice()`
- Statut : **verifie en jeu : present**
- Role : Disable shader based nineslice texture rendering. Since SetAtlas will automatically load slice data for the atlas from the DB, can be useful if you want to disable nineslice after setting an atlas.

### `ClearVertexOffsets()`
- Statut : **verifie en jeu : present**

### `GetAtlas() -> atlas`
- Statut : **verifie en jeu : present**
- Retours : atlas: textureAtlas

### `GetBlendMode() -> blendMode`
- Statut : **verifie en jeu : present**
- Retours : blendMode: BlendMode

### `GetDesaturation() -> desaturation`
- Statut : **verifie en jeu : present**
- Retours : desaturation: normalizedValue
- Restrictions : SecretReturnsForAspect

### `GetHorizTile() -> tiling`
- Statut : **verifie en jeu : present**
- Retours : tiling: bool

### `GetRadialProgressBarEndOffset() -> offset`
- Statut : **verifie en jeu : present**
- Role : Returns the end angle offset of the radial progress bar as a normalized value (0 to 1).
- Retours : offset: normalizedValue

### `GetRadialProgressBarFeather() -> feather`
- Statut : **verifie en jeu : present**
- Role : Returns the feather/blur amount applied to the radial progress bar edge.
- Retours : feather: normalizedValue

### `GetRadialProgressBarPercent() -> percent`
- Statut : **verifie en jeu : present**
- Role : Returns the fill percentage of the radial progress bar (0 to 1).
- Retours : percent: normalizedValue
- Restrictions : SecretReturnsForAspect

### `GetRadialProgressBarReverse() -> reverse`
- Statut : **verifie en jeu : present**
- Role : Returns whether the radial progress bar fills in reverse (counterclockwise) direction.
- Retours : reverse: bool

### `GetRadialProgressBarStartOffset() -> offset`
- Statut : **verifie en jeu : present**
- Role : Returns the start angle offset of the radial progress bar as a normalized value (0 to 1).
- Retours : offset: normalizedValue

### `GetRotation() -> radians, normalizedRotationPoint`
- Statut : **verifie en jeu : present**
- Retours : radians: number; normalizedRotationPoint: vector2
- Restrictions : ChecksForbiddenAspects, SecretReturnsForAspect

### `GetTexCoord() -> ulX, ulY, llX, llY, urX, urY, lrX, lrY`
- Statut : **verifie en jeu : present**
- Retours : ulX: number; ulY: number; llX: number; llY: number; urX: number; urY: number; lrX: number; lrY: number
- Restrictions : SecretReturnsForAspect

### `GetTexelSnappingBias() -> bias`
- Statut : **verifie en jeu : present**
- Retours : bias: normalizedValue

### `GetTexture() -> textureFile`
- Statut : **verifie en jeu : present**
- Retours : textureFile: cstring?

### `GetTextureFileID() -> textureFile`
- Statut : **verifie en jeu : present**
- Retours : textureFile: fileID

### `GetTextureFilePath() -> textureFile`
- Statut : **verifie en jeu : present**
- Retours : textureFile: cstring?

### `GetTextureSliceMargins() -> left, top, right, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: number; top: number; right: number; bottom: number
- Restrictions : MayReturnNothing

### `GetTextureSliceMode() -> sliceMode`
- Statut : **verifie en jeu : present**
- Retours : sliceMode: UITextureSliceMode
- Restrictions : MayReturnNothing

### `GetVertTile() -> tiling`
- Statut : **verifie en jeu : present**
- Retours : tiling: bool

### `GetVertexOffset(vertexIndex) -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Arguments : vertexIndex: luaIndex
- Retours : offsetX: uiUnit; offsetY: uiUnit
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `IsBlockingLoadRequested() -> blocking`
- Statut : **verifie en jeu : present**
- Retours : blocking: bool

### `IsDesaturated() -> desaturated`
- Statut : **verifie en jeu : present**
- Retours : desaturated: bool
- Restrictions : RequiresScriptObjectDesaturationAccess, SecretReturnsForAspect

### `IsSnappingToPixelGrid() -> snap`
- Statut : **verifie en jeu : present**
- Retours : snap: bool

### `ResetTexCoord()`
- Statut : **verifie en jeu : present**

### `SetAtlas(atlas, useAtlasSize, filterMode, resetTexCoords, wrapModeHorizontal, wrapModeVertical)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 15 appels (PerksProgram, EncounterJournal)
- Arguments : atlas: textureAtlas; useAtlasSize: bool = False; filterMode: FilterMode?; resetTexCoords: bool?; wrapModeHorizontal: cstring?; wrapModeVertical: cstring?
- Restrictions : SecretArguments=AllowedWhenTainted

### `SetBlendMode(blendMode)`
- Statut : **verifie en jeu : present**
- Arguments : blendMode: BlendMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetBlockingLoadsRequested(blocking)`
- Statut : **verifie en jeu : present**
- Arguments : blocking: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetColorTexture(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenTainted

### `SetDesaturated(desaturated)`
- Statut : **verifie en jeu : present**
- Arguments : desaturated: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetDesaturation(desaturation)`
- Statut : **verifie en jeu : present**
- Arguments : desaturation: normalizedValue
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetGradient(orientation, minColor, maxColor)`
- Statut : **verifie en jeu : present**
- Arguments : orientation: Orientation; minColor: colorRGBA; maxColor: colorRGBA
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHorizTile(tiling)`
- Statut : **verifie en jeu : present**
- Arguments : tiling: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMask(file)`
- Statut : **verifie en jeu : present**
- Arguments : file: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRadialProgressBarEndOffset(offset)`
- Statut : **verifie en jeu : present**
- Role : Sets the end angle offset of the radial progress bar as a normalized value (0 to 1).
- Arguments : offset: normalizedValue
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRadialProgressBarFeather(feather)`
- Statut : **verifie en jeu : present**
- Role : Sets the feather/blur amount applied to the radial progress bar edge (higher = more gradual falloff).
- Arguments : feather: normalizedValue
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRadialProgressBarPercent(percent)`
- Statut : **verifie en jeu : present**
- Role : Sets the fill percentage of the radial progress bar (0 to 1).
- Arguments : percent: normalizedValue
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetRadialProgressBarReverse(reverse)`
- Statut : **verifie en jeu : present**
- Role : Sets whether the radial progress bar fills in reverse (counterclockwise) direction.
- Arguments : reverse: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRadialProgressBarStartOffset(offset)`
- Statut : **verifie en jeu : present**
- Role : Sets the start angle offset of the radial progress bar as a normalized value (0 to 1), where 0 is at the bottom.
- Arguments : offset: normalizedValue
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRotation(radians, normalizedRotationPoint)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number; normalizedRotationPoint: vector2?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetSVG(svgAsset) -> success`
- Statut : **verifie en jeu : present**
- Arguments : svgAsset: FileAsset
- Retours : success: bool
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenTainted

### `SetSnapToPixelGrid(snap)`
- Statut : **verifie en jeu : present**
- Arguments : snap: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpriteSheetCell(cell, numRows, numColumns, cellWidth, cellHeight)`
- Statut : **verifie en jeu : present**
- Arguments : cell: luaIndex; numRows: number; numColumns: number; cellWidth: number?; cellHeight: number?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetTexCoord(left, right, bottom, top)`
- Statut : **verifie en jeu : present**
- Arguments : left: number; right: number; bottom: number; top: number
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetTexelSnappingBias(bias)`
- Statut : **verifie en jeu : present**
- Arguments : bias: normalizedValue
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTexture(textureAsset, wrapModeHorizontal, wrapModeVertical, filterMode) -> success`
- Statut : **verifie en jeu : present**
- Arguments : textureAsset: cstring?; wrapModeHorizontal: cstring?; wrapModeVertical: cstring?; filterMode: cstring?
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `SetTextureSliceMargins(left, top, right, bottom)`
- Statut : **verifie en jeu : present**
- Role : Enables nineslice texture rendering using the specified pixel margins. Preferred over legacy nineslice approach that uses 9 separate textures.
- Arguments : left: number; top: number; right: number; bottom: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextureSliceMode(sliceMode)`
- Statut : **verifie en jeu : present**
- Role : Controls whether the center and sides are Stretched or Tiled when using nineslice texture rendering. Defaults to Stretched.
- Arguments : sliceMode: UITextureSliceMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetVertTile(tiling)`
- Statut : **verifie en jeu : present**
- Arguments : tiling: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetVertexOffset(vertexIndex, offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : vertexIndex: luaIndex; offsetX: uiUnit; offsetY: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

