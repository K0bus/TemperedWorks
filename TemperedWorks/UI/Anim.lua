local ADDON_NAME, CW = ...

-- Anim: the shared animation catalogue (class kit, tracker, gallery). Every effect is a plain AnimationGroup built from a pure
-- step list (Anim.Steps, tested offline): no OnUpdate, nothing read from the game, so values the game keeps secret in combat
-- cannot break it. Steps of one group run in `order`; the transforms of finished steps stay applied until the group ends, so a
-- chain of scales is written as factors that multiply back to 1 (Anim.ScaleChain).
--
--   Anim.Play(region, "popIn")         play once (built on first use, cached on the region)
--   Anim.Loop(region, "breathe", on)   start / stop a looping effect
--   Anim.Decorate(frame)               adds frame.fx = { halo, orbit, flash, wave } (white art, tinted at runtime)
--   Anim.SetGlow(frame, on, r, g, b)   halo breathing + orbiting spark;  Anim.SetUrgent(frame, on)  faster, red
--   Anim.Ready(frame)  Anim.Pop(frame)  Anim.Shake(frame)  Anim.Wave(frame)  Anim.Consume(ghost)
--
-- Intensity (Anim.level): "off" plays nothing (callers still apply the end state), "calm" halves the amplitudes and drops the
-- spinning spark, "normal", "lively" (+30 %). Set by the ClassKit module's setting.
local Theme = CW.Theme
local Anim = {}
CW.Anim = Anim
local pcall, ipairs, type = pcall, ipairs, type

Anim.level = "normal"
Anim.LEVELS = { off = 0, calm = 0.5, normal = 1, lively = 1.3 }

--- Pure: amplitude factor and duration factor of a level.
function Anim.Factors(level)
    local k = Anim.LEVELS[level or Anim.level]
    if k == nil then k = 1 end
    local d = (level or Anim.level) == "calm" and 1.15 or ((level or Anim.level) == "lively" and 0.9 or 1)
    return k, d
end

--- Pure: scale steps going through `keys` (absolute scales, first = start) in `durs` seconds each, amplitude `k` around 1.
--- Returned as compounding factors: step 1 goes keys[1] -> keys[2]; step i > 1 goes 1 -> keys[i+1] / keys[i].
function Anim.ScaleChain(keys, durs, k, d, smooth)
    local out = {}
    local function amp(v) return 1 + (v - 1) * k end
    for i = 1, #keys - 1 do
        local a, b = amp(keys[i]), amp(keys[i + 1])
        if a <= 0 then a = 0.01 end
        out[#out + 1] = { t = "Scale", from = i == 1 and a or 1, to = i == 1 and b or b / a, dur = durs[i] * d, order = i,
            smooth = smooth and smooth[i] or "IN_OUT" }
    end
    return out
end

