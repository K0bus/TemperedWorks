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
