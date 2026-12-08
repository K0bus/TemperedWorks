---
title: Ref API - C_DyeColor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DyeColorInfo` (namespace `C_DyeColor`) : 8 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DyeColor.GetAllDyeColorCategories() -> dyeColorCategoryIDs`
- Statut : **verifie en jeu : present**
- Retours : dyeColorCategoryIDs: table<number>

### `C_DyeColor.GetAllDyeColors(ownedColorsOnly) -> dyeColorIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : ownedColorsOnly: bool = False
- Retours : dyeColorIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.GetDyeColorCategoryInfo(dyeColorCategoryID) -> dyeColorCategoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : dyeColorCategoryID: number
- Retours : dyeColorCategoryInfo: DyeColorCategoryDisplayInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.GetDyeColorInfo(dyeColorID) -> dyeColorInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (HouseEditor, HousingTemplates, HousingModelPreview)
- Arguments : dyeColorID: number
- Retours : dyeColorInfo: DyeColorDisplayInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.GetDyeColorsForItem(itemLinkOrID) -> dyeColorIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : itemLinkOrID: ItemInfo
- Retours : dyeColorIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.GetDyeColorsForItemLocation(itemLocation) -> dyeColorIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Deprecated)
- Arguments : itemLocation: ItemLocation
- Retours : dyeColorIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.GetDyeColorsInCategory(dyeColorCategory, ownedColorsOnly) -> dyeColorIDs`
- Statut : **verifie en jeu : present**
- Arguments : dyeColorCategory: number; ownedColorsOnly: bool = False
- Retours : dyeColorIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DyeColor.IsDyeColorOwned(dyeColorID) -> isOwned`
- Statut : **verifie en jeu : present**
- Role : True if the player owns any of the consumable item used to apply the specified dye
- Arguments : dyeColorID: number
- Retours : isOwned: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `DYE_COLOR_CATEGORY_UPDATED`
- Arguments : dyeColorCategoryID: number

### `DYE_COLOR_UPDATED`
- Arguments : dyeColorID: number

