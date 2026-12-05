local ADDON_NAME, CW = ...
local L = CW.L

-- Spells a profession gives the player (fishing, find herbs, smelting...): which ones are known, their
-- name/icon, and the helper that puts one on the cursor so it can be dropped on an action bar.
local S = {}
CW.Spells = S

local format = string.format
S.KINDS = { "main", "track", "utility" }

local function known(id)
    if IsPlayerSpell then return IsPlayerSpell(id) and true or false end
    if IsSpellKnown then return IsSpellKnown(id) and true or false end
    return false
end
S.Known = known

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end

local function spellIcon(id)
    if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
    if GetSpellTexture then return GetSpellTexture(id) end
end

function S.Description(id)
    if C_Spell and C_Spell.GetSpellDescription then return C_Spell.GetSpellDescription(id) end
    if GetSpellDescription then return GetSpellDescription(id) end
end

--- Known spells of profession `key`: { { id, kind, name, icon, rank, ranks }, ... }, highest known rank only.
function S.ForProfession(key)
    local out = {}
    S.pendingNames = false
    for _, def in ipairs(CW.ProfessionSpells[key] or {}) do
        local best, rank
        for i, id in ipairs(def.ranks) do
            if known(id) then best, rank = id, i end
        end
        if best then
            local name = spellName(best)
            if not name then
                if C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, best) end
                S.pendingNames = true
            end
            out[#out + 1] = {
                id = best, kind = def.kind, name = name or format("%d", best), icon = spellIcon(best) or 134400,
                rank = rank, ranks = #def.ranks,
            }
        end
    end
    return out
end

--- Put the spell on the cursor (drop it on an action bar). False when it cannot be done now.
function S.Pickup(id)
    if InCombatLockdown and InCombatLockdown() then return false end
    local pick = (C_Spell and C_Spell.PickupSpell) or PickupSpell
    if not pick then return false end
    return pcall(pick, id)
end

--- /tw profspells: for each of the player's professions, the spell-book abilities the game lists (name, id, passive).
--- Used to find which ability opens a profession's window when casting the profession's name does nothing.
function S.ReportProfessions(say)
    if not GetProfessions then say("GetProfessions missing") return end
    local nameFn = (C_SpellBook and C_SpellBook.GetSpellBookItemName) or GetSpellBookItemName
    local infoFn = C_SpellBook and C_SpellBook.GetSpellBookItemInfo
    local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or "spell"
    local list = { GetProfessions() }
    for i = 1, 6 do
        if list[i] then
            local name, _, rank, max, num, offset, line = GetProfessionInfo(list[i])
            say(format("%s skillLine=%s %s/%s abilities=%s offset=%s", tostring(name), tostring(line), tostring(rank), tostring(max), tostring(num), tostring(offset)))
            for a = 1, tonumber(num) or 0 do
                local slot = (tonumber(offset) or 0) + a
                local okN, n = pcall(nameFn, slot, bank)
                local okI, info = pcall(infoFn or function() end, slot, bank)
                info = okI and type(info) == "table" and info or {}
                say(format("  [%d] %s id=%s passive=%s type=%s", slot, okN and tostring(n) or "?", tostring(info.spellID), tostring(info.isPassive), tostring(info.itemType)))
            end
        end
    end
end

--- /tw spells: print what the client knows for every candidate id (to fix CW.ProfessionSpells in-game).
function S.Report(say)
    local lines = 0
    for key, defs in pairs(CW.ProfessionSpells) do
        local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
        for _, def in ipairs(defs) do
            local hits = {}
            for i, id in ipairs(def.ranks) do
                if known(id) then hits[#hits + 1] = format("%d(%s)", id, spellName(id) or "?") end
            end
            if #hits > 0 or prof then
                lines = lines + 1
                say(format("%d%s [%s]: %s", key, prof and " *" or "", def.kind,
                    #hits > 0 and table.concat(hits, ", ") or "none known"))
            end
        end
    end
    if lines == 0 then say("no profession spell known") end
end