local function add(list, more) for _, s in ipairs(more) do list[#list + 1] = s end return list end

--- Pure: the steps of effect `name` at a level: { loop = nil|"REPEAT"|"BOUNCE", steps = { { t, from, to, x, y, deg, dur, order, smooth, delay } } }.
--- nil for an unknown name or when the level is "off".
function Anim.Steps(name, level)
    local k, d = Anim.Factors(level)
    if k == 0 then return nil end
    if name == "popIn" then -- A1: appears, overshoots, settles
        return { steps = add({ { t = "Alpha", from = 0, to = 1, dur = 0.14 * d, order = 1 } },
            Anim.ScaleChain({ 0.6, 1.08, 1 }, { 0.14, 0.1 }, k, d, { "OUT", "IN_OUT" })) }
    elseif name == "bump" then -- A2 (icon part): a short swell
        return { steps = Anim.ScaleChain({ 1, 1.15, 1 }, { 0.1, 0.16 }, k, d, { "OUT", "IN" }) }
    elseif name == "flash" then -- A2 (light part): additive flash over the icon
        return { steps = { { t = "Alpha", from = 0, to = 0.9, dur = 0.06 * d, order = 1 }, { t = "Alpha", from = 0.9, to = 0, dur = 0.3 * d, order = 2, smooth = "OUT" } } }
    elseif name == "spin" then -- A3: the spark orbits the icon
        if level == "calm" or (not level and Anim.level == "calm") then return nil end
        return { loop = "REPEAT", steps = { { t = "Rotation", deg = -360, dur = 1.4 * d, order = 1, smooth = "NONE" } } }
    elseif name == "breathe" then -- A4: halo breathing while a proc is up
        return { loop = "BOUNCE", steps = { { t = "Alpha", from = 0.45, to = 1, dur = 0.9 * d, order = 1, smooth = "IN_OUT" } } }
    elseif name == "urgent" then -- A5: last seconds, faster
        return { loop = "BOUNCE", steps = { { t = "Alpha", from = 0.25, to = 1, dur = 0.32 * d, order = 1, smooth = "IN_OUT" } } }
    elseif name == "stack" then -- A6: a point lights up
        return { steps = Anim.ScaleChain({ 1, 1.25, 1 }, { 0.08, 0.12 }, k, d, { "OUT", "IN" }) }
    elseif name == "full" then -- A7: the whole row breathes while full
        return { loop = "BOUNCE", steps = { { t = "Alpha", from = 0.35, to = 1, dur = 0.5 * d, order = 1, smooth = "IN_OUT" } } }
    elseif name == "consume" then -- A8: shrinks, rises, fades
        return { steps = add({ { t = "Translation", x = 0, y = 12 * k, dur = 0.22 * d, order = 1, smooth = "OUT" },
            { t = "Alpha", from = 1, to = 0, dur = 0.22 * d, order = 1 } }, Anim.ScaleChain({ 1, 0.7 }, { 0.22 }, 1, d, { "OUT" })) }
    elseif name == "shake" then -- A9: no / missing
        local a = 3 * k
        return { steps = { { t = "Translation", x = a, y = 0, dur = 0.04 * d, order = 1 }, { t = "Translation", x = -2 * a, y = 0, dur = 0.08 * d, order = 2 },
            { t = "Translation", x = 2 * a, y = 0, dur = 0.08 * d, order = 3 }, { t = "Translation", x = -a, y = 0, dur = 0.04 * d, order = 4 } } }
    elseif name == "wave" then -- A13: a ring that widens and fades
        return { steps = add({ { t = "Alpha", from = 0.9, to = 0, dur = 0.45 * d, order = 1, smooth = "OUT" } },
            Anim.ScaleChain({ 0.5, 0.5 + 1.5 * k }, { 0.45 }, 1, d, { "OUT" })) }
    elseif name == "slam" then -- A12: drops from above and bounces
        local h = 22 * k
        return { steps = { { t = "Translation", x = 0, y = h, dur = 0.01, order = 1 }, { t = "Alpha", from = 0, to = 1, dur = 0.12 * d, order = 2 },
            { t = "Translation", x = 0, y = -h - 4 * k, dur = 0.16 * d, order = 2, smooth = "IN" }, { t = "Translation", x = 0, y = 4 * k, dur = 0.1 * d, order = 3, smooth = "OUT" } } }
    elseif name == "edgeIn" then -- A11: screen-edge art fades in while growing
        return { steps = add({ { t = "Alpha", from = 0, to = 1, dur = 0.25 * d, order = 1 } }, Anim.ScaleChain({ 0.9, 1 }, { 0.25 }, k, d, { "OUT" })) }
    elseif name == "edgeOut" then
        return { steps = { { t = "Alpha", from = 1, to = 0, dur = 0.3 * d, order = 1, smooth = "IN" } } }
    elseif name == "slide" then -- A14: handled by Anim.Slide (needs the distance)
        return nil
    end
    return nil
end

-- AnimationGroup API, old and new names (pcall: the fake API in tests swallows everything, the client has one or the other)
local function setScale(a, fx, fy, tx, ty)
    if a.SetScaleFrom then pcall(a.SetScaleFrom, a, fx, fy); pcall(a.SetScaleTo, a, tx, ty)
    else pcall(a.SetFromScale, a, fx, fy); pcall(a.SetToScale, a, tx, ty) end
end

local function build(region, spec)
    local ok, ag = pcall(region.CreateAnimationGroup, region)
    if not ok or type(ag) ~= "table" then return nil end
    for _, s in ipairs(spec.steps) do
        local ok2, a = pcall(ag.CreateAnimation, ag, s.t)
        if ok2 and type(a) == "table" then
            pcall(a.SetDuration, a, s.dur)
            pcall(a.SetOrder, a, s.order or 1)
            if s.smooth then pcall(a.SetSmoothing, a, s.smooth) end
            if s.delay then pcall(a.SetStartDelay, a, s.delay) end
            if s.t == "Alpha" then pcall(a.SetFromAlpha, a, s.from); pcall(a.SetToAlpha, a, s.to)
            elseif s.t == "Scale" then setScale(a, s.from, s.from, s.to, s.to); pcall(a.SetOrigin, a, "CENTER", 0, 0)
            elseif s.t == "Translation" then pcall(a.SetOffset, a, s.x or 0, s.y or 0)
            elseif s.t == "Rotation" then pcall(a.SetDegrees, a, s.deg); pcall(a.SetOrigin, a, "CENTER", 0, 0) end
        end
    end
    if spec.loop then pcall(ag.SetLooping, ag, spec.loop) end
    return ag
end

--- The group of effect `name` on `region` for the current level (built once per level), or nil.
function Anim.Group(region, name)
    if not region then return nil end
    region.twAnim = region.twAnim or {}
    local key = name .. ":" .. Anim.level
    local ag = region.twAnim[key]
    if ag == nil then
        local spec = Anim.Steps(name)
        ag = spec and build(region, spec) or false
        region.twAnim[key] = ag
    end
    return ag or nil
end

--- Play effect `name` once on `region` (restarts it). `onDone` runs at the end, or at once when nothing plays.
function Anim.Play(region, name, onDone)
    local ag = Anim.Group(region, name)
    if not ag then if onDone then onDone() end return false end
    pcall(ag.Stop, ag)
    if onDone then pcall(ag.SetScript, ag, "OnFinished", function() onDone() end) end
    pcall(ag.Play, ag)
    return true
end

--- Start or stop a looping effect. Every level's group is stopped first so a level change never leaves an old loop running.
function Anim.Loop(region, name, on)
    if not region then return end
    for key, ag in pairs(region.twAnim or {}) do
        if ag and key:match("^" .. name .. ":") then pcall(ag.Stop, ag) end
    end
    if on then local ag = Anim.Group(region, name); if ag then pcall(ag.Play, ag) end end
end

--- Stop everything on a region (level changed, widget hidden).
function Anim.StopAll(region)
    for _, ag in pairs(region and region.twAnim or {}) do if ag then pcall(ag.Stop, ag) end end
end

--- Forget the cached groups of a region (after a level change, so the next play uses the new amplitudes).
function Anim.Reset(region)
    if not region or not region.twAnim then return end
    Anim.StopAll(region)
    region.twAnim = nil
end

----------------------------------------------------------------------
-- Decorations: the textures the effects animate
----------------------------------------------------------------------
local function tex(parent, layer, sub, file, blend)
    local t = parent:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(file)
    if blend then t:SetBlendMode(blend) end
    t:SetAlpha(0)
    return t
end

--- Add the effect layers to `frame` (an icon): frame.fx.halo (soft glow around), .orbit (ring with one bright spark, rotated),
--- .flash (white flash over the icon), .wave (ring that widens). Drawn in a child frame above the icon and its cooldown.
function Anim.Decorate(frame, size)
    if frame.fx then return frame.fx end
    size = size or 36
    local top = CreateFrame("Frame", nil, frame)
    top:SetAllPoints(frame)
    top:SetFrameLevel((frame.GetFrameLevel and frame:GetFrameLevel() or 1) + 6)
    pcall(top.EnableMouse, top, false)
    local fx = { holder = top }
    fx.halo = tex(top, "BACKGROUND", 0, Theme.ClassArt("halo"), "ADD")
    fx.orbit = tex(top, "OVERLAY", 1, Theme.ClassArt("orbit"), "ADD")
    fx.flash = tex(top, "OVERLAY", 2, Theme.ClassArt("flash"), "ADD")
    fx.wave = tex(top, "OVERLAY", 0, Theme.ClassArt("wave"), "ADD")
    -- halo and orbit stick out of the icon; positioned by Anim.Resize
    fx.flash:SetAllPoints(frame)
    frame.fx = fx
    Anim.Resize(frame, size)
    return fx
end

--- Fit the effect layers to an icon of `size` pixels.
function Anim.Resize(frame, size)
    local fx = frame.fx
    if not fx then return end
    fx.halo:ClearAllPoints(); fx.halo:SetPoint("CENTER", frame, "CENTER"); fx.halo:SetSize(size * 1.7, size * 1.7)
    fx.orbit:ClearAllPoints(); fx.orbit:SetPoint("CENTER", frame, "CENTER"); fx.orbit:SetSize(size * 1.45, size * 1.45)
    fx.wave:ClearAllPoints(); fx.wave:SetPoint("CENTER", frame, "CENTER"); fx.wave:SetSize(size * 1.3, size * 1.3)
end

--- Pure: colour of a glow: { r, g, b } given, else the accent / class colour, else the theme gold.
function Anim.GlowColor(r, g, b)
    if r then return r, g, b end
    if Theme.accent then return Theme.accent[1], Theme.accent[2], Theme.accent[3] end
    local _, class = UnitClass and UnitClass("player")
    local cr, cg, cb = class and Theme.ClassRGB(class)
    if cr then return cr, cg, cb end
    return 1, 0.78, 0.3
end

--- Proc look: breathing halo + orbiting spark (A3 + A4), or nothing. The colour defaults to the class colour.
function Anim.SetGlow(frame, on, r, g, b)
    local fx = frame.fx or Anim.Decorate(frame)
    frame.twGlow = on and true or nil
    if on then
        r, g, b = Anim.GlowColor(r, g, b)
        fx.halo:SetVertexColor(r, g, b); fx.orbit:SetVertexColor(r, g, b)
        frame.twGlowRGB = { r, g, b }
        if Anim.level == "off" then fx.halo:SetAlpha(0.8); fx.orbit:SetAlpha(0); return end
        fx.halo:SetAlpha(0.8)
        fx.orbit:SetAlpha(Anim.level == "calm" and 0 or 0.9)
        if not frame.twUrgent then Anim.Loop(fx.halo, "breathe", true) end
        Anim.Loop(fx.orbit, "spin", true)
    else
        Anim.Loop(fx.halo, "breathe", false); Anim.Loop(fx.halo, "urgent", false); Anim.Loop(fx.orbit, "spin", false)
        fx.halo:SetAlpha(0); fx.orbit:SetAlpha(0)
        frame.twUrgent = nil
    end
end

--- Urgency (A5): the halo turns red and breathes faster; off again goes back to the proc colour.
function Anim.SetUrgent(frame, on)
    local fx = frame.fx or Anim.Decorate(frame)
    if (frame.twUrgent and true or false) == (on and true or false) then return end
    frame.twUrgent = on and true or nil
    if not frame.twGlow then return end
    if on then
        fx.halo:SetVertexColor(1, 0.25, 0.15); fx.orbit:SetVertexColor(1, 0.35, 0.2)
        Anim.Loop(fx.halo, "breathe", false); Anim.Loop(fx.halo, "urgent", Anim.level ~= "off")
    else
        local c = frame.twGlowRGB or { Anim.GlowColor() }
        fx.halo:SetVertexColor(c[1], c[2], c[3]); fx.orbit:SetVertexColor(c[1], c[2], c[3])
        Anim.Loop(fx.halo, "urgent", false); Anim.Loop(fx.halo, "breathe", Anim.level ~= "off")
    end
end

--- Ready (A2 + A13): white flash, swell and a widening ring.
function Anim.Ready(frame)
    local fx = frame.fx or Anim.Decorate(frame)
    Anim.Play(fx.flash, "flash")
    Anim.Play(frame, "bump")
    Anim.Wave(frame)
end

function Anim.Wave(frame, r, g, b)
    local fx = frame.fx or Anim.Decorate(frame)
    r, g, b = Anim.GlowColor(r, g, b)
    fx.wave:SetVertexColor(r, g, b)
    Anim.Play(fx.wave, "wave")
end

function Anim.Pop(frame) return Anim.Play(frame, "popIn") end
function Anim.Shake(frame) return Anim.Play(frame, "shake") end
function Anim.Slam(frame) Anim.Play(frame, "slam"); Anim.Wave(frame) end

--- Consume (A8) on a throw-away copy of an icon (the real one is already gone): `ghost` is hidden at the end.
function Anim.Consume(ghost)
    ghost:Show()
    if not Anim.Play(ghost, "consume", function() ghost:Hide() end) then ghost:Hide() end
end

--- Slide (A14): `frame` was just moved by (dx, dy); it glides from its old place to the new one.
function Anim.Slide(frame, dx, dy)
    if Anim.level == "off" or (dx == 0 and dy == 0) then return end
    local _, d = Anim.Factors()
    frame.twSlide = frame.twSlide or {}
    local ag = frame.twSlide.ag
    if not ag then
        local ok, g = pcall(frame.CreateAnimationGroup, frame)
        if not ok or type(g) ~= "table" then return end
        ag = g
        local ok1, a1 = pcall(ag.CreateAnimation, ag, "Translation")
        local ok2, a2 = pcall(ag.CreateAnimation, ag, "Translation")
        if not (ok1 and ok2 and type(a1) == "table" and type(a2) == "table") then return end
        pcall(a1.SetDuration, a1, 0.001); pcall(a1.SetOrder, a1, 1)
        pcall(a2.SetOrder, a2, 2); pcall(a2.SetSmoothing, a2, "OUT")
        frame.twSlide = { ag = ag, a1 = a1, a2 = a2 }
    end
    local s = frame.twSlide
    pcall(s.ag.Stop, s.ag)
    pcall(s.a1.SetOffset, s.a1, -dx, -dy) -- jump back to where it was...
    pcall(s.a2.SetOffset, s.a2, dx, dy)   -- ...and glide to the new place
    pcall(s.a2.SetDuration, s.a2, 0.14 * d)
    pcall(s.ag.Play, s.ag)
end

--- Names of the gallery effects, in catalogue order, with their localized titles (built lazily: L is ready by then).
function Anim.Catalogue()
    local L = CW.L
    return {
        { "popIn", L["Pop-in"], L["A proc or an aura appears."] },
        { "ready", L["Ready"], L["A cooldown is over: flash, swell and ring."] },
        { "glow", L["Proc glow"], L["Breathing halo and an orbiting spark while a proc is up."] },
        { "urgent", L["Urgency"], L["The last seconds of a proc: faster and red."] },
        { "stack", L["Stack"], L["A point or a stack lights up."] },
        { "full", L["Finisher ready"], L["The row is full: it breathes until spent."] },
        { "consume", L["Consumed"], L["A proc is used: it shrinks, rises and fades."] },
        { "shake", L["Shake"], L["Something is missing."] },
        { "slam", L["Totem drop"], L["Falls in place with a ring on the ground."] },
        { "wave", L["Ring"], L["A ring that widens and fades."] },
        { "edge", L["Screen edge"], L["The class art on both sides of the screen for a big proc."] },
    }
end
