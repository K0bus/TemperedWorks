---
title: Bags - donnees pures, categories, recherche, tri
type: note
tags:
- bags
- donnees
permalink: temperedworks/bags/donnees-et-tri
---

# Donnees : scan, categories, recherche, disposition, tri (`Modules/Bags.lua`)

- **Conteneurs** : `Bags.BagIDs()`, `Bags.BankIDs()` (le premier sac de banque suit le sac de composants), `Bags.IsSpecial(c)` (sacs de famille non nulle - herbes, composants... - gardes a part dans la vue fusionnee), `Bags.BagName`. `Bags.Scan(ids)` -> liste de conteneurs `{ bag, size, items[slot], free, name, family }` ; chaque objet `{ bag, slot, link, itemID, count, quality, icon, locked, readable, noValue }` (via `C_Container.GetContainerItemInfo` ; famille via `GetContainerNumFreeSlots`).
- **Categories** (`Bags.CATEGORIES`, l'ordre = ordre des sections) : Quest (classes 12, 13), Weapons (2), Armor (4), Consumables (0), Trade goods (7, 5, 3, 9), Miscellaneous (tout le reste), Junk (qualite 0, toujours). `Bags.Category(e)`.
- **Quete** : `Bags.QuestKind(e, readonly)` -> `"starter"` (objet qui lance une quete : `GetContainerItemQuestInfo` avec `questID` non actif), `"quest"` ou nil ; repli classe 12 via `C_Item.GetItemInfoInstant`. Le drapeau starter exige le slot vivant.
- **Recherche** : `Bags.Match(e, texte)` - nom, **type** ou **sous-type** (langue du client), insensible a la casse.
- **Disposition** : `Bags.Layout(containers, mode)` -> sections `{ title, right, cells }` ; `merged` = une grille, `bags` = une section par sac, `category` = objets groupes + une cellule representant les emplacements libres. `Bags.Signature` / `Bags.Totals` servent a savoir si les tailles de sacs ont change (alors seulement une remise en page complete).
- **Tri propre** : `Bags.NextMove(containers)` (pur) renvoie le prochain deplacement `{src, dst}` ou nil si trie : d'abord fusion des **stacks partiels** (les derniers sur les premiers), puis ordre categorie, qualite (meilleure d'abord), nom, taille de stack. Chaque deplacement remplit un stack ou fixe une position : fini. `Bags.Sort()` utilise le tri **natif du jeu** s'il existe (asynchrone, rafale d'evenements : fin quand le calme revient, ou 8 s max), sinon le notre ; pendant le tri la vue affiche un loader (goblin) et les evenements de sacs sont mutes (`Bags.sorting`, `Bags.Quiet`), un seul redessin a la fin (`Bags.OnSort(false)`). **Le tri s'arrete en combat ou si vous etes mort.**
- Evenements (`M:On`) : `BAG_UPDATE_DELAYED`, `BAG_CONTAINER_UPDATE`, `ITEM_LOCK_CHANGED`, `PLAYER_MONEY`, `PLAYER_REGEN_ENABLED/DISABLED`, `BAG_NEW_ITEMS_UPDATED`, `BAG_UPDATE_COOLDOWN`, `PLAYER_TARGET_CHANGED`, `ZONE_CHANGED`... -> `run("refresh")`. Cle de perf (1.98.0) : evenements de cible/zone/quete ne reconstruisent plus la fenetre ; cooldowns/quetes/nouveaux objets repeignent ; un verrou repeint un seul slot ; un changement de sacs repeint sur place sauf changement de taille ou disposition par categorie.
Voir [[bags/index]], [[bags/fenetre]], [[blizzard-api/endpoints-verifies]] (`C_Container.*` presents).
