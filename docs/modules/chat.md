---
title: Module - Chat
type: note
tags:
- module
- interface
permalink: temperedworks/modules/chat
---

# Module Chat

`Modules/Chat.lua` (950 l.). Chat plus calme : boutons Blizzard masques, onglets et fond qui apparaissent au survol, boite de saisie plate et non "collante", tags de canaux courts, noms en couleur de classe, horodatage, adresses web cliquables (fenetre de copie), spam supprime, mots-cles qui alertent, dernieres lignes de chaque fenetre restaurees (grisees) apres `/reload` ou connexion.
- Ce qui est rendu transparent est force a **alpha 0, jamais `Hide()`** (Blizzard le re-affiche) et remis a la desactivation ; les hooks restent mais testent `M.enabled`.
- **Rappel Haut/Bas recode en Lua** : le client ne rappelle pas les lignes envoyees ; la boite parcourt sa propre liste (commandes securisees exclues ; Alt+Haut/Bas reste celui du jeu) - voir [[blizzard-api/pieges]] (v1.97.1).
- Axe : [[axes/interface]].
