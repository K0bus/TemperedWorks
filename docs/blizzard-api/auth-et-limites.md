---
title: API in-game - restrictions, secret values, fonctions protegees
type: note
tags:
- blizzard-api
- in-game
- secret-values
- taint
- protege
permalink: temperedworks/blizzard-api/auth-et-limites
---

# Limites imposees aux addons par le client Forever

Equivalent in-game de "auth et quotas". Statut de chaque point : **verifie-en-jeu** = observe par l'utilisateur dans le client (message d'erreur ou sortie de sonde), tel que consigne dans `TemperedWorks/CHANGELOG.md` (version indiquee). Je n'ai pas pu le rejouer.

## Secret values (verifie-en-jeu)
- Sante, puissance, absorbs, nom et classe de la cible sont des **secret values** : ne se comparent ni ne se calculent ; on les passe seulement a `SetValue`, `SetText`, `SetFormattedText`, `AbbreviateNumbers`, `UnitHealthPercent`. Lisibles : niveau, reaction, classification, mort, connecte, sante max (1.21.0, sonde `/tw selftest` section Unit frames).
- Temps de recharge en combat : erreur `attempt to compare local 'dur' (a secret number value...)` (1.84.1). Garder la derniere couleur ; le nombre est dessine par le jeu.
- Puissance max des nameplates : secret (1.54.1, `/tw plates` ligne `power:`).
- Auras d'autres unites en combat/instance : `Auras cannot be accessed when secret while tainted` (1.27.1). Contournement : reutiliser le `UnitFrame.AurasFrame` / `AuraContainer` du jeu au lieu de dessiner les icones.
- `issecretvalue` sur ce client : **non-teste** (1.54.x : "when missing, the old behaviour applies").
- Les signatures `wow_api_search forever` portent `secretArguments: AllowedWhenUntainted` (ex. `C_Item.GetItemInfo`) : existe-forever-mcp, sens exact **non-teste**.

## Fonctions protegees / combat (verifie-en-jeu)
- `C_AuctionHouse.StartCommoditiesPurchase` : protegee, `ADDON_ACTION_BLOCKED` si appelee depuis un evenement ; il faut un clic utilisateur (deux clics : devis puis confirmation) (1.95.4).
- Une frame peut etre protegee **implicitement** : `IsPendingProtected`/`IsProtected()` a verifier avant de la deplacer ou fermer en combat (1.71.4, `/tw keys`). Cacher le menu du jeu est interdit en combat.
- Un override binding sur une frame protegee ne peut pas etre modifie en combat (relache a la fin du combat) (1.71.3).
- Cacher les frames de sacs du jeu : par `SetParent` (fonctionne aussi en combat) plutot qu'alpha/scale (1.98.0). Rendu non retest.

## Frames Blizzard et metiers
- Fenetre Blizzard des metiers : **alpha 0, jamais `Hide()`** (cacher ferme le metier et perd les recettes) - regle du projet (CLAUDE.md).
- "Pass the keys on" (`SetPropagateKeyboardInput`) est **ignore** sur ce client pour la fenetre de metier (1.71.3) : ne pas capturer le clavier.

## Debit
- Recherche hotel des ventes : limitee (throttle) ; attendre l'evenement "pret" plutot que boucler ; timeout 2 s par objet sans reponse (1.95.1). Valeurs exactes de la limite serveur : **non-teste**.
- Rafale d'evenements item-info/sacs a l'ouverture de l'HV : regrouper (un rebuild toutes les 0,4 s) (1.92.2).
