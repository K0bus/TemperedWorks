---
title: API in-game - pieges et comportements surprenants
type: note
tags:
- blizzard-api
- in-game
- pieges
permalink: temperedworks/blizzard-api/pieges
---

# Pieges decouverts (tous issus de CHANGELOG.md, version entre parentheses)

- **Les tests hors jeu ne prouvent rien sur l'existence d'un appel** : l'API est simulee, les fausses frames avalent tout appel (CLAUDE.md). Seul `/tw selftest` -> `gen_api_list.py --import` fait foi.
- **Globals classiques retirees** : voir [[impossible-ou-non-expose]] ; un appel a `GetItemInfo` & co leve une erreur, pas nil. Toujours `C_*`, avec repli `(C_X and C_X.f) or f` seulement pour d'anciens clients.
- **`GetMerchantItemInfo` absent** -> erreur a chaque ouverture de marchand, aucun prix enregistre (1.68.2) ; `C_MerchantFrame.GetItemInfo` renvoie une table.
- **Lancement d'incantation non interruptible** : ce client renvoie l'**id du sort** ou retail renvoie le booleen "cannot be interrupted" ; un nombre est toujours vrai -> barre grise pour tous les sorts. Ne griser que sur un vrai booleen (1.85.1).
- **Boucles de comparaison sur secret values** : une erreur Lua en combat (1.84.1, 1.54.2 "Lua error in combat") ; proteger par `issecretvalue` ou `pcall` et garder la derniere valeur.
- **Barre de lancement du jeu** : plusieurs noms (`PlayerCastingBarFrame`, `CastingBarFrame`, `PlayerCastingBar`) ; le jeu remet l'alpha, il faut le reforcer (1.85.1).
- **Boutons d'aura** : enfants anonymes de `AuraContainer` de `BuffFrame`/`DebuffFrame`, pas de noms (1.113.0 ; champs `Icon/Border/Duration` non-teste).
- **Grimoire** : le client utilise `PlayerSpellsFrame` (style retail) (1.75.0).
- **Premier `Hide()` d'une fenetre custom** a ferme les sacs du jeu (sync) -> ne pas synchroniser au premier Hide (1.98.1).
- **Chat** : pas de rappel Haut/Bas des lignes envoyees (1.97.1) ; Alt+Haut/Bas reste celui du jeu.
- **Loot en groupe** : les anciens appels item/joueur n'existent plus ; lire `C_LootHistory.GetAllEncounterInfos` / `GetSortedDropsForEncounter` (1.28.0, champs `rollInfos`, `winner`, `allPassed`).
- **Existe mais sans signature** (`Legacy (undocumented global)` dans `wow_api_search`) : tester avant d'ecrire du code, signature inconnue.
