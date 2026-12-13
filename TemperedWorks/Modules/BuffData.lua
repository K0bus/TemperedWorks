local ADDON_NAME, CW = ...
local L = CW.L

-- Buff tables for BuffReminder. Buffs are matched by spell ICON (lower-cased path tail), which is language-independent.
-- An entry is satisfied when ANY of its icons is on the unit; `name` is the English spell name (shown through L[]).
-- shortcut: icon names are from memory of the 1.12 icon set (not verified in the client), fix any that never match.
local D = {}
CW.BuffData = D

local function I(...) -- icon tail -> normalised key
    local t = {}
    for i, n in ipairs({ ... }) do t[i] = ("interface\\icons\\" .. n):lower() end
    return t
end

-- Self buffs per class token. kind "aura" = reminder when absent AND the spell is in the spellbook.
D.SELF = {
    SHAMAN = {
        { shield = true, name = L["Elemental shield"] }, -- the shield your spec wants: D.SHIELD, picked by BuffReminder
    },
    PRIEST = {
        { name = L["Inner Fire"], color = { 1, 0.6, 0.2 }, spells = { 588 }, icons = I("Spell_Holy_InnerFire") },
        { name = L["Touch of Weakness"], color = { 0.6, 0.3, 0.8 }, spells = { 2652 }, icons = I("Spell_Shadow_DeadofNight") },
    },
    MAGE = {
        { name = L["Armor"], color = { 0.5, 0.8, 1 }, spells = { 168, 7302, 6117 }, icons = I("Spell_Frost_FrostArmor02", "Spell_MageArmor", "Spell_Frost_FrostArmor") },
        { name = L["Amplify Magic"], color = { 0.6, 0.5, 1 }, spells = { 1008 }, icons = I("Spell_Holy_FlashHeal") },
    },
    WARLOCK = {
        { name = L["Demon Armor"], color = { 0.6, 0.9, 0.3 }, spells = { 687, 706 }, icons = I("Spell_Shadow_RagingScream", "Spell_Shadow_FelArmour") },
        { name = L["Soul Link"], color = { 0.8, 0.3, 0.9 }, spells = { 19028 }, icons = I("Spell_Shadow_GatherShadows") },
    },
    PALADIN = {
        { name = L["Righteous Fury"], color = { 1, 0.85, 0.3 }, spells = { 25780 }, icons = I("Spell_Holy_SealOfFury") },
        { name = L["Paladin aura"], color = { 1, 0.9, 0.5 }, spells = { 465, 7294, 19876, 19888, 19891, 20218 }, icons = I("Spell_Holy_DevotionAura", "Spell_Holy_AuraOfLight", "Spell_Holy_MindSooth",
            "Spell_Shadow_SealOfKings", "Spell_Frost_WizardMark", "Spell_Fire_SealOfFire", "Spell_Holy_MindVision") },
    },
    DRUID = {
        { name = L["Thorns"], color = { 0.4, 0.8, 0.3 }, spells = { 467 }, icons = I("Spell_Nature_Thorns") },
        { name = L["Mark of the Wild"], color = { 0.9, 0.5, 0.8 }, spells = { 1126, 21849 }, icons = I("Spell_Nature_Regeneration") },
    },
}

-- Shaman shields: one or the other is wanted (healer: Water Shield), each satisfied only by its own aura.
-- Water Shield: 408510 on Forever (a rune spell, `/tw buffs` 2026-12-13), then the TBC ranks and the Wrath spell.
D.SHIELD_ORDER = { "lightning", "water" }
D.SHIELD = {
    lightning = { name = L["Lightning Shield"], color = { 0.3, 0.6, 1 }, spells = { 324 }, icons = I("Spell_Nature_LightningShield") },
    water = { name = L["Water Shield"], bookName = L["Water Shield"], color = { 0.3, 0.75, 1 }, spells = { 408510, 24398, 33736, 52127 }, icons = I("Ability_Shaman_WaterShield") },
}

