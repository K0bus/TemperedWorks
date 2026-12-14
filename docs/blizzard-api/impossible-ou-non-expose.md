---
title: API in-game - absentes ou impossibles
type: note
tags:
- blizzard-api
- in-game
- absent
permalink: temperedworks/blizzard-api/impossible-ou-non-expose
---

# Ce qui n'existe pas dans le client Forever (verifie-en-jeu)

Source : lignes `absent` de `tests/fixtures/api_reference.txt` (76 noms, etat 2026-12-08). Le client a l'API **style retail** : les globals "classiques" ont ete retirees au profit des namespaces `C_*`.

## Global retiree -> remplacement present (meme nom de membre)
- `AbandonQuest` -> `C_QuestLog.AbandonQuest`
- `AddQuestWatch` -> `C_QuestLog.AddQuestWatch`
- `ConfirmSummon` -> `C_SummonInfo.ConfirmSummon`
- `ContainerIDToInventoryID` -> `C_Container.ContainerIDToInventoryID`
- `GetAddOnInfo` -> `C_AddOns.GetAddOnInfo`
- `GetAddOnMetadata` -> `C_AddOns.GetAddOnMetadata`
- `GetContainerItemInfo` -> `C_Container.GetContainerItemInfo`
- `GetContainerNumFreeSlots` -> `C_Container.GetContainerNumFreeSlots`
- `GetContainerNumSlots` -> `C_Container.GetContainerNumSlots`
- `GetItemCooldown` -> `C_Container.GetItemCooldown`
- `GetItemCount` -> `C_Item.GetItemCount`
- `GetItemInfo` -> `C_Item.GetItemInfo`
- `GetItemInfoInstant` -> `C_Item.GetItemInfoInstant`
- `GetItemSpell` -> `C_Item.GetItemSpell`
- `GetItemStats` -> `C_Item.GetItemStats`
- `GetNumAddOns` -> `C_AddOns.GetNumAddOns`
- `GetNumQuestLogEntries` -> `C_QuestLog.GetNumQuestLogEntries`
- `GetNumQuestWatches` -> `C_QuestLog.GetNumQuestWatches`
- `GetSpellCooldown` -> `C_Spell.GetSpellCooldown`
- `GetSpellDescription` -> `C_Spell.GetSpellDescription`
- `GetSpellLink` -> `C_Spell.GetSpellLink`
- `GetSpellTexture` -> `C_Spell.GetSpellTexture`
- `GetTradeSkillListLink` -> `C_TradeSkillUI.GetTradeSkillListLink`
- `InviteUnit` -> `C_PartyInfo.InviteUnit`
- `IsAddOnLoaded` -> `C_AddOns.IsAddOnLoaded`
- `IsItemInRange` -> `C_Item.IsItemInRange`
- `IsUsableItem` -> `C_Item.IsUsableItem`
- `ItemHasRange` -> `C_Item.ItemHasRange`
- `PickupSpell` -> `C_Spell.PickupSpell`
- `RemoveQuestWatch` -> `C_QuestLog.RemoveQuestWatch`
- `SetAbandonQuest` -> `C_QuestLog.SetAbandonQuest`
- `SetTracking` -> `C_Minimap.SetTracking`
- `ShowContainerSellCursor` -> `C_Container.ShowContainerSellCursor`
- `UseContainerItem` -> `C_Container.UseContainerItem`
- `EquipItemByName` -> `C_Item.EquipItemByName` (1.181.3, `/tw fish probe` : global MISSING ; equiper la canne et remettre les armes ne faisait rien)

