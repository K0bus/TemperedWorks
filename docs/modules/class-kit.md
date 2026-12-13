---
title: Module - Kit de classe (ClassKit + ClassAlerts)
type: note
tags:
- module
- interface
- combat
- classes
permalink: temperedworks/modules/class-kit
---

# Kit de classe (1.176.0) — rien n'est verifie en jeu

Plan d'origine : [[projet/PLAN-Classes]]. Axe : [[axes/interface]]. Limites API : [[blizzard-api/auth-et-limites]], [[blizzard-api/pieges]].

## Fichiers
- `Data/ClassKits.lua` : donnees des 9 classes (cooldowns, reactive, procs, timers, target, pips, bars, states, forms, totems, reminders, edge). Un id (n'importe quel rang) + nom anglais par sort ; le client donne le nom localise (`C_Spell.GetSpellName`) et le grimoire ajoute tous les rangs du meme nom (`CW.BuffData.Book`). Ids de memoire (liste 1.12) : **non verifies sur Forever**. `K.Validate()` teste la forme des donnees.
- `UI/Anim.lua` (`CW.Anim`) : catalogue d'animations en AnimationGroup, etapes pures `Anim.Steps(nom, niveau)` testees hors jeu ; niveaux off / calm / normal / lively ; `Decorate` ajoute halo / orbit / flash / wave (art blanc teinte). Les echelles en sequence sont ecrites comme facteurs qui se multiplient (hypothese : les transformations des etapes finies restent appliquees jusqu'a la fin du groupe — **non-teste**).
- `UI/SpellIcon.lua` (`CW.SpellIcon`) : icone partagee (Tracker + kit). Recharge par `C_Spell.GetSpellCooldownDuration(id, true)` -> `SetCooldownFromDurationObject` ; "pret" = `OnCooldownDone` du cadre (aucune comparaison) ; teinte ressource/portee : booleens lisibles, sinon `C_CurveUtil.EvaluateColorFromBoolean` ; sorts reactifs : alpha par `EvaluateColorValueFromBoolean`.
- `Modules/ClassKit.lua` : 8 widgets HUD (`classCD`, `classProcs`, `classTarget`, `classTimers`, `classResource`, `classForms`, `classTotems`, `classReminders`), editeur par classe (case par entree, `db.off[CLASSE]["section:Nom"]`), sorts en plus (`db.custom`, syntaxe du Tracker), demo, galerie, sonde.
- `Modules/ClassAlerts.lua` : motifs de bord d'ecran (`Art/Class/edge_<CLASSE>`), alimentes par le kit (entrees `edge = true`) et par `SPELL_ACTIVATION_OVERLAY_SHOW/HIDE` ; option pour rendre transparent `SpellActivationOverlayFrame`.
- Art : `Art/Class/*.tga` (blanc, teinte au runtime), genere par `build_art.py` (`make_class_art`), apercu `Tools/art/class_preview.png`.

