---
title: Advisor - guides de classe (Method)
type: note
tags:
- advisor
- guides
- classes
permalink: temperedworks/advisor/guides-de-classe
---

# Guides de classe (source : Method WoW Forever)

Donnees ecrites a la main d'apres https://www.method.gg/wow-forever/class-guides/<spec>-<classe>[/sous-page] (pages : `` (intro), `/rotation-and-playstyle`, `/bis-gear-and-stats`, `/enchants-and-consumables`, `/races-professions-and-other`). 28 specs, 9 classes. Un fichier par classe : `TemperedWorks/Data/ClassGuides/<CLASSE>.lua`. Prose en anglais (source) ; noms d'objets/sorts resolus par ID dans le client (localises).

## Schema
```lua
CW.ClassGuides = CW.ClassGuides or {}
CW.ClassGuides.SHAMAN = CW.ClassGuides.SHAMAN or {}
CW.ClassGuides.SHAMAN.ELEMENTAL = {
    role = "DPS",                      -- "DPS" | "TANK" | "HEAL"
    name = "Elemental",                -- English spec name as on Method
    url = "https://www.method.gg/wow-forever/class-guides/elemental-shaman",
    updated = "3rd Dec, 2026", patch = "1.60.1",   -- as printed on the rotation/bis pages (nil if absent)
    intro = "short paragraph",
    strengths = { "..." }, weaknesses = { "..." },
    stats = { { "Spell Hit", "17% spell hit is the biggest priority..." }, { "Spell Power" }, ... },  -- priority order, note optional
    statsNote = "text under the priority line" ,  -- optional
    gear = {
        status = "partial",            -- optional: Method says "Work in progress" for some sections
        sets = {                       -- in page order: pre-raid BIS, cheaper alternative, raid BIS... only what the page gives
            { id = "preraid", name = "Pre-Raid BIS", items = {
                { slot = "Head", id = 22097, name = "Coif of The Five Thunders", kind = "quest", where = "Shaman T0.5 Questline" },
                { slot = "Neck", id = 22403, name = "Nacreous Shell Necklace", kind = "dungeon", where = "Stratholme", boss = "Cannon Master Willey" },
                { slot = "Back", id = 272411, name = "Arcanoweave Cloak", kind = "currency", where = "75x Tarnished Undermine Real" },
            } },
        },
        tiers = { { name = "...", note = "..." } },        -- optional
        trinkets = { { id = 18465, name = "...", note = "..." } },   -- optional
    },
    rotation = {
        intro = "paragraph",
        sections = { { name = "Single Target", steps = { { "Cast Flame Shock and refresh it when about to fall off", 29228 }, ... } } },  -- {text, spellId?}
        playstyle = { "paragraph", ... },                  -- optional
        cooldowns = { { "Elemental Mastery", "when to use" } },   -- optional
    },
    tips = { "...", },                 -- general advice (rotation page, intro, interface/macros page)
    enchants = { { "Weapon", "Enchant name", 12345 } },   -- optional {slot, text, id?}
    consumables = { { id = 13931, name = "...", note = "..." } },    -- optional
    races = { "Orc", "Troll" },        -- optional, English names
}
```
- **slot** in : Head Neck Shoulders Back Chest Wrist Gloves Belt Legs Boots Ring1 Ring2 Trinket1 Trinket2 Weapon MainHand OffHand Ranged Relic (`Weapon` = a single main-hand or two-hander).
- **kind** in : `dungeon` `raid` `quest` `craft` `vendor` `currency` `rep` `world` `pvp` `other`. `where` = place as Method gives it, **expanded to the full English name** (UBRS -> Upper Blackrock Spire); `boss` = boss/mob when the source says one. For `rep` : where = faction and standing. `craft` : where = profession.
- IDs are Wowhead Forever ids from the links (item=, spell=). Never invent an id or a source: omit the item rather than guess; a missing section is just absent.
- Spec keys : DRUID BALANCE FERAL FERALTANK RESTORATION; HUNTER BEASTMASTERY MARKSMANSHIP SURVIVAL; MAGE ARCANE FIRE FROST; PALADIN HOLY PROTECTION RETRIBUTION; PRIEST DISCIPLINE HOLY SHADOW; ROGUE ASSASSINATION COMBAT SUBTLETY; SHAMAN ELEMENTAL ENHANCEMENT RESTORATION; WARLOCK AFFLICTION DEMONOLOGY DESTRUCTION; WARRIOR ARMS FURY PROTECTION.
- Validation : `luajit tests/test_classguides.lua` (STRICT=1 : toutes les specs presentes).

