---
title: Module - UnitFrames
type: note
tags:
- module
- interface
- unit-frames
permalink: temperedworks/modules/unit-frames
---

# Module UnitFrames (+ RaidFrames)

`Modules/UnitFrames.lua` (1293 l.), `RaidFrames.lua` (380 l.). Cadres joueur et cible : boutons **securises** (clic = cible, clic droit = menu), portrait rond dans un anneau metal (dore pour elite, argent pour rare, dragon optionnel), badge de niveau, barres de vie/puissance, absorbs, marqueur de raid. Cadres de groupe (party1-4) et de raid compacts.

- Construit d'apres une sonde du client : sante, puissance, absorbs, nom et classe de la cible sont des **secret values** -> seulement passes a `SetValue`/`SetText`/`SetFormattedText`/`AbbreviateNumbers`/`UnitHealthPercent`, jamais compares ([[blizzard-api/auth-et-limites]]).
- Cadres securises : impossible de creer, deplacer ou redimensionner en combat -> travail differe a la fin du combat.
- Auras d'autres unites illisibles en combat/instance : reutiliser `AuraContainer` du jeu (`CW.AuraGroup`).
- Raid (1.163.0) : chaque bouton cree par l'en-tete securise recoit deux `CW.AuraGroup` (buffs / debuffs), non securises donc crees et deplaces meme en combat ; `SetUnit` suit l'attribut `unit` (OnAttributeChanged). Filtres : `HELPFUL|PLAYER`, `HELPFUL|RAID`, `HELPFUL`, `HARMFUL|RAID` (dissipables), `HARMFUL` ; `RAID` non-teste sur ce client.
- Druide (1.162.1) : barre de mana (`UnitPower("player", 0)`) sous la barre de ressource du cadre joueur en forme ; la plaque (non securisee) descend pour l'englober, le bouton securise garde sa taille.
- Reglages (1.164.0) : sous-pages Editeur (groupes Size/Portrait/Bars/Text, apercu epingle) / Indicateurs / Auras / Portee / Cadres du jeu. Apercu = `build(unit, parent)` en mode preview (Frame simple, pas securise, hors `U.frames`) + `layoutFrame` + `paintRing` partages avec les vrais cadres, rempli par `U.PaintSample` (valeurs d'exemple). Meme schema que `N.BuildEditor` des nameplates.
- Raid fusionne (1.165.0) : `RaidFrames.lua` est une partie (`U:Part("raid")`, `U.raidPart`) ; reglages sous `raid`+cle (`raidWidth`), `R.db` = vue avec les anciens noms ; `R:OnOption` ignore les cles non raid. Migration etape 11. Sous-page Cadres de raid avec son propre editeur (`extra = R.BuildEditor` ; Settings accepte une fonction par sous-page).
- 1.174.0 : auras des cadres de groupe (party1-4) = deux `CW.AuraGroup` a cote du cadre (`U.PartyAuraAnchor`, filtres partages `U.BUFF_FILTER`/`U.DEBUFF_FILTER`). Raid : `registerForClicks="AnyUp"` dans `UI/RaidTemplate.xml` (sans lui un Button n'a que le clic gauche -> raccourcis souris du jeu bloques sur clic gauche ; attribut XML car le jeu cree ces boutons aussi en combat). Taille « petit groupe » (`R.IsSmall`, `R.Dims`, bascule hors combat sur GROUP_ROSTER_UPDATE ; boutons redimensionnes AVANT les attributs des en-tetes, qui se dimensionnent d'apres le premier bouton). Portee commune `U.OutOfRange` (autre zone/carte = hors portee) pour groupe et raid. Non verifie en jeu.
- 1.177.0 : en raid, un `SecureGroupHeader` avec `showParty` affiche encore le sous-groupe du joueur (`IsInGroup()` vrai en raid) -> l'en-tete `party` se superposait a la colonne du groupe (noms doubles). Correctif : `RegisterStateDriver(party, "visibility", "[group:raid] hide; [group:party] show; hide")` (bascule aussi en combat), desenregistre au Teardown. Tri par role (`raidSortRole`, defaut vrai) : `groupBy = "ASSIGNEDROLE"`, `groupingOrder = "TANK,HEALER,DAMAGER,NONE"` sur tous les en-tetes ; `R.RoleOrder` (pur) pour l'apercu. `ASSIGNEDROLE` verifie en jeu (1.177.0), plus de bloc groupe en double en raid (verifie).
- 1.182.0 : auras du raid figees -> cause (source Blizzard `Blizzard_AuraContainer.lua`, branche forever) : le conteneur ne s'abonne qu'a `UNIT_AURA` du jeton et `SetUnit` avec le meme jeton ne fait rien ; un remaniement (meme `raid5`, autre joueur) ou des mises a jour manquees (membre loin, deconnecte) laissent un cache perime. Correctif : `CW.AuraGroupRefresh` (`c:UpdateAllAuras()`, methode publique) sur changement d'attribut unit, `GROUP_ROSTER_UPDATE`, `UNIT_CONNECTION`, fin de combat, retour a portee (`b.twFar`) et balayage 4 boutons / 0,5 s. Totems / auras de groupe (`raidTotems`, `raidGroupAuras` : show / stack / hide) : `excludeSpellIDs` sur le groupe "g" + second groupe "pile" (`CW.AuraGroupAdd`, `layoutIndex = 2`, `includeSpellIDs`, `elementSpacing` negatif = icones superposees). Ids `R.TOTEM_IDS` / `R.GROUP_AURA_IDS` de memoire ; sonde `/tw uf raidauras`. Non verifie en jeu.
- Raccourcis souris : `SecureUnitButton_OnClick` (FrameXML forever) appelle `C_ClickBindings.GetBindingType(button, modifiers)` puis `ExecuteBinding` ; il ne voit que les boutons enregistres via RegisterForClicks.
- Sondes : `/tw uf`, `/tw uf auras`, `/tw uf container`, `/tw selftest` section Unit frames.
- Axe : [[axes/interface]].