-- Weapon enchants (GetWeaponEnchantInfo): classes that use them, and the icon shown.
D.WEAPON = {
    SHAMAN = { name = L["Weapon imbue"], icon = "Interface\\Icons\\Spell_Nature_Cyclone" },
    ROGUE = { name = L["Weapon poison"], icon = "Interface\\Icons\\Ability_Poisons" },
    WARRIOR = { name = L["Sharpening stone"], icon = "Interface\\Icons\\INV_Stone_SharpeningStone_01" },
}

-- Shaman weapon imbues (spell ids of rank 1; the game casts the highest rank).
D.IMBUE_ORDER = { "windfury", "flametongue", "rockbiter", "frostbrand" }
D.IMBUE = {
    windfury = { name = L["Windfury Weapon"], spells = { 8232 }, color = { 0.7, 0.85, 1 } },
    flametongue = { name = L["Flametongue Weapon"], spells = { 8024 }, color = { 1, 0.5, 0.2 } },
    rockbiter = { name = L["Rockbiter Weapon"], spells = { 8017 }, color = { 0.8, 0.65, 0.4 } },
    frostbrand = { name = L["Frostbrand Weapon"], spells = { 8033 }, color = { 0.4, 0.8, 1 } },
}

-- Group buffs: `class` must be present (connected, alive) in the group for the buff to be tracked.
D.GROUP = {
    { key = "int", class = "MAGE", name = L["Arcane Intellect"], color = { 0.4, 0.6, 1 }, spells = { 1459, 23028 }, icons = I("Spell_Holy_MagicalSentry", "Spell_Holy_ArcaneIntellect") },
    { key = "mark", class = "DRUID", name = L["Mark of the Wild"], color = { 0.9, 0.5, 0.8 }, spells = { 1126, 21849 }, icons = I("Spell_Nature_Regeneration") },
    { key = "fort", class = "PRIEST", name = L["Power Word: Fortitude"], color = { 1, 1, 1 }, spells = { 1243, 21562 }, icons = I("Spell_Holy_WordFortitude", "Spell_Holy_PrayerOfFortitude") },
    { key = "shout", class = "WARRIOR", name = L["Battle Shout"], color = { 1, 0.4, 0.3 }, spells = { 6673 }, icons = I("Ability_Warrior_BattleShout"), near = true },
    { key = "bless", class = "PALADIN", faction = "Alliance", name = L["Paladin blessing"], color = { 1, 0.85, 0.4 }, spells = { 19740, 19742, 20217, 1038, 1044, 1022, 25782, 25894, 25898, 25895 },
      icons = I("Spell_Holy_FistOfJustice", "Spell_Holy_SealOfWisdom", "Spell_Magic_MageArmor", "Spell_Holy_GreaterBlessingofKings",
          "Spell_Holy_GreaterBlessingofWisdom", "Spell_Holy_GreaterBlessingofKings", "Spell_Magic_GreaterBlessingofKings",
          "Spell_Holy_SealOfValor", "Spell_Holy_SealOfSalvation", "Spell_Holy_GreaterBlessingofSalvation") },
}

-- Eating / drinking: the reminders stay quiet meanwhile.
D.REFRESH = { icons = I("Spell_Misc_Drink", "Spell_Misc_Food", "INV_Drink_07", "INV_Misc_Fork&Knife"), spells = { 430, 433 } }

-- Spell data resolved by the client (rank- and language-independent): `spells` are spell ids (any rank).
local function pc(f, ...) local ok, a = pcall(f, ...); return ok and a or nil end
local function texOf(id)
    if C_Spell and C_Spell.GetSpellTexture then return pc(C_Spell.GetSpellTexture, id) end
    return GetSpellTexture and pc(GetSpellTexture, id) or nil
