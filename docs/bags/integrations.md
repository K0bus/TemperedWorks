---
title: Bags - integrations avec le reste de l'addon
type: note
tags:
- bags
- integrations
permalink: temperedworks/bags/integrations
---

# Integrations

- **`Modules/AuctionSellList.lua`** (onglet "A vendre" de l'hotel des ventes) : `CW.Bags.CATEGORIES` (titres et ordre des sections) et `CW.Bags.Category(m)`, `CW.Bags.BagIDs()` : memes categories et meme ordre que la fenetre de sacs ; la liste lit les sacs un conteneur par image derriere le loader. [[modules/auction-house]].
- **`UI/MaterialsPanel.lua`** : `CW.Bags.Holders(itemID)` -> "qui possede ce materiau" dans le panneau de materiaux des metiers. [[metiers/routes-et-calcul]].
- **`Modules/InfoBar.lua`** : bloc `bags` (clic = `ToggleAllBags`, donc notre fenetre via les hooks), option pour retirer la barre de sacs Blizzard ; `Modules/Comfort.lua` (vente des gris). [[modules/infobar]].
- **Doublons** : `/tw selftest` signale Bagnon et consorts quand ils font le meme travail que le module (section Duplicates, 1.82.0).
- Autres lecteurs de sacs avec leur propre scan : Advisor (`bagItems`, `freeSlots`), Gear, Tonic ([[advisor/module-advisor]], [[modules/gear]]).
Voir [[bags/index]].
