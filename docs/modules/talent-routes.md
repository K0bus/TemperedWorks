---
title: Module - Routes de talents
type: note
tags:
- module
- talents
- advisor
permalink: temperedworks/modules/talent-routes
---

# Module Routes de talents

`Modules/TalentRoutes.lua` (1.160.0). Commande : `/tw talents`. Categorie Reglages : Conseiller et guides (order 6).

- Profils (routes) = liste ordonnee de points `{ n = nodeID, e = entryID|nil }` ; comptes partages (`mod.db.profiles`, filtres par classe `UnitClass`), route active par personnage (`mod.cdb.active`).
- Se greffe sur l'arbre du jeu sans le remplacer : `PlayerSpellsFrame.TalentsFrame` (addon load-on-demand `Blizzard_PlayerSpells`, attendu par `EventUtil.ContinueOnAddOnLoaded`). Un calque enfant de chaque bouton de talent (`TalentsFrame:EnumerateAllTalentButtons()`, `button:GetNodeID()`).
- Guide : `TR.Pending(steps, rankOf)` ; rang = `C_Traits.GetNodeInfo(cfg, node).ranksPurchased` (depenses en attente incluses). Points dispo = somme `quantity` de `C_Traits.GetTreeCurrencyInfo(cfg, tree, false)`, repli `C_ClassTalents.HasUnspentTalentPoints`. N talents "maintenant" (or, pulsation, numero) + `ahead` suivants attenues ; hors route = teinte rouge.
- Edition : le calque capte les clics (gauche ajoute, droit retire, Maj = choix suivant). Rien n'est depense. "Depuis l'arbre" = points actuels tries par posY puis posX.
- Partage : `TWT1;CLASSE;node[.entry],...;Nom` (export/import via `CW.ReportView`).
- Statut : **non verifie en jeu** (structure lue dans Gethe/wow-ui-source branche forever, voir [[blizzard-api/arbre-des-talents]]). A verifier : place du calque sur les boutons, position du panneau (a droite de PlayerSpellsFrame), `GetTalentTreeID` non nil sur Forever.
- Voir [[axes/advisor]].
