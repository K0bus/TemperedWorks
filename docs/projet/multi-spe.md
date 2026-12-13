---
title: Multi-spe (mono, double, triple spe) - cadrage
type: note
tags:
- projet
- equipement
- talents
- multi-spe
permalink: temperedworks/projet/multi-spe
---

# Multi-spe - cadrage (2026-12-13)

L'addon a ete ecrit pour une seule spe. L'utilisateur passe en double spe : cadrage avant implementation.

## Decisions (utilisateur, 2026-12-13)
- Mecanique Forever = **double spe classique** (groupes de talents primaire / secondaire), pas des spes modernes nommees.
- Modele : **spe active + spes suivies**. L'addon suit le groupe actif ; les autres groupes declares sont aussi juges pour l'equipement.
- Piece utile seulement a une spe suivie : **jamais vendue** (Conseiller, tri), **fleche distincte** (sacs, quetes, butin, avec le nom de la spe), **recompense de quete comparee pour chaque spe**, **suggestion de banque** quand les sacs sont pleins.
- Changement de spe : **proposer, pas imposer** (toast + bouton, sets via `C_EquipmentSet`).

## Decisions, 2e tour (2026-12-13)
- L'addon vise **tous les joueurs** (mono, double spe, plusieurs echelles Pawn, stuff PvE et PvP). Cas de l'utilisateur : chaman Amelioration en solo, Restauration en donjon/raid.
- Spe = groupe de talents (2 sur Forever) **declare par le joueur**, avec **detection automatique** de base (pre-remplissage corrigeable).
- Echelles Pawn : **plusieurs par groupe, une principale** pour chaque contexte (PvE / PvP) : elle donne le gain affiche et le "Meilleur choix" ; les autres servent a proteger (une piece qui ameliore une echelle liee n'est jamais vendue).
- Contexte PvE / PvP : **automatique** (champ de bataille, arene, mode guerre = PvP) + bascule manuelle.
- Suivent la spe : route de talents, rappels de buffs (enchantements d'arme), preset de disposition (propose), condition "Spe / role" dans Visibility.
- Ordre : **lot 1 = sonde `/tw spec` + profils de spe (detection, declaration, echelles) + focus par personnage et par spe (migration) + protection a la vente** ; ensuite affichage (fleches, quetes, butin, banque), puis sets / routes / buffs / presets / visibilite.

## Etat du code au cadrage
- Aucun module ne lit la spe ni n'ecoute un evenement de changement de spe.
- `GearScore` : un seul `focus` (melee/caster/healer/tank/hunter) dans `Gear.db.focus`, **reglage de compte** (partage entre persos) ; "auto" = defaut de classe.
- `Gear.db.scaleRoles` : role par echelle Pawn (deja une association echelle -> role).
- `TalentRoutes` : route active par personnage (`cdb.active`), pas par groupe de talents.
- `BuffReminder` : `imbueMain`/`imbueOff` fixes (compte). `Tonic`, `Meter` (vue perso auto), `Visibility` (pas de condition spe/role), `Presets` (pas d'application auto) : rien de lie a la spe.
- API presentes en jeu (verifie : present) : `C_SpecializationInfo.GetActiveSpecGroup`, `GetSpecialization`, `GetSpecializationInfo`, `C_ClassTalents.GetActiveConfigID`, `C_EquipmentSet.*` (dont `AssignSpecToEquipmentSet`, `GetEquipmentSetForSpec`). `GetActiveTalentGroup` : absent. Valeurs retournees en double spe Forever : **non-teste** (sonde a faire).

Voir [[modules/gear]], [[modules/talent-routes]], [[advisor/equipement]].

## Lot 1 livre (1.171.0, 2026-12-13) - non verifie en jeu
- `Modules/Specs.lua` (module "Specs", `CW.Specs`, avant Gear dans le .toc) : profils par groupe dans `cdb.groups[i] = { name, focus, scales = set, main = { pve, pvp }, track }`, `cdb.context` (auto/pve/pvp). Detection : `C_SpecializationInfo.GetSpecialization(false, false, groupe)` puis `GetSpecializationInfo(idx, ..., groupe)` -> role + stat principale -> focus ; repli `S.TREE_FOCUS[classe][idx]` ; sinon defaut de classe. Nb de groupes : `GetNumSpecGroups` si present, sinon `GetCombatConfigIDForSpecGroup(2)` non nul.
- Evenements ecoutes : `ACTIVE_TALENT_GROUP_CHANGED`, `PLAYER_SPECIALIZATION_CHANGED`, `ACTIVE_PLAYER_SPECIALIZATION_CHANGED`, `PLAYER_TALENT_UPDATE`, + zone / `PLAYER_FLAGS_CHANGED` pour le contexte. Lequel se declenche sur Forever : **non-teste**.
- `S.Listen(fn)` : bus interne des consommateurs (Gear aujourd'hui ; routes, buffs, presets au lot 3).
- Gear : `G:Judge(groupe)` = { focus, weights, scales (nil = toutes), main } ; recalcule a chaque appel (un cache cassait la prise en compte immediate des reglages). `PawnDelta` ne garde que les echelles liees et prefere `main`. Sans Specs : focus de compte + `pawnScale` comme avant.
- Regle off-spe retenue : **le meilleur ensemble de l'autre spe dans les sacs** (`G.PickLoadout` : meilleure piece par emplacement, 2 pour anneaux/bijoux, si elle bat la piece portee jugee pour cette spe ; armes = une liste par main, tous types confondus). Rejete : "toute piece qui bat le porte pour l'autre spe" (garde presque tout, car une piece Amelio vaut ~0 pour un soigneur).
- Conseiller : `gear:KeepIDs()` (ameliorations + off-spe) + pieces de set d'equipement (`C_Container.GetContainerItemEquipmentSetInfo`) jamais vendues ; pas de vente proposee tant que Pawn ne sert pas de valeurs (`G:Ready()`).
- Migration : l'ancien `Gear.db.focus` (compte) est copie une fois dans le groupe actif de chaque perso (`cdb.focusMigrated`).
- A faire en jeu : `/tw spec` dans chaque groupe (sortie a recopier ici), capture de Reglages > Specialisations > Groupes de talents (frFR).

## Correction 1.171.1 (2026-12-13)
- Sonde : une seule specialisation par classe sur Forever ("Chaman", caster) pour les deux groupes -> detection par **points par arbre** dans la config de chaque groupe (voir [[blizzard-api/arbre-des-talents]]). La specialisation du jeu ne sert que si la classe en a plusieurs.
- Bug corrige : `IsInInstance and IsInInstance()` ne gardait que le 1er retour -> le contexte JcJ auto ne voyait jamais les champs de bataille.
- Effet de la migration chez l'utilisateur : le groupe 2 (actif au 1er chargement) a recu l'orientation "melee" de l'ancien reglage de compte ; a remettre en Automatique si ce groupe est Restauration.
- 2e sonde (1.171.1) : detection juste pour les deux groupes (groupe 1 Amelioration 26/17/8 -> melee, groupe 2 Restauration 34 -> soin). 1.171.2 : la copie de l'orientation de compte est **retiree** et annulee une fois (`cdb.focusUnmigrated`) : elle masquait la detection.
- 3e sonde (1.171.2, verifie en jeu) : groupe 2 repasse en "auto" -> soin detecte ; groupe 1 melee. Restent a verifier : toast au changement de groupe, page Reglages (frFR, Pawn), vente chez le marchand. Aucune echelle Pawn liee pour l instant chez l utilisateur.
- 1.171.3 : la suggestion Vendre de l'Advisor ne montrait pas sa liste (vente directe au clic) ; infobulle au survol = pieces vendues + pieces gardees pour l'autre spe. Retour utilisateur : la proposition d'equiper les pieces de la nouvelle spe marche en jeu.

## Lot 2 (1.172.0, non verifie en jeu)
- `G:OffSpecTables()` : par spe suivie non active, `keep` (pieces des sacs de sa meilleure tenue) et `bars[slot]` = la plus faible piece de cette tenue (porte + sacs). Cache vide a chaque `Rescan`/`ClearLoot`, cle = liste des groupes suivis ; pas mis en cache tant que Pawn ne repond pas.
- `G:OffSpecGain(link, slack)` : piece des sacs -> son entree `keep` ; autre piece (recompense, butin, banque) -> gain contre `bars`. Pourcentage avec Pawn, points sans.
- Fleche bleue `upgrade_off` (IsBagUpgrade = 3, jamais a la place d'une amelioration de la spe jouee), option Gear `offSpecArrow`.
- Infobulle "Pour <spe> +x%", recompenses de quete (si rien pour la spe jouee : meilleur choix = meilleur gain de l'autre spe), jets de butin (ligne d'info, le conseil reste celui de la spe jouee).
- Advisor : a la banque, "Ranger N pieces de l'autre spe" (`A.PickBank`, hors ensembles), `UseContainerItem` banque ouverte = depot (non-teste sur Forever).
- 1.172.1 : la suggestion banque (widget Advisor seul) n'etait pas trouvee par l'utilisateur -> bouton fleche bleue dans le pied de la fenetre des sacs chez le banquier (A:BankPlan / A:StoreOffSpec), liste aussi les pieces d'ensemble qui restent.
- 1.172.1 verifie en jeu par l'utilisateur : bouton banque OK.

## Lot 3 (1.173.0, non verifie en jeu)
- Profil de groupe (`cdb.groups[i]`) : `set` (id d'ensemble du gestionnaire), `preset` (nom de preset), `route` (id de route ; `false` = aucune choisie, `nil` = jamais reglee -> route du personnage `TalentRoutes.cdb.active`), `imbueMain`/`imbueOff` (chaman ; nil = reglage du module BuffReminder).
- Changement de groupe (`S:Check`, non silencieux) : toast "Spe : X" cliquable "equiper l'ensemble" si un ensemble est lie et pas deja porte (affiche meme si `notify` est coupe) ; 2e toast pour le preset (clic = `P.Apply`, puis /reload). Equiper en combat -> `S.pendingSet`, equipe a `PLAYER_REGEN_ENABLED`.
- Pas de `AssignSpecToEquipmentSet` : sur Forever les deux groupes ont la meme specialisation (index 1), l'API du jeu ne les distingue pas -> lien gere par l'addon.
- `TR.SetActive(id)` ecrit la route du groupe actif ; TalentRoutes et BuffReminder ecoutent `S.Listen`.
- Visibilite : conditions `specHealer`, `specTank`, `specDamage`, `talentGroup1`, `talentGroup2` (theme Personnage).
- 1.173.1 : rappel bouclier chaman = Bouclier d'eau en spe soin, foudre sinon (reglage par groupe `shield`) ; ids Bouclier d'eau 24398/33736/52127 non verifies sur Forever (`/tw buffs`).
- /tw buffs (1.173.1) : Bouclier d'eau known=false sous 24398/33736/52127 -> 1.173.2 cherche le sort par son nom dans le grimoire (`bookName`, `D.Book()`), et /tw buffs liste les boucliers du grimoire avec leur id.
- /tw buffs (1.173.2, verifie en jeu) : Bouclier d'eau = sort **408510** sur Forever (sort de rune, comme Saison de la Decouverte), nom frFR "Bouclier d’eau" avec apostrophe typographique U+2019 -> la recherche par nom echouait. 1.173.3 : id ajoute, apostrophes normalisees. Imprégnations vues dans le grimoire : Croque-roc 8017.., Givre 8033.., Furie-des-vents 8232.., Langue de feu 8024.. ; Bouclier de foudre 324..10432.
