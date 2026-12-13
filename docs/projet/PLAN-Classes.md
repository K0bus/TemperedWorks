---
title: Kits de classe (CD, procs, ressources, animations) - plan
type: note
tags:
- projet
- interface
- combat
- classes
- plan
permalink: temperedworks/projet/plan-classes
---

> Statut : **livré en 1.176.0** (2026-12-13), phases 0 à 5 codées, **rien vérifié en jeu** : voir [[modules/class-kit]] (fichiers, choix, liste de tests). Écarts au plan : le code des points de combo / Maelström du cadre joueur n'a pas été extrait (le kit a sa propre rangée, même recette) ; pas de sceaux de classe (`sigil_*`), inutiles. Contraintes API : [[blizzard-api/auth-et-limites]], [[blizzard-api/pieges]].
> Modules repris : Tracker, Cooldowns, UnitFrames (combo / Maelström), BuffReminder/BuffData, CastBar, Specs, HUD, Toast, Theme.

# Kits de classe — plan

But : pour chaque classe, un affichage dédié des **temps de recharge**, des **procs**, des **ressources** et des **debuffs
sur la cible**, avec des animations nettes (apparition, prêt, consommé, urgence), tout en widgets HUD déplaçables,
skinnés par Theme (forge/acier), réglés par spécialisation (Specs).

## 0. Ce que le client permet (point de départ)

