---
title: Bags - banque et cache multi-personnages
type: note
tags:
- bags
- banque
- cache
permalink: temperedworks/bags/banque-et-cache
---

# Banque et cache

- **Stockage** : `TemperedWorksDB.bankCache[cleDePersonnage] = { t, name, class, bank = { [bag] = { n = taille, [slot] = { lien, nb } } }, bags = meme forme }` (compte entier). Cle = `Bags.CharKey()`. Argent sauve par `Bags.SaveMoney()`.
- **Quand** : la banque est sauvee a l'**ouverture/fermeture/changement** (`BANKFRAME_OPENED/CLOSED`, `PLAYERBANKSLOTS_CHANGED`, option `cache`) - hors banque ouverte, les sacs de banque se lisent comme vides, donc on ne sauve que banque ouverte (`Bags.IsBankOpen`). Les sacs le sont a **chaque changement** (`BAG_UPDATE_DELAYED`, `Bags.SnapshotBags`).
- **Au comptoir** : vue Banque **vivante** (objets deplacables dans les deux sens). **Ailleurs** : banque consultable en lecture seule depuis n'importe ou (`/tw bank`), clic sur le nom pour changer de personnage, Maj + clic droit **oublie** un personnage (`Bags.Forget`). Les objets du cache (autres personnages, banque fermee) recoivent un bouton de recouvrement pour l'infobulle et les clics de lien (comme le "dummy" de Bagnon).
- **Recherche transverse** : `Bags.Find(texte)` (utilisee par `/tw bank <texte>` : "personnage: lien xN") et `Bags.Holders(itemID)` (autres personnages + quantite, tries) qui alimente aussi le panneau de materiaux des metiers ([[bags/integrations]]). `Bags.Worth(containers)` -> `{ junk, ah, vendor }` : valeur des gris chez le marchand, du reste en HV (Auctionator via `ShoppingList`, prix marchand si non cote) et chez le marchand.
- Limites : le cache est une donnee de compte (`TemperedWorksDB`), pas un reglage de preset.
Voir [[bags/index]].