## Absent, sans remplacement homonyme enregistre (remplacement = non-teste)
`AuctionFrame`, `BANK_CONTAINER`, `CHAT_TIMESTAMP_FORMAT`, `C_ClassTrainer`, `C_QuestLog.GetQuestLogSpecialItemInfo`, `C_QuestLog.IsQuestLogSpecialItemInRange`, `C_TradeSkillUI.SelectRecipe`, `Details`, `GetActiveTalentGroup`, `GetCoinTextureString`, `GetFactionInfoByID`, `GetItemQualityColor`, `GetMerchantItemInfo`, `GetMinimapShape`, `GetMouseFocus`, `GetNumPartyMembers`, `GetNumRaidMembers`, `GetNumTrackingTypes`, `GetQuestIndexForWatch`, `GetQuestLogPushable`, `GetQuestLogSelection`, `GetQuestLogTitle`, `GetSpellInfo`, `GetTrackingInfo`, `GetUnspentTalentPoints`, `HasSoulstone`, `IsInsideQuestBlob`, `IsUsableSpell`, `MAX_WATCHABLE_QUESTS`, `MICRO_BUTTONS`, `MouseIsOver`, `NUM_BANKBAGSLOTS`, `NaowhForever`, `OffhandHasWeapon`, `QuestLogFrame`, `QuestLog_OpenToQuest`, `QuestLog_SetSelection`, `QuestPOIGetIconInfo`, `SelectQuestLogEntry`, `UnitAura`, `UnitBuff`, `UnitCharacterPoints`

Parmi eux, des integrations optionnelles (addons tiers `Details`, `NaowhForever`) : absence normale, pas une API Blizzard.

## Cas notables
- `GetMerchantItemInfo` : absent -> utiliser `C_MerchantFrame.GetItemInfo` (1.68.2 : l'appel levait une erreur a chaque ouverture de marchand, rien n'etait enregistre).
- `C_ClassTrainer`, `C_TradeSkillUI.SelectRecipe`, `C_QuestLog.GetQuestLogSpecialItemInfo`, `C_QuestLog.IsQuestLogSpecialItemInRange` : absents (la recherche `wow_api_search forever` pour "SelectRecipe" ne trouve pas `SelectRecipe` non plus, 2026-12-08). Remplacement : non-teste.
- `AuctionFrame`, `QuestLogFrame` absents ; `AuctionHouseFrame` present.
- Le client n'a pas de tables de journal des instances (CHANGELOG 1.37 : donnees via l'extension navigateur, pas le jeu).
- Le client ne rappelle pas les lignes envoyees sur Haut/Bas dans la boite de chat (1.97.1) : a recoder en Lua.

## Resolus par le scan du 2026-12-08 (`/tw apiscan`, 1.138.1)
- **`AbandonSkill`, `GetNumSkillLines`, `GetSkillLineInfo` (globales) : absentes.** Remplacements presents et documentes : `C_SkillInfo.AbandonSkill(skillLineID)`, `C_SkillInfo.GetNumSkillLines()`, `C_SkillInfo.GetSkillLineInfo(index)`, `C_SkillInfo.GetSkillLineInfoByID(ID)`. Pas de bug : le bouton x du Hub (`UI/HubView.lua`, `confirmAbandon`) ouvre deja la fenetre `UNLEARN_SKILL` de Blizzard quand `AbandonSkill` manque (**verifie en jeu**, CHANGELOG 1.69.1) ; son code appelle `C_SkillInfo.AbandonSkill(skillLine)` (Blizzard_StaticPopup_Game, GameDialogDefs). Seul le chemin de repli `abandonProfession` (utilise si cette popup est absente) n'essaie pas `C_SkillInfo` : sans effet tant que la popup existe. *(Une premiere version de cette note y voyait un bug : c'etait faux, corrige.)*
- Absentes avec leur remplacement present : `UnitDebuff` -> `C_UnitAuras.*` ; `GetWatchedFactionInfo` -> `C_Reputation.GetWatchedFactionData` ; `LoadAddOn` -> `C_AddOns.LoadAddOn` ; `GetItemSubClassInfo` -> `C_Item.GetItemSubClassInfo` ; `IsSpellInRange` -> `C_Spell.IsSpellInRange` ; `GetSpellBookItemName` -> `C_SpellBook.GetSpellBookItemName`.
- Absents aussi en version `C_*` : `C_QuestLog.IsQuestWatched`, `C_QuestLog.GetQuestLink`, `C_QuestLog.GetQuestLogRewardXP`, `C_AddOns.GetAddOnMemoryUsage`, `C_AddOns.UpdateAddOnMemoryUsage` (le code retombe sur les globales ; a re-verifier si un module ne marche pas).