| Brique | Statut | Conséquence |
|---|---|---|
| `C_Spell.GetSpellCooldownDuration` + `Cooldown:SetCooldownFromDurationObject` | **vérifié présent**, déjà utilisé (Tracker) | Spirale + chiffres sans aucun calcul : sûr en combat |
| Méthodes de lecture du duration object (`GetRemainingDuration`, `IsActive`, `Evaluate*`) | **absentes** en jeu | Impossible de savoir « il reste < 3 s » depuis l'objet → horloge à nous (voir §3, A5) |
| Temps de recharge lus comme nombres en combat | **secret** (1.84.1) | Jamais comparer ; seuls `pcall` + dernière valeur connue |
| Auras du joueur en combat (`GetPlayerAuraBySpellID`) | **refusé** en combat (1.166.0) | Procs/buffs = `AuraContainer` + `AddAuraSlot(includeSpellIDs)` (**vérifié** avec l'Arme du Maelström) |
| `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW/HIDE`, `SPELL_ACTIVATION_OVERLAY_SHOW`, `C_SpellActivationOverlay.IsSpellOverlayed` | **présents** ; déclenchement en jeu par sort **non-testé** | Source idéale des procs « réactifs » (Fulgurance, Riposte, Exécution…) si le client les émet |
| `C_Spell.IsSpellUsable`, `C_Spell.GetSpellCharges` | présents ; secret en combat **non-testé** | Teinte « pas assez de ressource » à sonder |
| `C_CooldownViewer.*` (gestionnaire de recharges Blizzard) | **présent** ; disponibilité/contenu **non-testé** | Si dispo : listes de sorts par classe fournies par le jeu → moins de données à écrire |
| `GetTotemInfo`, `GetTotemDuration` (duration object) | **vérifiés présents** | Barre de totems chaman fiable |
| `StatusBar:SetTimerDuration` | **vérifié** (CastBar) | Barres de durée animées par le jeu |
| `AnimationGroup` / `Animation` (Alpha, Scale, Translation, Rotation) | présents (ApiScan) ; FlipBook **non scanné** | Toutes nos animations en AnimationGroup, aucun OnUpdate |
| `GetComboPoints` | non vérifié ; `UnitPower(…, 4)` déjà utilisé par UnitFrames | Reprendre le chemin existant |
| `CombatLogGetCurrentEventInfo` | **non vérifié** | Swing timer / auto-shot conditionnés à la sonde |

## 1. Architecture proposée

```
Data/ClassKits.lua      données pures : par classe → cooldowns, procs, debuffs cible, buffs perso, ressources, rappels
                         (filtrés par focus de spé via Specs), noms anglais + ids, frFR via L[]
UI/Anim.lua             catalogue d'animations partagé (CW.Anim.Play(frame, "popIn")), pools d'AnimationGroup,
                         réglage global d'intensité (off / sobre / normal / vif) + « réduire les mouvements »
UI/SpellIcon.lua        icône partagée (sortie de Tracker.newIcon) : cadre Theme, spirale, chiffres (Cooldowns),
                         halo, étincelle de bord, compteur, états prêt / recharge / inutilisable / hors portée
Modules/ClassKit.lua    module « Kit de classe » (catégorie combat) : instancie les widgets HUD ci-dessous
Modules/ClassAlerts.lua alertes plein écran (bords d'écran) + sons du jeu (SOUNDKIT, aucun fichier audio livré)
```

Widgets HUD (chacun déplaçable, `/tw hud`, échelle par coin) :
1. **Barre de recharges** — sorts majeurs de la classe/spé, tri par priorité, grise/assombrie en recharge, flash quand prêt.
2. **Grappe de procs** — 1 à 4 grandes icônes au centre-bas, n'apparaissent que pendant le proc (AuraContainer ou overlay).
3. **Barre de ressource de classe** — points de combo / charges (Maelström, Bouclier de foudre, Feu intérieur), tick d'énergie, règle des 5 s.
4. **Debuffs sur la cible** — mes DoT / malédictions / Fracasser armure avec piles (AuraContainer `HARMFUL|PLAYER` sur `target`).
5. **Totems** (chaman) — 4 emplacements Feu/Terre/Eau/Air avec durée.
6. **Barre de formes / postures / aspects / sceaux** — l'état actif mis en avant.
7. **Rappels de classe** — fusion avec BuffReminder (fragments d'âme, munitions, poisons, bonheur du familier…).

Reprises de l'existant :
- **Tracker** → devient la barre « Perso » du kit (mêmes entrées `b:`/`d:`), moteur commun SpellIcon ; migration des réglages.
- **Cooldowns** → fournit chiffres et couleurs aux SpellIcon.
- **UnitFrames combo / Maelström** → code des pastilles extrait dans la barre de ressource ; le cadre joueur garde son option (même code).
- **BuffReminder/BuffData** → les buffs perso de classe y restent, ClassKits y ajoute les rappels manquants.
- **Specs** → le focus de la spé active choisit le préréglage (ex. Guerrier Protection vs Fureur).
- **Theme** → couleur d'accent de classe (`/tw accent`) pour halos et bords ; tout l'art passe par `build_art.py`.

## 2. Catalogue d'animations

Références : halo de proc des boutons d'action Blizzard et overlays de bord d'écran (`SpellActivationOverlay`),
« finish effect » d'OmniCC (pulse / shine), animations de déclenchement de WeakAuras (grow, fade, shake, bounce),
TellMeWhen (alpha selon état), skins du Cooldown Manager retail (barres et icônes). **Aucune ressource copiée** :
comportements repris, textures générées par `build_art.py` (direction forge sombre + or).

| # | Nom | Quand | Description (durées indicatives) |
|---|---|---|---|
| A1 | **Pop-in** | proc / aura apparaît | échelle 0,6 → 1,08 → 1, alpha 0 → 1, 180 ms, lissage OUT |
| A2 | **Prêt** | fin de recharge | éclair additif blanc-or sur l'icône + échelle 1 → 1,15 → 1, 250 ms ; anneau d'onde (A13) optionnel |
| A3 | **Halo tournant** | proc actif sur une icône | anneau lumineux original + étincelle qui fait le tour (Rotation 360°, 1,2 s, boucle) |
| A4 | **Respiration** | proc / rappel en attente | halo alpha 0,45 ↔ 1, 1,2 s IN_OUT, boucle |
| A5 | **Urgence** | dernières 3 s d'un proc / buff | respiration ×2 plus rapide, halo vire au rouge ; horloge à nous démarrée à l'apparition (durée connue dans ClassKits), jamais lue du jeu |
| A6 | **Pile** | une pile / un point gagné | la pastille s'allume avec échelle 1 → 1,25 → 1 + lueur, 150 ms |
| A7 | **Finisseur prêt** | 5 points de combo / piles max | la rangée entière flashe puis respire tant que c'est plein |
| A8 | **Consommé** | proc utilisé / aura retirée | rétrécit à 0,7 en montant de 12 px, alpha → 0, 200 ms |
| A9 | **Secousse** | rappel manquant en combat, sort tenté sans ressource | translation ±3 px ×3, 240 ms |
| A10 | **Bord de spirale** | recharge en cours | `SetDrawEdge` + texture d'étincelle originale sur le bord de la spirale (`SetEdgeTexture`, à vérifier) |
| A11 | **Alerte de bord d'écran** | gros proc (Transe de l'ombre, Idée lumineuse…) | deux motifs latéraux propres à la classe : fondu + échelle 0,9 → 1, respiration, sortie en fondu |
| A12 | **Totem posé** | totem invoqué | chute de 20 px avec rebond + onde au sol |
| A13 | **Onde** | prêt / totem / finisseur | anneau échelle 0,5 → 2, alpha 1 → 0, 400 ms |
| A14 | **Glissement** | icône qui entre / sort d'une barre | les voisines glissent vers leur place (Translation 120 ms) au lieu de sauter |

Règles : AnimationGroup uniquement (pas d'OnUpdate permanent), animations interrompues proprement si l'état change,
intensité réglable, un seul halo actif par icône, rien qui bloque le clic sur le monde.
Galerie de démo : `/tw anim` joue chaque animation sur des icônes factices (hors combat) → captures faciles.

Art à générer (`build_art.py`, deux thèmes) : anneau de halo, étincelle, onde, pastille vide/pleine, cadre d'icône
de proc (plus épais), 9 motifs de bord d'écran (un par classe), 9 sceaux de classe (comme les glyphes de métiers).

## 3. Ce qu'on suit, par classe

Noms français indicatifs ; **ids et noms frFR à sonder en phase 0** (rien n'est vérifié). Les talents/runes absents
du personnage sont ignorés (sort hors grimoire = masqué).

### Guerrier
- Recharges : Charge / Interception, Frappe mortelle / Sanguinaire / Heurt de bouclier, Tourbillon, Imprudence /
  Mur protecteur / Représailles, Rage berserker, Rage sanguinaire, Souhait mortel, Provocation.
- Procs (overlay ou utilisable) : **Fulgurance** (après esquive), **Vengeance** (blocage/esquive/parade),
  **Exécution** (cible < 20 %), Enrager, Rafale (piles).
- Cible : Fracasser armure (5 piles, A6/A7), Cri démoralisant, Coup de tonnerre, Pourfendre.
- Ressource : posture active (barre de postures), Frappe héroïque/Enchaînement en file (`IsCurrentSpell`, à sonder).
- Rappel : Cri de guerre absent.

### Paladin
- Recharges : Jugement, Consécration, Marteau de la justice, Imposition des mains, Bouclier divin / Protection
  divine, Bénédiction de liberté, Bouclier sacré, Marteau de courroux.
- Procs : **Marteau de courroux** utilisable (cible < 20 %), Vengeance, Représailles (piles).
- Cible : Jugement actif (Croisé / Sagesse / Lumière) et sa durée.
- Ressource : **sceau actif** + aura active (barre de formes), charges de Bouclier sacré.
- Rappels : bénédiction, aura, sceau absents.

### Chasseur
- Recharges : Visée, Flèches multiples, Tir des arcanes, Tir rapide, Courroux bestial, Feindre la mort, pièges
  (recharge commune), Morsure de la mangouste / Contre-attaque.
- Procs : **Tirs rapides** (Aspect du faucon amélioré), Morsure de la mangouste après esquive.
- Cible : Marque du chasseur, Morsure de serpent / de vipère, Piqûre de scorpide.
- Ressource : **minuteur de Tir automatique** (barre de swing ; dépend du journal de combat → sonde).
- Rappels : aspect, **munitions** (seuil), **bonheur et vie du familier**.

### Voleur
- Recharges : Coup de pied, Suriner, Cécité, Disparition, Évasion, Sprint, Déluge de lames, Poussée d'adrénaline,
  Sang-froid, Préparation.
- Procs : **Riposte** (après parade).
- Ressource : **points de combo** (repris), **tick d'énergie** (2 s), **Débiter** en grosse barre de durée.
- Cible : Rupture, Exposer l'armure, Garrot, poisons (piles).
- Rappels : poisons sur les armes (déjà dans BuffReminder) + charges restantes.

### Prêtre
- Recharges : Mot de pouvoir : Bouclier (+ Âme affaiblie), Cri psychique, Oubli, Gardien de peur, Focalisation
  intérieure, Infusion de puissance, Nova sacrée, Mot de l'ombre : Douleur.
- Procs : Focalisation intérieure active (prochain sort gratuit), Esprit vampirique / Tisse-ombre (piles).
- Cible : Mot de l'ombre : Douleur, Étreinte vampirique, Tisse-ombre ×5.
- Ressource : charges de **Feu intérieur**, **règle des 5 s** (barre courte après un sort payant), Forme d'ombre.
- Rappels : Feu intérieur, Robustesse.

### Chaman
- Recharges : Horion (commun), Maîtrise élémentaire, Rapidité de la nature, Frappe-tempête, Réincarnation.
- Procs : **Arme du Maelström** (repris, 408505 vérifié), Idée lumineuse (Focalisation élémentaire), Rafale.
- Ressource : **4 totems** (A12, durée par duration object), charges de **Bouclier de foudre**.
- Rappels : arme enchantée (déjà là), bouclier absent, ankh.

### Mage
- Recharges : Évocation, Morsure du froid, Bloc de glace, Transfert, Contresort, Nova de givre, Cône de froid,
  Trait de feu, Combustion, Présence spirituelle, Pouvoir des arcanes, Barrière de glace.
- Procs : **Idée lumineuse** (Concentration des arcanes), Combustion (piles).
- Cible : Vulnérabilité au feu ×5 (Brûlure), Froid hivernal ×5, **Métamorphose** (durée, cible/focalisation).
- Rappels : armure, Intelligence des arcanes, **gemmes de mana**.

### Démoniste
- Recharges : Voile mortel, Hurlement de terreur, Ombreflamme, Conflagration, Pierre de soins / d'âme, sorts du
  démon (Verrou magique, Séduction).
- Procs : **Transe de l'ombre / Crépuscule** (Trait de l'ombre instantané) → alerte bord d'écran (A11).
- Cible : Corruption, Malédiction d'agonie, Immolation, Siphon de vie, malédictions (Éléments / Ombre / Funeste),
  Peur / Bannir (durée).
- Ressource : **fragments d'âme** (nombre, pastilles).
- Rappels : armure démoniaque, pierre de soins, démon absent.

### Druide
- Recharges : Innervation, Écorce, Renaissance, Rapidité de la nature, Fureur du tigre, Régénération frénétique,
  Sonner, Enrager, Charge farouche.
- Procs : **Idée lumineuse** (Augure de clarté).
- Cible : Lucioles, Griffure, Déchirure, Éclat lunaire, Essaim d'insectes.
- Ressource : **barre de formes**, points de combo et tick d'énergie en félin, mana en forme (déjà dans UnitFrames).
- Rappels : Marque du fauve, Épines.

## 4. Réglages

Page « Kit de classe » (sous-pages comme UnitFrames) : Éditeur avec aperçu épinglé (valeurs d'exemple, toutes les
animations rejouables), liste des éléments de la classe cochables et réordonnables, ajout d'un sort depuis le
grimoire, préréglage par spé (Specs), intensité des animations, sons on/off, alertes de bord d'écran on/off,
« masquer hors combat » (via Visibility). Toutes les chaînes via `L[]` + frFR.

## 5. Phases

| Phase | Contenu | Livrable vérifiable |
|---|---|---|
| **0. Sonde** | `/tw classprobe` : ids frFR des sorts de ClassKits, overlay émis ou non (Fulgurance, Exécution, Riposte…), `IsSpellUsable` / `GetSpellCharges` secrets en combat ?, `C_CooldownViewer.IsCooldownViewerAvailable` + catégories, `GetShapeshiftForm`, journal de combat, bonheur du familier, hook `OnShow` d'un slot AuraContainer, FlipBook, runes (`C_Engraving`) | sortie de sonde → `docs/blizzard-api/` |
| **1. Socle** | `UI/Anim.lua`, `UI/SpellIcon.lua`, art (halo, étincelle, onde, pastilles), Tracker migré, galerie `/tw anim` | captures de la galerie |
| **2. Kit v1** | ClassKits pour les 9 classes, barre de recharges, grappe de procs, debuffs cible | test en combat sur 1-2 classes jouées |
| **3. Ressources** | combo/charges extraits d'UnitFrames, tick d'énergie, règle des 5 s, totems, barre de formes, swing/auto-shot si la sonde le permet | |
| **4. Alertes** | bords d'écran par classe (A11), sons, rappels fusionnés avec BuffReminder | |
| **5. Finition** | éditeur avec aperçu, préréglages par spé, doc module, README/CHANGELOG | |

## 6. Risques

- Procs réactifs : si le client n'émet pas les événements d'overlay, repli sur `IsSpellUsable` (peut être secret en
  combat → alors seulement via la teinte des boutons d'action du jeu).
- Urgence (A5) : basée sur notre horloge → approximative si le proc est rafraîchi ; recalée à chaque `OnShow`.
- Swing timer : dépend de `CombatLogGetCurrentEventInfo` (non vérifié) ; sinon abandonné.
- Rendu : rien n'est vérifié tant que l'utilisateur n'a pas fait `/reload` + capture.
