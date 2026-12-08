---
title: Ref API - C_NewItems
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `NewItems` (namespace `C_NewItems`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_NewItems.ClearAll()`
- Statut : **verifie en jeu : present**

### `C_NewItems.IsNewItem(containerIndex, slotIndex) -> isNew`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Retours : isNew: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NewItems.RemoveNewItem(containerIndex, slotIndex)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : containerIndex: BagIndex; slotIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

