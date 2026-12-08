---
title: Guide de metier - audit du module et idees
type: note
tags:
- metiers
- guide
- audit
permalink: temperedworks/metiers/guide-audit-et-idees
---

# Guide de metier : audit (2026-12-08, apres 1.148.0) et idees

Fichiers : `Craft/ProfGuide.lua` (logique pure : `Build`, `Action`, `OnWay`, `Closest`, `Describe`), `Modules/ProfGuide.lua` (carte HUD, clic, evenements), `Craft/Sources.lua` (PNJ, Questie), `Craft/Travel.lua` (Shortest Path Forever), `Craft/Learning.lua` (lignes d'apprentissage de la route). Reference de comportement : l'assistant de Crafter's Journal (`Assistant.lua`).

## Ce que l'audit a trouve (corrige)
1. **Liste de PNJ trop courte** (cause des "PNJ trop loin") : `Data/ReagentSources.lua` ne garde que **4 vendeurs par camp** (`MAX_VENDORS_PER_SIDE = 4` dans `data-hub/hub/export.py`, tries par id) ; `S.QuestieItem` plafonne a 4 aussi (`QMAX`) ; `learnSource` coupait les instructeurs a 8. Un fil ou un patron vendu par 100 PNJ n'avait que 4 candidats arbitraires. Corrige en 1.148.0 : `S.Vendors(item)` lit **toute** la liste de Questie (jusqu'a 300, autre faction exclue, PNJ places seulement) et `M:Places` l'utilise pour les achats marchand ; la liste livree n'est plus qu'un repli sans Questie ; instructeurs jusqu'a 60.
2. **Choix du plus proche** : la distance ne comparait que la meme carte (pourcentage) et, sinon, l'ordre de la liste. Maintenant : yards sur la carte du monde (`S.Distances`, conversion de `Modules/Navigation.lua`) pour tout le continent, puis Shortest Path Forever sur les 5 plus proches, puis pourcentage sur la carte du joueur, puis l'ordre de la liste (`PG.Closest`, `Travel.Pick(places, pos, dist)`). Resultat memorise 5 s (`placeMemo`).
3. **Achats HV bloquants** : un achat HV arrive par courrier ; l'etape "Acheter" ne se terminait qu'une fois l'objet dans les sacs. Corrige : l'achat compte tout de suite ("en route", `PG.OnWay`, `M:OnPurchased` appele par l'onglet Liste d'achats a la reussite), jusqu'a ce que l'objet arrive (1 jour max) ; un craft sans materiaux dit "vos achats sont dans le courrier".
4. Pas de recolte, achats HV (1.147.0), icone de la cible, carte cliquable (1.147.0).

## Limites connues (non corrigees)
- ~~108 etapes : pas de regroupement~~ : fait en 1.149.0 (option *Mode d'achat* : par etape / par tranche / route entiere, `PG.Group`).
- Le guide est **calcule une fois** au lancement ; il ne se recalcule pas si les prix, la route ou les recettes apprises changent (il saute seulement ce qui est fait).
- ~~Pas de retrait en banque~~ : fait en 1.150.0 (pas `BANK`, `PG.BankPlan`, clic = sorties par clic droit) ; reste : pas de repere vers un banquier (pas de positions).
- Les vendeurs a **stock limite** (CJ : `lim`) ne sont pas distingues : "Acheter 438 fils" peut etre impossible chez un seul marchand.
- Aucun repere pour la **boite aux lettres** ni l'**hotel des ventes** (pas de positions en donnees ; le jeu n'a pas d'interaction scriptable).
- La liste livree (repli sans Questie) reste a 4 vendeurs par camp tant que le data-hub n'est pas relance avec un plafond plus haut.
- Les clics (achat marchand, instructeur, utiliser l'objet, macro) ne sont **pas vus en jeu**.

## Idees d'ajouts (par valeur / effort)
| Idee | Valeur | Effort | Reference CJ |
|---|---|---|---|
| ~~Regrouper les achats : mode par tranche / route entiere~~ | fait 1.149.0 | - | modes d'achat de l'assistant |
| ~~Etape "recuperer le courrier"~~ | fait 1.149.0 (pas `MAIL`, `Data/Mailboxes.lua`) ; ni prise automatique des pieces jointes (pas de `TakeInboxItem`), ni positions des HV | - | etape "Recoge el correo" |
| Aperçu des 3 prochaines etapes (infobulle du titre) et saut a une etape | moyenne | faible | pastille ◀ 7/15 ▶ |
| ~~Etape banque~~ | fait 1.150.0 | - | `TakeFromBank` |
| Avertissement d'or : cout de la tranche vs or disponible | moyenne | faible | - |
| Re-synchronisation : bouton "recalculer le guide" gardant la progression | moyenne | faible | l'assistant suit la ligne courante de la route |
| Alerte son/toast a la fin d'une etape, celebration | faible | faible | animation `done` |
| Vendeurs a stock limite signales (si Questie le sait) | moyenne | a verifier (donnee) | `lim` dans `Data/Sources` |
| Raccourci clavier "action du guide" (un clic equivalent depuis une touche) | moyenne | moyen (Bindings.xml + evenement materiel) | - |
| Fenetre "a fabriquer" a cote du metier avec l'etape en cours | moyenne | moyen | `CraftWindowUI` |
| Positions des hotels des ventes / boites aux lettres (donnees generees) | haute pour le guidage | moyen (data-hub, Questie `object`) | `Data/Mailboxes.lua` |