## Choix techniques
- Auras (procs, minuteurs, debuffs cible, etats, charges) : un `AuraContainer` par widget, un `AddAuraSlot` par entree avec `candidateFilters.includeSpellIDs` (recette verifiee en jeu pour l'Arme du Maelstrom, 1.166.1). Source Blizzard (`Blizzard_AuraContainerUtil.lua`) : le filtre par id est autorise pour les auras **utiles sur le joueur/groupe** et **nefastes sur une unite qu'on ne peut pas assister** (ennemi) ; sinon un slot `includeSpellIDs` rejette tout. Donc debuffs sur une cible amicale = rien (voulu).
- Animations des slots : `HookScript("OnShow"/"OnHide")` sur le cadre que le jeu nous donne (**non-teste** : le jeu montre-t-il les slots par Show/Hide ?). Sans ces appels : disposition fixe, pas d'animation d'apparition en combat. Compteur dans `/tw classprobe` ("hooks seen").
- Urgence : horloge a nous lancee a l'apparition (duree `dur` des donnees), car la duree restante peut etre secrete et les methodes de lecture du duration object sont absentes.
- Barre "plein" : StatusBar de plage max-1..max sur toute la rangee (s'allume seulement au dernier point), respiration en boucle permanente : marche aussi avec une valeur secrete.
- Minuteurs : `btn:SetDurationBar(bar)` sur le slot (nom vu dans un ticket d'addon 12.1, **non-teste**) ; repli : spirale + chiffres sur l'icone.
- Coup blanc : estimation sans journal de combat (voir [[blizzard-api/pieges]]) : `PLAYER_ENTER_COMBAT` lance la barre en boucle a `UnitAttackSpeed` tant que `PLAYER_LEAVE_COMBAT` n'est pas recu, recalee par les sorts "au prochain coup" (Frappe heroique, Enchainement, Attaque du raptor, Mutiler). Tir auto : `UNIT_SPELLCAST_SUCCEEDED` id 75 + `UnitRangedDamage`. Tick d'energie : hausse lisible de +15 ou plus. Regle des 5 s : `C_Spell.GetSpellPowerCost`, sinon tout sort en forme mana.
- Construction hors combat seulement (reporte a `PLAYER_REGEN_ENABLED`) ; un conteneur ne peut pas etre libere : desactive et cache quand la liste change.

## Ressource : quand elle s'affiche (1.176.3)
- Points d'aura (Maelstrom, Bouclier sacre) : rangee creee seulement si le sort est connu (grimoire, par nom : la rune porte le meme nom que le buff). Les rainures sont des textures du **slot 1** du conteneur, donc visibles seulement pendant le buff ; nos barres restent en alpha 0 comme ancres.
- Barres de minuteur : cachees jusqu'a `StartBar`, qui ne demarre qu'en combat (ou demo / edition). `CK.BarForFocus` : coup blanc pour melee/tank, regle des 5 s pour soigneur/lanceur, toutes si la spe est inconnue.

## Commandes
`/tw class demo` (exemples dans les widgets), `/tw anim` (galerie), `/tw classprobe` (rapport copie dans `TemperedWorksDB.classProbe`).

## A tester en jeu (1.176.0)
Preparation : `/reload`, `/tw errors` vide, `/tw selftest`, puis `/tw classprobe` hors combat **et** en combat (contre un mannequin), `/reload` et envoyer `TemperedWorksDB.classProbe` (WTF) ou la sortie du chat.
1. Galerie `/tw anim` : chaque carte joue son animation (apparition, pret, halo + etincelle qui tourne, urgence rouge, pile, rangee pleine, consomme, secousse, pose de totem, anneau, bord d'ecran). Capture.
2. `/tw class demo` + mode Edition : les widgets de ta classe apparaissent, se deplacent, gardent leur place apres `/reload`. Capture.
3. Barre de recharges : sorts connus seulement, spirale + chiffres, eclair a la fin d'une recharge, pas d'eclair sur le GCD ; bleu sans ressource, rouge hors portee (en combat aussi).
4. Procs (en combat) : un proc (Idee lumineuse, Transe de l'ombre, Rafale, Enrager...) apparait au centre avec halo, vire au rouge 3 s avant la fin, animation "consomme" quand il part. Sorts reactifs (Fulgurance, Vengeance, Execution, Riposte...) visibles seulement quand utilisables.
5. Debuffs sur la cible : vos debuffs s'affichent avec duree et piles (Fracasser armure x5), icone pale quand absent ; rien sur une cible amicale ; widget cache sans cible ennemie.
6. Minuteurs : barres de Debiter / Souhait mortel / Barriere de glace... se vident avec le temps (sinon spirale sur l'icone).
7. Ressource : points de combo (voleur, druide felin), charges Maelstrom / Bouclier sacre, fragments d'ame ; lueur quand plein. Barres : coup blanc (guerrier, voleur, paladin, chaman), tir automatique (chasseur, fin rouge), tick d'energie, regle des 5 s.
8. Formes et etats : postures/formes/auras, l'active allumee ; sceau / benediction / aspect / armure / bouclier / Cri de guerre / Feu interieur / Epines, icone pale quand absent.
9. Totems (chaman) : 4 emplacements colores, chute + anneau a la pose, temps restant.
10. Rappels : composants bas (Poudre eclipsante, Bougie sacree, Ankh, Poudre des arcanes, fragments...), munitions < 200, familier absent ou malheureux ; secousse au debut d'un combat.
11. Alertes de proc : motifs de classe des deux cotes pour un gros proc ; option "suivre les procs du jeu" (runes) ; option masquer l'alerte du jeu ; son.
12. Tracker : icones identiques, eclair a la fin d'une recharge.
13. Textes frFR : pas de debordement dans Reglages > Kit de classe (Editeur / Widgets) et Alertes de proc.
