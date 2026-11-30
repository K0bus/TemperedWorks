local ADDON_NAME, CW = ...

-- Skill-up expectation engine. Pure math: no WoW API, safe to unit test offline.
local Calculator = {}
CW.Calculator = Calculator

local math_ceil, math_max, type = math.ceil, math.max, type

local SAFE_MULTIPLIER = 1.18
local GREEN_FLOOR = 0.05
local GREEN_SCALE = 0.5

Calculator.ERR_GREY = "RECIPE_GREY_BEFORE_TARGET"
Calculator.ERR_ARGS = "INVALID_ARGS"

local function validThresholds(t)
    return type(t) == "table"
        and type(t.yellow) == "number" and type(t.green) == "number" and type(t.grey) == "number"
        and t.yellow <= t.green and t.green < t.grey
end

-- Green band: accelerated drop-off with a 5% floor.
local function greenChance(s, t)
    local ratio = (t.grey - s) / (t.grey - t.yellow)
    return math_max(GREEN_FLOOR, ratio * GREEN_SCALE)
end

--- Probability of gaining skill at skill level `s`.
-- thresholds = { yellow = n, green = n, grey = n } (skill where the recipe turns each colour)
function Calculator.GetSkillUpChance(s, thresholds)
    if not validThresholds(thresholds) then return nil, Calculator.ERR_ARGS end
    if s >= thresholds.grey then return 0 end
    if s < thresholds.yellow then return 1 end
    if s >= thresholds.green then return greenChance(s, thresholds) end
    -- Yellow: linear from 1.0 at `yellow` to the green-band value at `green` (continuous curve).
    local span = thresholds.green - thresholds.yellow
    local pGreen = greenChance(thresholds.green, thresholds)
    local f = (s - thresholds.yellow) / span
    return 1 + (pGreen - 1) * f
end

--- Expected crafts to go from `current` to `target`.
-- @return { expected, safeEstimate } or nil, errorCode
function Calculator.Estimate(current, target, thresholds, skillGainPerCraft)
    local gain = skillGainPerCraft or 1
    if type(current) ~= "number" or type(target) ~= "number" or type(gain) ~= "number" or gain <= 0
        or not validThresholds(thresholds) then
        return nil, Calculator.ERR_ARGS
    end
    if current >= target then
        return { expected = 0, safeEstimate = 0 }
    end

    local total, s = 0, current
    while s < target do
        local p = Calculator.GetSkillUpChance(s, thresholds)
        if p <= 0 then return nil, Calculator.ERR_GREY end
        total = total + 1 / p
        s = s + gain
    end
    -- With gain > 1 each craft covers `gain` points, so one 1/P term already counts one craft.
    return {
        expected = math_ceil(total),
        safeEstimate = math_ceil(total * SAFE_MULTIPLIER),
    }
end
