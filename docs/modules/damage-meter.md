---
title: Module - Damage meter (Meter)
type: note
tags:
- module
- interface
- combat
- damage-meter
permalink: temperedworks/modules/damage-meter
---

# Module Damage meter (Meter)

Refonte 1.175.0. Quatre fichiers : `Modules/Meter.lua` (donnees, reglages des fenetres, evenements), `MeterWindow.lua` (fenetres), `MeterConfig.lua` (fenetre de reglages multi-fenetres), `MeterRecap.lua` (recap complet). Axe : [[axes/interface]].

## Source des donnees
- **Uniquement `C_DamageMeter`** (le compteur integre de Blizzard). Le journal de combat (`COMBAT_LOG_EVENT_UNFILTERED`) porte `HasRestrictions` sur ce client : pas de compteur maison, pas de metrique hors de `Enum.DamageMeterType` (DamageDone, Dps, HealingDone, Hps, Absorbs, Interrupts, Dispels, DamageTaken, AvoidableDamageTaken, Deaths, EnemyDamageTaken). Voir [[blizzard-api/reference/C_DamageMeter]].
- `GetCombatSession*` / `GetCombatSessionSource*` sont `SecretWhenInCombat` : en combat montants (et peut-etre noms, classe, isLocalPlayer) sont des secret values ([[blizzard-api/auth-et-limites]]). Regle du module : en combat, aucune comparaison/arithmetique/tri ; l'ordre de Blizzard est garde ; % et totaux calcules seulement si lisibles (`P.Plain`, `P.IsSecret`). Concatenation de textes potentiellement secrets via `P.Cat` / `P.Fmt` (pcall) : **non-teste** si le client autorise `..` sur un secret.
- Champs de `DeathRecapEventInfo` non documentes : lus defensivement (`spellId`/`spellName`/`amount`/`sourceName`/`currentHP`) - **non-teste**.

## Portees (scope)
- `current` (session Current), `overall` (Overall depuis la remise a zero), id numerique (combat de `GetAvailableCombatSessions`), `instance` : agregat **calcule par nous** hors combat (somme des sessions classees sous l'instance courante, cle `instanceID:difficulty`). En combat la derniere somme reste affichee (`stale`).
- Nouvelle instance : `autoResetInstance` = ask (toast cliquable) / always / never.

## Fenetres
- `db.windows` = liste de reglages (`P.WINDOW_DEFAULTS`), id stable, cadre HUD `meterw<id>` (mode Edition / `/tw hud`). Migration des anciens reglages `view/count/type1..3/rows/opacity` dans `P:InitWindows()`.
- Contexte `solo/party/raid` (`P.ContextFrom`) x visibilite (`always/combat/instance/hidden`) : `P.WindowVisible`. La fenetre selectionnee dans la config reste visible (`MeterConfig.Previewing`).
- Menus : `MenuUtil.CreateContextMenu` (radios, cases, sous-menus).

## Non possible / limites connues (dites a l'utilisateur)
- Surheal, menace, temps d'activite, uptime des buffs, tir ami, metriques personnalisees : absents de `C_DamageMeter`, journal de combat ferme.
- Tri, pourcentages, sommes d'instance, annonces chat, recap : apres le combat seulement.
- Historique : ce que le jeu garde (`GetAvailableCombatSessions`) ; rien n'est sauvegarde entre deux sessions de jeu (duree de retention du jeu **non-teste**).
- Tout le rendu : **non verifie en jeu** (1.175.0).

## Arrondi des nombres
- `P.Format(n, style, rate)` arrondit a l'entier toute valeur lisible. Une valeur secrete en combat ne peut pas etre arrondie par l'addon : pour les debits (`rate`, DPS/HPS, decimales), on passe par `C_StringUtil.RoundToNearestString` (SecretArguments=AllowedWhenTainted, non-teste avec une valeur secrete), donc entier sans abreviation (« 1234 » au lieu de « 1.2 K ») tant que le combat dure. `AbbreviateNumbers` ne coupe pas les decimales sous 1000 (constate en jeu, 2026-12-13 : « 33.027777777778 »).
