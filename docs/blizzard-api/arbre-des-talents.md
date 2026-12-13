---
title: API - Arbre des talents (Forever / Camelot)
type: note
tags:
- blizzard-api
- talents
permalink: temperedworks/blizzard-api/arbre-des-talents
---

# Arbre des talents sur Forever

Lu dans Gethe/wow-ui-source, branche `forever` (Interface/AddOns/Blizzard_PlayerSpells, Blizzard_SharedTalentUI) : **non-teste** en jeu sauf mention.

- Forever = type de jeu `camelot` : fichiers `[Game]` = `Camelot/...`. Arbre moderne C_Traits (pas `GetTalentInfo` classique ; `GetUnspentTalentPoints` et `GetActiveTalentGroup` sont **absents en jeu**, verifie, voir [[blizzard-api/impossible-ou-non-expose]]).
- `PlayerSpellsFrame` (load-on-demand `Blizzard_PlayerSpells`) a `.TalentsFrame` (ClassTalentsFrameTemplate, 1212x681), `.SpellBookFrame`, `.SpecFrame`.
- `TalentFrameBaseMixin` : `EnumerateAllTalentButtons()`, `GetTalentButtonByNodeID(nodeID)`, `GetConfigID()`, `GetTalentTreeID()`, `UpdateAllButtons()`, `OnTraitConfigUpdated(configID)`. Boutons en pool (reutilises pour d'autres noeuds) : `button:GetNodeID()`, `button:GetNodeInfo()`. Clic : `TalentButtonSpendMixin:OnClick` declenche `EventRegistry "TalentButton.OnClick"`.
- Camelot : plusieurs groupes affiches ensemble (`TraitNodeInfo.groupIDs`, en-tetes via `C_Traits.GetGroupDisplayInfoByTreeID`).
- `TraitNodeInfo.ranksPurchased` inclut les achats en attente (non commits) ; `activeEntry.entryID` = choix actif d'un noeud a choix.
- Utilise par [[modules/talent-routes]].

## Double spe (sonde `/tw spec`, chaman frFR, 2026-12-13) - verifie
- `GetNumSpecGroups()` **present**, renvoie 2 (double spe apprise) ; `C_SpecializationInfo.GetActiveSpecGroup(false, false)` renvoie le groupe actif (2 ce jour-la).
- `GetPrimaryTalentTree` **absent**.
- `C_SpecializationInfo.GetNumSpecializationsForClassID(7)` = **1** : une seule "specialisation" par classe. `GetSpecialization(false, false, g)` = 1 pour les deux groupes, `GetSpecializationInfo(1, ...)` = id 1489, nom "Chaman", role "DAMAGER", stat 4 (intelligence) : **inutilisable pour distinguer les spes**.
- `GetCombatConfigIDForSpecGroup(g)` : une config par groupe (596102 et 12659054 ; celle du groupe actif = `C_ClassTalents.GetActiveConfigID()`).
- Detection retenue (Specs.lua) : points par sous-arbre = somme des `ranksPurchased` des noeuds par `groupIDs`, sous-arbres lus par `C_Traits.GetGroupDisplayInfoByTreeID(treeID)` (`skillLineID`, `orderIndex`, `displayName`). **Verifie en jeu (1.171.1, 2e sonde)** : marche aussi pour la config du groupe **inactif** ; chaman : "Combat élémentaire" skill 375 order 0 group 11326, "Amélioration" skill 373 order 1 group 11363, "Restauration" skill 374 order 2 group 11362 (`orderIndex` commence a 0) ; totaux 51 points par groupe au niveau 60.
- `IsInInstance()` en donjon : 2e retour "party" (verifie).