end
local function nameOf(id)
    if C_Spell and C_Spell.GetSpellName then return pc(C_Spell.GetSpellName, id) end
    return GetSpellInfo and pc(GetSpellInfo, id) or nil
end
function D.IconKey(t)
    if type(t) == "number" then return "#" .. t end
    if type(t) == "string" then return (t:gsub("/", "\\"):lower()) end
end
function D.NameKey(n) return type(n) == "string" and ("n:" .. n:lower()) or nil end

--- Keys that identify the buff on a unit (icon paths, resolved icon ids, localized names), cached per entry.
function D.Keys(e)
    if e.keys then return e.keys end
    local keys, any = {}, false
    for _, ic in ipairs(e.icons or {}) do keys[#keys + 1] = ic end
    for _, id in ipairs(e.spells or {}) do
        local k1, k2 = D.IconKey(texOf(id)), D.NameKey(nameOf(id))
        if k1 then keys[#keys + 1] = k1; any = true end
        if k2 then keys[#keys + 1] = k2; any = true end
    end
    if any or not e.spells then e.keys = keys end -- nothing resolved yet: retry next time
    return keys
end

--- Icon to display for the entry (first resolvable spell, else the legacy path).
function D.Icon(e)
    for _, id in ipairs(e.spells or {}) do local t = texOf(id); if t then return t end end
    return e.icons and e.icons[1]
end

--- Spell-book entries: { { slot, name, id } } of the player's spells (modern C_SpellBook; empty without it).
function D.Book()
    local SB, out = C_SpellBook, {}
    if not (SB and SB.GetNumSpellBookSkillLines and SB.GetSpellBookSkillLineInfo and SB.GetSpellBookItemInfo) then return out end
    local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
    local lines = pc(SB.GetNumSpellBookSkillLines) or 0
    for l = 1, lines do
        local info = pc(SB.GetSpellBookSkillLineInfo, l)
        if type(info) == "table" then
            local first = (info.itemIndexOffset or 0) + 1
            for slot = first, first + (info.numSpellBookItems or 0) - 1 do
                local it = pc(SB.GetSpellBookItemInfo, slot, bank)
                if type(it) == "table" and it.spellID then out[#out + 1] = { slot = slot, name = it.name, id = it.spellID } end
            end
        end
    end
    return out
end

--- Entries with `bookName`: when none of their spell ids is known, the spell of that (localized) name in the spell book is
--- adopted (its id added to `spells`), for spells whose id differs on this client. Looked up at most every 30 s per entry
--- (the book is not loaded at login, and the spell can be learned later).
local function fromBook(e)
    local now = GetTime and GetTime() or 0
    if not e.bookName or (e.bookTried and now - e.bookTried < 30) then return false end
    e.bookTried = now
    -- names compared without case and with one apostrophe: the French client writes "Bouclier d\226\128\153eau" (U+2019)
    local function norm(s) return (s:gsub("\226\128\153", "'"):lower()) end
    local want = norm(e.bookName)
    for _, b in ipairs(D.Book()) do
        if type(b.name) == "string" and norm(b.name) == want then
            table.insert(e.spells, 1, b.id)
            e.keys = nil
            return true
        end
    end
    return false
end
D.FromBook = fromBook

--- True when the player has learned one of the entry's spells; fails open when no API can tell.
function D.Known(e)
    local k = D.KnownIds(e)
    if not k and fromBook(e) then return D.KnownIds(e) end
    return k
end
function D.KnownIds(e)
    if not e.spells then return true end
    local f = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsSpellKnown or IsPlayerSpell
    if not f then return true end
    for _, id in ipairs(e.spells) do if pc(f, id) then return true end end
    return false
end

--- Name of the first learned spell of the entry (what a click casts; the game picks the highest rank), or nil.
function D.CastName(e)
    local f = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsSpellKnown or IsPlayerSpell
    for _, id in ipairs(e.spells or {}) do
        if not f or pc(f, id) then local n = nameOf(id); if n then return n end end
    end
end
