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
- Bouton "Prendre le prochain point" (1.161.0) : `C_Traits.PurchaseRank(cfg, node)`, ou `C_Traits.SetSelection(cfg, node, entry)` pour un talent a choix sans rang ; appele directement (comme `TalentFrameBaseMixin:AttemptConfigOperation`), jamais via les methodes de la fenetre (eviter de tainter son etat). Le point est seulement mis en attente : le joueur clique "Appliquer changements". Refuse si configuration de depart active (`C_ClassTalents.GetStarterBuildActive`), Blizzard demande alors une confirmation qu'on ne reproduit pas. Maj+clic = tous les points dispo ; arret si le rang n'a pas augmente. Non verifie en jeu.
- Partage : `TWT1;CLASSE;node[.entry],...;Nom` (export/import via `CW.ReportView`).
- Statut : **verifie en jeu (1.160.0, frFR)** : panneau affiche a droite de PlayerSpellsFrame, route lue, badges numerotes places sur les boutons (coin haut-gauche). Non verifie : mode edition, import/export, teinte hors route, pulsation "maintenant" (capture prise a 0 point dispo).
- Voir [[axes/advisor]].
