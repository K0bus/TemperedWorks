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
- **Carte du monde et taint** : l'interface manette de Forever accroche `CreateFrame` et reconstruit la liste de boutons de la carte dans le code de l'appelant quand le parent est la carte ouverte -> la carte est souillee. Contournement : creer la frame **sans parent**, la placer sous le canevas apres coup, aucun Button ni script souris (`UI/NavMap.lua`, 1.97.0) - voir [[navigation/carte-et-minimap]]. Origine : commentaire du code ; non verifie en jeu.
- **Noeuds de vol** : `C_TaxiMap.GetTaxiNodesForMap(1414|1415)` repond sans fenetre de vol (sonde build 16001) mais `isUndiscovered` y vaut `false` partout (non fiable) ; `GetAllTaxiNodes` ne marche que fenetre de vol ouverte et ne liste que les noeuds decouverts - voir [[projet/PLAN-Navigation]].
- **Curseur de vente chez un marchand** : le global `ShowContainerSellCursor` est absent ; `C_Container.ShowContainerSellCursor` existe (present dans `api_reference.txt`) et n'est pas protegee : on l'appelle depuis l'infobulle du slot, sans reprendre l'OnUpdate Blizzard (1.133.1) - voir [[bags/fenetre]].

## Trousseau de cles = conteneur -1 (scan en jeu, build 1.60.1)
- `Enum.BagIndex.Keyring = -1` (verifie : scan `/tw apiscan`), `BANK_CONTAINER` et `KEYRING_CONTAINER` **absents**, `HasKey`, `GetKeyRingSize`, `PutKeyInKeyRing`, `C_ActionBar.ShouldShowKeyring` **presents**. Donc `BANK_CONTAINER or -1` vise le trousseau, pas la banque (corrige dans `Bags.BankIDs`, 1.157.0). **Verifie en jeu (capture 2026-12-09)** : `C_Container.GetContainerItemInfo(-1, slot)` lit les cles, taille 32 (via `GetContainerNumSlots(-1)` ou le repli `GetKeyRingSize()`, on ne sait pas lequel), `HasKey()` vaut vrai.
- **AuraContainer, sens de remplissage** : les icones partent du coin haut-gauche par defaut. `SetFlowLayoutAnchorPoint(point)`, `SetFlowLayoutGrowthDirection(x, y)` (1/-1), `SetFlowLayoutMaximumLineSize(px)`, `SetFlowLayoutAxis`, `SetFlowLayoutPadding` : vus dans oUF (elements/auras.lua) ; non-teste sur ce client (1.165.2, cadres de raid, chaque appel en pcall).
- **Auras du joueur en combat** : `GetPlayerAuraBySpellID` (RequiresNonSecretAura) et les listes d'auras sont refusees a l'addon en combat (Arme du Maelstrom figee, 1.166.0, constate en jeu). Contournement : `AuraContainer` + `AddAuraSlot(key, "HELPFUL", { candidateFilters = { includeSpellIDs = { [id] = true } }, initializeFrame = fn })` + dans `initializeFrame` `btn:SetApplicationBar(bar, { minApplications, maxApplications })` (la barre doit etre enfant du bouton) : le jeu remplit la barre (source Blizzard_CustomAuraContainer.lua ; KstyleUI, Stackwatch). `minApplications` : depuis 12.1.5. **Verifie en jeu** sur Forever (1.166.1, 2026-12-10 : les points de l'Arme du Maelstrom s'allument en combat).
- **Arme du Maelstrom** : id du buff sur Forever = **408505** (verifie en jeu, `/tw uf combo`, 2026-12-10).
- **AuraContainer, filtre par id de sort** (source Blizzard `Blizzard_AuraContainerUtil.lua`, 12.x, lu le 2026-12-13 ; non-teste sur Forever) : `candidateFilters.includeSpellIDs` / `excludeSpellIDs` ne s'appliquent qu'aux auras **utiles** sur le joueur, le groupe ou leurs familiers, et aux auras **nefastes** sur une unite que le joueur ne peut pas assister (ennemi). Ailleurs (debuff sur un allie, buff sur un ennemi) un slot avec `includeSpellIDs` rejette tout. Autres filtres : `processedAuraType`, `include/excludeDispelTypes`, `canApplyAura`, `isBossAura`, `isFromPlayerOrPlayerPet`, `isStealable`, `maxDuration` (exclut aussi les auras permanentes), `nameplateShowAll`, `nameplateShowPersonal`. Utilise par le Kit de classe ([[modules/class-kit]]).
- **Journal de combat ferme** : `frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")` declenche `ADDON_ACTION_FORBIDDEN` ("fonction protegee UNKNOWN()") sur Forever. **Verifie en jeu** (2026-12-13, Kit de classe 1.176) : un `pcall` autour ne l'empeche pas (le rapport de blocage n'est pas une erreur Lua). Ne jamais enregistrer cet evenement ; minuteur de coup blanc estime via `PLAYER_ENTER_COMBAT`/`PLAYER_LEAVE_COMBAT` + `UnitAttackSpeed` (non-teste).
- **`IsShown()` secret sur les slots d'AuraContainer** (vu en jeu 1.176.0, 2026-12-13) : en combat, parcourir les enfants d'un widget qui contient des slots du conteneur d'auras du jeu et tester `child:IsShown()` -> "attempt to perform boolean test on a secret boolean value". Tout parcours generique d'enfants (survol de Visibility, diagnostics) doit faire `pcall` + `issecretvalue` et traiter "inconnu" comme cache.
- **Noms secrets hors combat** (`C_DamageMeter`, verifie en jeu 2026-12-13) : apres avoir quitte le groupe en donjon, les `name` des sources de session sont des chaines secretes alors que les montants restent lisibles. Comparer un nom (`<`, tri) leve "attempt to compare a secret string value". Ne jamais trier ni comparer un nom sans `issecretvalue` (Meter : `sortName`).

## Noms en cyrillique / CJK affiches en carres (1.177.0)
- `fs:SetFont(STANDARD_TEXT_FONT, ...)` sur un client frFR : un seul fichier (FRIZQT), aucun repli par alphabet -> noms russes en carres (vu en jeu, cadres de raid).
- `CreateFontFamily` (present) + `SetFontObject(famille)` avec un membre `russian` : **ne repliait pas** en jeu (toujours des carres ; cause exacte inconnue, sonde pcall non faite). Abandonne.
- Fichiers de police, sonde `fs:SetFont(fichier, 12, "")` sur client frFR (verifie) : `Fonts\FRIZQT___CYR.TTF` true, `Fonts\ARIALN.TTF` true, `Fonts\ARKai_T.ttf` true, `Fonts\2002.TTF` **false** (pas de police coreenne).
- Solution retenue : `Theme.SetName(fs, texte)` lit l'ecriture du nom (octets UTF-8 : D0-D3 = cyrillique, E3-E9 = CJK, `Theme.NameScript`) et passe la chaine sur FRIZQT___CYR / ARKai_T ; nom secret (`issecretvalue`) = police inchangee. Toute ecriture de nom d'unite passe par `Theme.SetName` (raid, cadres d'unite, barres d'info) ; `Theme.SetNameFont` garde la police latine choisie. **Verifie en jeu** (cadres de raid, nom russe lisible). Tri par role `groupBy = "ASSIGNEDROLE"` aussi verifie (tanks, soigneur, degats).