## Alternative Tier 0 (pieces T0.5)
Les pieces T0.5 (quete "Set 0.5", kind `quest`, where "... T0.5 Questline") sont longues a obtenir : on propose **toujours** la piece T0 du meme emplacement (Dungeon Set 1, donjons) en alternative. Donnees : `Data/ClassGuides/Tier0.lua` :
```lua
CW.ClassTier0.SHAMAN = { set = "The Elements", bonuses = { "2 pieces: ...", ... },   -- bonuses optional
    items = { { slot = "Head", id = 16667, name = "Coif of Elements", kind = "dungeon", where = "Lower Blackrock Spire", boss = "..." }, ... } }  -- slots Head Shoulders Chest Wrist Gloves Belt Legs Boots
```

## Vue et logique (1.186.0)
- `Modules/ClassGuide.lua` (module `ClassGuide`, evenements via `mod:On`) : `CurrentSpec` (nom d'arbre, rang, focus ; ours = FERALTANK), `Owned`, `Progress`, `IsHard`, `Alternative` (piece T0 du meme emplacement), `FarmRoute(set, env, {useT0})` (instances par nombre de pieces manquantes puis boss ; `where` groupe par chaine exacte ; autres sources a part), `Instance`/`BossName` (noms localises via les donnees du Journal).
- `UI/ClassGuideView.lua` : onglet "Guide de classe" (classe/spec en cours d'abord, liste deroulante + puces pour les autres), pages Overview / Gear / Rotation. Option `useT0` (defaut oui).
- Tests : `test_classguides.lua` (schema, STRICT=1 = 28 specs), `test_classguide.lua` (logique), dessin de toutes les specs/pages dans `test_modules.lua`.
- Limites connues : "Blackrock Spire" sans Lower/Upper chez Method (22 pieces, groupees telles quelles) ; sets alternatifs du Guerrier et quelques pieces Druide sans source (`other`) ; sections "Work in progress" chez Method absentes (BIS raid, sets de palier, trinkets) ; talents non repris. Non verifie en jeu.

## Talents
Source : la page principale de chaque spec chez Method, "Cheat Sheet" (onglets de build, ex. "Fire Nova" / "Standard (Single Target)") puis "Talent Point Order" (un point par niveau, 10 a 60). Un fichier par classe : `Data/ClassGuides/Talents_<CLASSE>.lua`.
```lua
CW.ClassTalents.SHAMAN.ELEMENTAL = {
    { name = "Standard (Single Target)", note = "optional text",
      order = { { 10, 16035, "Concussion" }, { 11, 16035, "Concussion" }, ..., { 60, 16039, "Convection" } } },  -- {level, spellId, English name}; level follows the previous (10..60), the rank is the count of earlier points on the same spell
    { name = "Fire Nova", order = { ... } },
}
```
Une entree par build, dans l'ordre des onglets Method ; `order` complet (un point par niveau jusqu'au dernier niveau liste par Method, au moins 20 points). Ids = `spell=ID` des liens Wowhead de la liste. Validation : `test_classguides.lua` (STRICT=1 : 28 specs).
- Etat (1.187.0) : 28 specs, 53 builds. Onglet `Talents` de la vue (`CG.TalentBuilds/TalentSteps/TalentProgress`). Les onglets de build de Method ne sont rendus que par JS : le 1er est dans le HTML, les autres sont decodes avec `ForeverTalents.min.js` + `ForeverTalentsData-*.json` depuis les chaines `data-talent` (verifie identique sur les listes affichees). Non confirme sur une page Method : le nom "Preparation" (id 14185, Voleur).
