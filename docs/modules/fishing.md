---
title: Module - Peche
type: note
tags:
- module
- peche
- qol
permalink: temperedworks/modules/fishing
---

# Module Peche (Fishing)

Livre en 1.178.0 (2026-12-14). `Data/Fishing.lua` (donnees + regles pures), `Modules/Fishing.lua` (coeur), parties
`Modules/FishingButton.lua` (`oneKey`) et `Modules/FishingMode.lua` (`fishMode`), vue `UI/FishingView.lua`.
Tests : `tests/test_fishing.lua` (regles pures), bloc "Fishing" a la fin de `tests/test_modules.lua` (evenements simules).

## Decisions
- [decision] Un module `Fishing` (categorie world) + parties, comme Navigation/Flight ; aucun evenement hors `mod:On`/`part:On`.
- [decision] Seuil de zone = competence "plus rien ne s'echappe" (table Classic warcraft.wiki "Fishing locations", regle ~5x niveau des monstres pour les zones refaites par Cataclysm) ; minimum = seuil - 95 (verifie sur Ashenvale 55/150, Dun Morogh 1/25). Chance entre les deux : lineaire, **estimation** affichee comme telle.
- [decision] Le seuil est **appris** : un poisson echappe a la competence X prouve seuil > X ; 20 lancers propres a partir d'une competence prouvent seuil <= cette competence (`FD.Learned`/`FD.Threshold`). Stocke par zone et par sous-zone (`db.learn[mapID] = { zone, sub[nom localise] }`, compte entier).
- [decision] Listes de poissons = prises **typiques** par tranche de seuil et type d'eau (douce/mer) + extras de zone ; ce qui a vraiment ete peche passe devant. Pas de taux Wowhead pour l'instant (phase 2 : lecteur de l'onglet Peche des pages `zone=` dans `extension/`).
- [decision] Mode peche = fondu **selectif** des elements que Visibility connait (`V.Targets`), jamais `Hide` ni `UIParent:SetAlpha` ; les fenetres ouvertes ne sont pas touchees. Visibility se met en pause pendant le mode (`M:Animate`) et gagne la condition "fishing".
- [decision] CVars (son, SoftTargetInteract*, autoLootDefault) sauvees dans `cdb.cvars` avant tout changement, restaurees a la sortie et au login suivant (crash).
- [decision] Bouton unique = bouton securise `TemperedWorksFishButton` (binding `CLICK TemperedWorksFishButton:LeftButton` dans Bindings.xml) ; PreClick hors combat choisit canne -> palourde/caisse -> leurre -> lancer. Pendant le canal, la touche est re-liee a `INTERACTTARGET` (override). Double clic droit : arme sur le **relachement** du 1er clic (pas apres un glisser de camera), BUTTON2 -> bouton pendant le delai.
- [decision] Jour/nuit : Nightfin (pic 0-6 h, rien 12-18 h) et Sunscale (pic 12-18 h, rien 0-6 h) en blocs de 6 h, heure serveur (`GetGameTime`) ; saison Bar d'ete (avr-sept) / Calmar d'hiver (oct-mars) approximative.
- [decision] Leurres (1.179.0) : boutons securises dans le panneau (macro `/use item:ID` + `/use 16`), tries utilisable puis bonus (`V.LureChoices`) ; attributs et Show/Hide **hors combat seulement**, et le panneau n'est plus montre/cache en combat (il porte des boutons securises). Alerte a 30 s et a la fin (`M:WatchLure`, mode peche seulement).
- [decision] Journal du pecheur (1.179.0) : `db.journal` (compte entier) = `items[id] = { n, first, last, firstMap, zones, best }`, `totals`, `records` ; rempli d'un coup depuis `db.learn` a sa creation (`FD.JournalBackfill`). Maitrise 10/50/100/250/500 ; records de vitesse seulement pour les sessions de 10 min ou plus ; jalons calcules (`FD.Milestones`), rien de stocke. Fenetre `UI/FishingJournal.lua` (4 onglets : prises, zones, records, jalons).
- [decision] Double clic droit **retire** (1.179.1, demande de l'utilisateur) : inoperant en jeu (arme sur `WorldFrame` OnMouseUp, que la vue souris du clic droit n'envoie pas). La peche passe uniquement par la touche des Raccourcis du jeu (`CLICK TemperedWorksFishButton:LeftButton`) ; le pied du panneau affiche la touche (`P.BoundKey`, `GetBindingText`) ou ou la lier.
- [decision] Prises (1.179.2) : rapporte en jeu "compteurs immobiles, pas de notif". Hypothese : butin auto / butin rapide (`Modules/LootFrame.lua`) videnent les emplacements avant notre `LOOT_OPENED`. Lecture a `LOOT_READY` puis `LOOT_OPENED`, et repli sur `CHAT_MSG_LOOT` (`CW.Loot.ParseItem`) dans les 6 s apres le bouchon, une seule prise par lancer (`M.outcome`). Diagnostic : `M.lastLoot` dans `/tw fish probe`.
- [decision] Barre d'incantation (1.179.2) : ligne fine sous le panneau, `UnitChannelInfo` (debut/fin en ms) lu en OnUpdate tant que la ligne est a l'eau ; prise affichee au-dessus du panneau (`V:CatchNote`), toast hors du mode.
- [decision] Son (1.179.3) : page dediee ; `M.SoundPlan(db)` (pur) -> CVars `Sound_*` (EnableAllSound, EnableSFX, Master optionnel, SFX, Music, Ambience, Dialog, EnableErrorSpeech, EnableSoundWhenGameIsInBG), sauvees dans `cdb.cvars`. Par defaut du premier lancer jusqu'a `M:Rest` (pause/combat/monture), meme sans le mode ; choix "mode peche seulement" -> rendu a `FM:Leave`.
- [decision] Stats de session (1.179.3) : Temps, Prises, Prises/h, Valeur, Or/h, Points gagnes ; le prochain point passe dans l'infobulle (retour utilisateur : 3e et 6e stats incomprises). Monnaie avec icones `Interface\MoneyFrame\UI-*Icon` (`M.Money`) : `GetCoinTextureString` semblait absent (le repli texte "0g 6s" s'affichait).
- [decision] Chat de peche (1.180.0) : retour utilisateur "on a la barre pour ecrire mais plus le chat". Le chat du jeu reste efface ; bloc `UI/FishingChat.lua` (HUD `fishingChat`, garde par `FM.Keeps` via `hud:fishing*`) alimente par les `CHAT_MSG_*` enregistres dans la partie FishingMode (`FM:On`), filtres par type, 30 lignes en memoire, fondu a `chatFade` s. Pas affiche si `keepChat`. 1.180.1 (capture utilisateur "pas propre") : plus de cadre (`panel = false`), barre 2 px couleur du canal + tag gris + nom (classe, sans royaume : coupe au premier espace ou tiret, l'auteur arrivait en "Nom Royaume") + message en couleur texte ; ligne de saisie `ChatFrameNEditBox` a alpha 0 hors focus pendant le mode.
- [decision] Points de competence (1.180.2) : retour "le compteur ne marche pas". Cause dans le code : comparaison avec `skillCache.rank`, cache vide par `CHAT_MSG_SKILL`/`CHANNEL_START`/inventaire juste avant la montee. `M:SyncSkill()` compare au `s.skillNow` de la session (evenements, +0,3 s apres le message, chaque seconde en peche). Animation au gain (`V:SkillUp`) : remplissage ease-out 0,9 s (`V.BarValue`, pilote en OnUpdate), lueur dorée ADD, reflet qui balaie la barre, "+1" qui monte ; textures blanches + animations du jeu, pas d'art.
- [decision] Jalons (1.181.0) : catalogue pur `FD.GOALS` (id, famille, objectif, valeur lue `v` ou `item`), valeurs dans `FD.GoalContext(j, skill)`, dates dans `j.goals[id]` (`FD.UpdateGoals`) ; premier passage au login (competence connue) = marquage silencieux (`j.goalsReady`). Titres/textes cote UI (`J.GoalTitle/GoalText`), cartes 3 par ligne dans une VirtualList.
- [decision] Armes (1.181.1) : retour utilisateur "en quittant le mode peche ca ne reequipe pas". Equipement gere dans le coeur (`M:SaveGear/RestoreGear/TrackWeapons`, plus dans la partie bouton) : armes memorisees tant que la main droite n'est pas une canne (canne prise a la main = sauvegarde), remise a `FM:Leave` et `M:Rest`, `M.GearAction` (pur : clear/keep/wait/equip) ; en combat `gearPending`, nouvel essai a `PLAYER_REGEN_ENABLED` ; verification 1 s apres l'essai.
- [decision] Cannes (1.181.2) : retour utilisateur "toujours pas" + "pas que la canne de base". Canne = `FD.POLES` ou type d'arme classe 2 / sous-classe 20 (`M.IsPoleItem`, `GetItemInfoInstant`) ; meilleure canne des sacs = bonus lu dans l'infobulle (`C_TooltipInfo.GetBagItem`, ligne contenant le nom du sort Peche + nombre, `M.BonusFromLines`), repli `FD.POLES` ; `M:EquipBestPole` appele a `FM:Enter` (option `poleOnEnter`) et par la touche.

## Non verifie en jeu (1.178.0)
- [non-teste] `IsFishingLoot`, `GetLootSourceInfo` sur un banc, `SetOverrideBinding(Click)`, `ClearOverrideBindings`, `GetBindingKey`, `EquipItemByName`, `GetInventoryItemID`, `WorldFrame` OnMouseUp, message d'echappement (`ERR_FISH_ESCAPED`/`FISH_ESCAPED`), CVars `SoftTargetInteract*`. `/tw fish probe` les liste en jeu.
- [non-teste] Ids d'objets de `FD.ITEMS` (de memoire Classic) : `/tw fish probe` liste ceux que le client ne connait pas.
- [non-teste] Rendu du panneau et du widget compact, epingles des bancs sur la carte.
- [non-teste] Boutons de leurre (macro securisee depuis un panneau HUD), `GameTooltip:SetItemByID`, rendu de la fenetre Journal du pecheur (1.179.0).

## Relations
- part_of [[axes/qol]]
- uses [[modules/visibility]]
- relates_to [[metiers/guides-de-metier]]
