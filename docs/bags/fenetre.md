---
title: Bags - fenetre (BagsView)
type: note
tags:
- bags
- ui
permalink: temperedworks/bags/fenetre
---

# Fenetre de sacs (`Modules/BagsView.lua`)

- **Contenu** : barre d'outils (disposition, recherche), grille de slots, pied (argent, emplacements libres, rangee de sacs, banque, tri), rangee de **sacs a emplacements** pour remplacer un sac (deposer un sac sur un slot). Position partagee avec le registre de widgets (`CW.HUD.SavePosition`, Reglages > Layout).
- **Slots = `ContainerFrameItemButtonTemplate` du jeu** (comme Bagnon) : le code du jeu fait tous les clics (utiliser, vendre, ciblage de sort type Desenchantement, diviser, liens) et l'infobulle d'objet native (Maj = comparer). Clic droit : utiliser / equiper / vendre chez un marchand (1.98.3, enregistre gauche et droit lui-meme). Lueur "nouvel objet" (effacee au survol) et icone de camelote issues du template.
- **Curseur de vente** (1.133.1) : chez un marchand, le curseur piece revient via `ShowContainerSellCursor` (`C_Container.ShowContainerSellCursor` si present sinon le global ; non protegee, appelee depuis l'infobulle du slot, **sans OnUpdate Blizzard**). Le global `ShowContainerSellCursor` est *absent* de ce client : [[blizzard-api/impossible-ou-non-expose]].
- **Combat** : les slots sont crees **avant le combat** (`PLAYER_REGEN_DISABLED`) pour qu'aucun ne soit cree en lockdown ; la fenetre se deplace et s'ouvre librement en combat sauf si `IsProtected()` dit non - dans ce cas un rafraichissement en combat ne fait que repeindre et la disposition attend `PLAYER_REGEN_ENABLED` (`V.EndCombat`).
- **Sacs du jeu** : gardes ouverts mais invisibles (reparenting vers un parent cache, aussi en combat - ni alpha ni scale). Accroches `hooksecurefunc` sur `OpenAllBags`, `OpenBackpack`, `OpenBag`, `CloseAllBags`, `CloseBackpack`, `CloseBag` (ignore), `ToggleAllBags`, `ToggleBackpack`, `ToggleBag` : **hooke, jamais remplace** (B, boutons de sacs, marchands, banque ouvrent notre fenetre). `ToggleAllBags` peut appeler `OpenAllBags`/`CloseAllBags` : le premier hook d'une frame enregistre notre etat d'avant. `V.SyncBlizzard` ferme les sacs du jeu pour aligner leur etat sur le notre ; le **premier `Hide()`** (construction de la fenetre) ne doit pas synchroniser (sinon la 2e pression de B ne fait rien : 1.98.1, non verifie).
- Reglage `replace` : si desactive, la fenetre ne s'ouvre plus a la place du jeu.
Voir [[bags/index]], [[bags/banque-et-cache]], [[blizzard-api/pieges]].
