local ADDON_NAME, CW = ...

-- Gear comparison engine (no UI, no game calls except through the functions you pass in): stat weights per play focus,
-- what each class can wear, which slots an item type fits, and a score for an item's stats.
local GS = {}
CW.GearScore = GS

GS.FOCI = { "melee", "caster", "healer", "tank", "hunter" }

-- armor: highest armor class worn (1 cloth, 2 leather, 3 mail, 4 plate); shield: may use shields.
GS.CLASS = {
    WARRIOR = { default = "melee", allowed = { "melee", "tank" }, armor = 4, shield = true },
    PALADIN = { default = "melee", allowed = { "melee", "healer", "tank" }, armor = 4, shield = true },
    HUNTER  = { default = "hunter", allowed = { "hunter", "melee" }, armor = 3 },
    SHAMAN  = { default = "melee", allowed = { "melee", "caster", "healer" }, armor = 3, shield = true },
    ROGUE   = { default = "melee", allowed = { "melee" }, armor = 2 },
    DRUID   = { default = "caster", allowed = { "caster", "healer", "melee", "tank" }, armor = 2 },
    PRIEST  = { default = "healer", allowed = { "healer", "caster" }, armor = 1 },
    MAGE    = { default = "caster", allowed = { "caster" }, armor = 1 },
    WARLOCK = { default = "caster", allowed = { "caster" }, armor = 1 },
}

-- Weight of one point of each stat (keys as returned by GetItemStats). Rough leveling values, meant to be tuned.
local MELEE_BASE = { ITEM_MOD_STRENGTH_SHORT = 1.0, ITEM_MOD_AGILITY_SHORT = 1.0, ITEM_MOD_STAMINA_SHORT = 0.4,
    ITEM_MOD_ATTACK_POWER_SHORT = 0.5, ITEM_MOD_CRIT_RATING_SHORT = 1.0, ITEM_MOD_HIT_RATING_SHORT = 1.0,
    ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6, RESISTANCE0_NAME = 0.05 }
GS.WEIGHTS = {
    melee = MELEE_BASE,
    hunter = { ITEM_MOD_AGILITY_SHORT = 1.2, ITEM_MOD_STRENGTH_SHORT = 0.3, ITEM_MOD_STAMINA_SHORT = 0.4,
        ITEM_MOD_INTELLECT_SHORT = 0.3, ITEM_MOD_ATTACK_POWER_SHORT = 0.5, ITEM_MOD_RANGED_ATTACK_POWER_SHORT = 0.5,
        ITEM_MOD_CRIT_RATING_SHORT = 1.0, ITEM_MOD_HIT_RATING_SHORT = 1.0, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 6,
        RESISTANCE0_NAME = 0.05 },
    caster = { ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_SPELL_POWER_SHORT = 0.9, ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 0.9,
        ITEM_MOD_STAMINA_SHORT = 0.5, ITEM_MOD_SPIRIT_SHORT = 0.2, ITEM_MOD_CRIT_RATING_SHORT = 0.8,
        ITEM_MOD_HIT_RATING_SHORT = 1.0, ITEM_MOD_MANA_REGENERATION_SHORT = 0.6, RESISTANCE0_NAME = 0.03 },
    healer = { ITEM_MOD_INTELLECT_SHORT = 1.0, ITEM_MOD_SPIRIT_SHORT = 0.8, ITEM_MOD_SPELL_POWER_SHORT = 0.7,
        ITEM_MOD_HEALING_DONE_SHORT = 0.9, ITEM_MOD_SPELL_HEALING_DONE_SHORT = 0.9, ITEM_MOD_STAMINA_SHORT = 0.4,
        ITEM_MOD_MANA_REGENERATION_SHORT = 1.2, ITEM_MOD_CRIT_RATING_SHORT = 0.5, RESISTANCE0_NAME = 0.03 },
    tank = { ITEM_MOD_STAMINA_SHORT = 1.0, RESISTANCE0_NAME = 0.15, ITEM_MOD_STRENGTH_SHORT = 0.5,
        ITEM_MOD_AGILITY_SHORT = 0.6, ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = 1.5, ITEM_MOD_DODGE_RATING_SHORT = 1.2,
        ITEM_MOD_PARRY_RATING_SHORT = 1.2, ITEM_MOD_BLOCK_VALUE_SHORT = 0.4, ITEM_MOD_HIT_RATING_SHORT = 0.5,
        ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 3 },
}

--- The focus to use for a class: the wanted one when the class can play it, else the class default ("auto" too).
function GS.Focus(class, wanted)
    local c = GS.CLASS[class]
    if not c then return wanted ~= "auto" and GS.WEIGHTS[wanted] and wanted or "melee" end
    for _, f in ipairs(c.allowed) do if f == wanted then return wanted end end
    return c.default
end

function GS.Weights(focus) return GS.WEIGHTS[focus] or GS.WEIGHTS.melee end

--- Weighted sum of an item's stats.
function GS.Score(stats, weights)
    local total = 0
    for stat, v in pairs(stats or {}) do
        local w = weights[stat]
        if w and type(v) == "number" then total = total + w * v end
    end
    return total
end

-- Inventory type -> equipment slots it can go in.
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
function GS.SlotsFor(equipLoc) return SLOTS[equipLoc] or {} end

local WEAPON_SLOTS = { [16] = true, [17] = true, [18] = true }
function GS.IsWeaponSlot(slot) return WEAPON_SLOTS[slot] or false end

--- Can this class wear the item? armorSub: armor subclass (1 cloth .. 4 plate, 6 shield, 0 misc/jewelry).
function GS.Usable(class, equipLoc, armorSub)
    local c = GS.CLASS[class]
    if not c or equipLoc == "INVTYPE_CLOAK" then return true end
    if equipLoc == "INVTYPE_SHIELD" then return c.shield and true or false end
    if armorSub == nil or armorSub == 0 then return true end
    return armorSub <= c.armor
end
