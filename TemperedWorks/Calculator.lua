local ADDON_NAME, CW = ...

-- Skill-up expectation engine. Pure math: no WoW API, safe to unit test offline.
local Calculator = {}
CW.Calculator = Calculator

local math_ceil, math_max, type = math.ceil, math.max, type

local SAFE_MULTIPLIER = 1.18

Calculator.ERR_GREY = "RECIPE_GREY_BEFORE_TARGET"
Calculator.ERR_ARGS = "INVALID_ARGS"

local function validThresholds(t)
    return type(t) == "table"
        and type(t.yellow) == "number" and type(t.green) == "number" and type(t.grey) == "number"
        and t.yellow <= t.green and t.green < t.grey
end

--- Probability of gaining skill at skill level `s`: 1 below the yellow start, then falling linearly to 0 at the grey start,
--- (grey - s) / (grey - yellow), the same line across the yellow and green bands. This is the usual Classic formula and what
--- Crafter's Journal uses: it gives 120 crafts for Bolt of Linen Cloth 1-50 (yellow 25, grey 50), where the earlier model (half the
--- chance in green, floor 5 %) gave 169. Not measured on Forever: `thresholds.green` no longer enters the maths.
-- thresholds = { yellow = n, green = n, grey = n } (skill where the recipe turns each colour)
function Calculator.GetSkillUpChance(s, thresholds)
    if not validThresholds(thresholds) then return nil, Calculator.ERR_ARGS end
    if s >= thresholds.grey then return 0 end
    if s < thresholds.yellow then return 1 end
    return (thresholds.grey - s) / (thresholds.grey - thresholds.yellow)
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
