---
title: Ref API - C_TooltipComparison
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TooltipComparison` (namespace `C_TooltipComparison`) : 3 fonctions, 1 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TooltipComparison.CompareItem(comparisonItem, tooltip, anchorFrame)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameTooltip)
- Arguments : comparisonItem: TooltipComparisonItem; tooltip: Tooltip; anchorFrame: SimpleFrame?
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `C_TooltipComparison.GetItemComparisonDelta(comparisonItem, equippedItem, pairedItem, addPairedStats) -> lines`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : comparisonItem: TooltipComparisonItem; equippedItem: TooltipComparisonItem; pairedItem: TooltipComparisonItem?; addPairedStats: bool?
- Retours : lines: table<string>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TooltipComparison.GetItemComparisonInfo(comparisonItem) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : comparisonItem: TooltipComparisonItem
- Retours : info: TooltipItemComparisonInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `TOOLTIP_SHOW_ITEM_COMPARISON`
- Arguments : comparisonItem: TooltipComparisonItem; tooltip: Tooltip; anchorFrame: SimpleFrame?
- Restrictions : CallbackEvent

## Types

### `TooltipComparisonMethod` (Enumeration)
- Valeurs : Single=0, WithBothHands=1, WithBagMainHandItem=2, WithBagOffHandItem=3

### `TooltipItemComparisonInfo` (Structure)
- Champs : method: TooltipComparisonMethod = Single; item: TooltipComparisonItem; additionalItems: table<TooltipComparisonItem>

