local ADDON_NAME, CW = ...
local L = CW.L

-- Notices: takes the game's yellow info lines (quest progress, skill-ups, spells learned, flight paths...) and shows them
-- as clean rows (icon, title, optional progress bar) in a movable HUD widget. A repeated line updates its row in place
-- (the count moves, the row pulses) instead of stacking. Zone discoveries belong to ZoneBanner and are left alone.
local Theme, HUD = CW.Theme, CW.HUD
local format, max, min = string.format, math.max, math.min

local N = {}
CW.Notices = N

local GAP, MAX_ROWS = 4, 10
local rowW, rowH = 300, 38 -- from the settings (width, text size)
local IN, OUT, SLIDE = 0.25, 0.6, 0.3 -- seconds: fade in, fade out, slide in

-- kind -> { option key, icon, title colour }
local KINDS = {
    quest = { "showQuest", "pin", "goldBright", "colorQuest", "soundQuest", "Quest" },
    skill = { "showSkill", "plus", "green", "colorSkill", "soundSkill", "Skill" },
    learn = { "showLearn", "star", "goldBright", "colorLearn", "soundLearn", "Learn" },
    flight = { "showFlight", "flight", "text", "colorFlight", "soundFlight", "Flight" },
    info = { "showOther", "chat", "text", "colorOther", "soundOther", "Other" },
    error = { "showErrors", "cross", "remaining", "colorError", "soundError", "Error" },
}

-- Game format strings that name a kind; `merge` = key the row on the first capture so a repeat updates it.
local SPECS = {
    { "ERR_QUEST_OBJECTIVE_COMPLETE_S", "quest", done = true },
    { "ERR_QUEST_COMPLETE_S", "quest", done = true },
    { "ERR_QUEST_ACCEPTED_S", "quest" },
    { "ERR_SKILL_UP_SI", "skill", merge = true },
    { "ERR_LEARN_SPELL_S", "learn" }, { "ERR_LEARN_ABILITY_S", "learn" }, { "ERR_LEARN_PASSIVE_S", "learn" },
    { "ERR_LEARN_RECIPE_S", "learn" }, { "ERR_PET_LEARN_SPELL_S", "learn" }, { "ERR_PET_LEARN_ABILITY_S", "learn" },
    { "ERR_NEWTAXIPATH", "flight" },
}

local pats = {}
local function pattern(fmt)
    local p = pats[fmt]
    if not p then
        p = "^" .. fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1"):gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)") .. "$"
        pats[fmt] = p
    end
    return p
end

--- Pure: true when `msg` contains one of the comma-separated fragments of `list` (case ignored).
function N.Filtered(msg, list)
    if type(list) ~= "string" or list == "" then return false end
    local m = msg:lower()
    for frag in list:gmatch("[^,]+") do
        frag = frag:match("^%s*(.-)%s*$"):lower()
        if frag ~= "" and m:find(frag, 1, true) then return true end
    end
    return false
end

-- Ignored-error presets: the game's own message strings (so they match in every language). `default` = ignored out of the box.
local PRESETS = {
    { "range", L["Out of range"], true, { "ERR_OUT_OF_RANGE", "SPELL_FAILED_OUT_OF_RANGE", "ERR_USE_TOO_FAR", "SPELL_FAILED_TOO_CLOSE" } },
    { "cooldown", L["Spell or ability not ready"], true, { "ERR_SPELL_COOLDOWN", "ERR_ABILITY_COOLDOWN", "ERR_ITEM_COOLDOWN", "SPELL_FAILED_NOT_READY" } },
    { "power", L["Not enough mana, rage or energy"], true, { "ERR_OUT_OF_MANA", "ERR_OUT_OF_RAGE", "ERR_OUT_OF_ENERGY", "ERR_OUT_OF_FOCUS", "ERR_OUT_OF_RUNIC_POWER", "SPELL_FAILED_NO_POWER" } },
    { "facing", L["Wrong facing or position"], true, { "ERR_BADATTACKFACING", "ERR_BADATTACKPOS", "SPELL_FAILED_UNIT_NOT_INFRONT", "SPELL_FAILED_NOT_BEHIND" } },
    { "los", L["Target not in line of sight"], true, { "SPELL_FAILED_LINE_OF_SIGHT" } },
    { "notarget", L["No target or invalid target"], true, { "ERR_GENERIC_NO_TARGET", "SPELL_FAILED_BAD_TARGETS", "SPELL_FAILED_BAD_IMPLICIT_TARGETS", "SPELL_FAILED_NO_VALID_TARGETS" } },
    { "moving", L["Can't do that while moving"], true, { "SPELL_FAILED_MOVING", "ERR_NOT_WHILE_MOVING" } },
    { "busy", L["Another action in progress"], false, { "SPELL_FAILED_SPELL_IN_PROGRESS", "ERR_ALREADY_CASTING", "SPELL_FAILED_NOT_READY" } },
    { "dead", L["Target is dead"], false, { "SPELL_FAILED_TARGETS_DEAD", "ERR_PLAYER_DEAD", "SPELL_FAILED_CASTER_DEAD" } },
    { "inventory", L["Inventory is full"], false, { "ERR_INV_FULL", "ERR_BAG_FULL" } },
}
N.PRESETS = PRESETS
local presetItems = {}
for _, pr in ipairs(PRESETS) do presetItems[#presetItems + 1] = { pr[1], pr[2], pr[3] } end

--- Pure: true when `msg` is an ignored error: a ticked preset (the game's string of it) or one of the custom words.
function N.Ignored(msg, db)
    if type(msg) ~= "string" then return false end
    local m, on = msg:lower(), db.errorPresets or {}
    for _, pr in ipairs(PRESETS) do
        local v = on[pr[1]]
        if v == nil then v = pr[3] end
        if v then
            for _, g in ipairs(pr[4]) do
                local str = _G[g]
                if type(str) == "string" and not str:find("%%") and str ~= "" and m:find(str:lower(), 1, true) then return true end
            end
        end
    end
    return N.Filtered(msg, db.errorWords)
end

--- Pure: the displayed title of a row: repeats of the same message show a count.
function N.Title(e) return (e.count or 1) > 1 and (e.title .. " x" .. e.count) or e.title end

--- Pure: { kind, key, title, cur, max, done } for a game message; nil for nothing to show (empty, secret, discovery).
--- `isError`: a red error line (UI_ERROR_MESSAGE) instead of a yellow info line.
function N.Classify(msg, isError)
    if type(msg) ~= "string" or msg == "" or (issecretvalue and issecretvalue(msg)) then return nil end
    if isError then return { kind = "error", key = "error:" .. msg, title = msg } end
    if CW.ZoneBanner and CW.ZoneBanner.ParseDiscovery(msg) then return nil end
    -- "Young Wolf slain: 3/10" (any language: the game's objective lines all end in a count)
    local label, cur, total = msg:match("^(.-)%s*:%s*(%d+)%s*/%s*(%d+)$")
    if label and label ~= "" then
        cur, total = tonumber(cur), tonumber(total)
        return { kind = "quest", key = "q:" .. label, title = label, cur = cur, max = total, done = cur >= total }
    end
    for _, s in ipairs(SPECS) do
        local fmt = _G[s[1]]
        if type(fmt) == "string" then
            local c = msg:match(pattern(fmt))
            if c then return { kind = s[2], key = s.merge and (s[2] .. ":" .. c) or (s[2] .. ":" .. msg), title = msg, done = s.done } end
        end
    end
    return { kind = "info", key = "info:" .. msg, title = msg }
end

-- Appearance animations: key -> label. "none" = instant (and no fade out); the others fade in.
local ANIMS = { slide = L["Slide"], slideleft = L["Slide from the left"], drop = L["Drop from above"], rise = L["Rise from below"],
    pop = L["Pop"], fade = L["Fade"], none = L["None"] }
local ANIM_ORDER = { "slide", "slideleft", "drop", "rise", "pop", "fade", "none" }
local animChoices, animOwnChoices = {}, { { "inherit", L["Same as global"] } }
for _, k in ipairs(ANIM_ORDER) do animChoices[#animChoices + 1] = { k, ANIMS[k] }; animOwnChoices[#animOwnChoices + 1] = { k, ANIMS[k] } end

--- Pure: ease with a small overshoot (for "pop").
function N.Back(t)
    if t >= 1 then return 1 elseif t <= 0 then return 0 end
    local u = t - 1
    return 1 + 2.70158 * u * u * u + 1.70158 * u * u
end

--- Pure: offset { dx, dy } (pixels) and scale of a row `t` = 0..1 through its appearance, for animation `anim`.
function N.Appear(anim, t)
    local e = N.Ease(t)
    if anim == "slide" then return (1 - e) * 40, 0, 1
    elseif anim == "slideleft" then return -(1 - e) * 40, 0, 1
    elseif anim == "drop" then return 0, (1 - e) * 24, 1
    elseif anim == "rise" then return 0, -(1 - e) * 24, 1
    elseif anim == "pop" then return 0, 0, 0.7 + 0.3 * N.Back(t) end
    return 0, 0, 1
end

--- Pure: the animation of a message type: its own setting, else the global one.
function N.AnimFor(kind, db)
    local a = db["anim" .. (KINDS[kind] or KINDS.info)[6]]
    if not ANIMS[a] then a = db.anim end
    return ANIMS[a] and a or "slide"
end

--- Pure: slide-in progress 0..1 (ease out).
function N.Ease(t)
    if t >= 1 then return 1 elseif t <= 0 then return 0 end
    local u = 1 - t
    return 1 - u * u * u
end

--- Pure: row opacity. `first` = seconds since it appeared, `since` = seconds since its last update.
function N.Alpha(first, since, hold, anim)
    if anim == "none" then return since < hold and 1 or 0 end
    local a = min(1, first / IN)
    local o = (since - hold) / OUT
    if o > 0 then a = a * (o >= 1 and 0 or 1 - o) end
    return a
end

--- Pure: true once a row has finished its fade out.
function N.Expired(since, hold, anim) return since >= hold + (anim == "none" and 0 or OUT) end

--- Pure: one spark of the bar tip at time `t` (seconds), spark `i` of 5: dx, dy (pixels from the tip), alpha, size.
function N.Spark(t, i)
    local phase = (t * 1.5 + i / 5) % 1
    local a = (i / 5) * 2 * math.pi + i
    local fade = phase < 0.2 and phase / 0.2 or (1 - phase) / 0.8
    return math.cos(a) * phase * 11, math.sin(a) * phase * 11, 0.9 * fade, 3 + 6 * (1 - phase)
end
local N_SPARKS = 5

--- Pure: blend of two rgb triples.
function N.Mix(c, o, t) return c[1] + (o[1] - c[1]) * t, c[2] + (o[2] - c[2]) * t, c[3] + (o[3] - c[3]) * t end

local BAR_DELAY = 0.4 -- seconds between a row being fully in and its bar starting to fill
local DONE_FADE = 0.6 -- seconds of the gold -> green transition

-- Game fonts only (never a bundled one); an unknown path falls back to the client's font.
local FONTS = {
    default = { L["Game default"], nil },
    serif = { L["Serif (Morpheus)"], "Fonts\\MORPHEUS.TTF" },
    skurri = { L["Skurri"], "Fonts\\SKURRI.TTF" },
    friz = { L["Friz Quadrata"], "Fonts\\FRIZQT__.TTF" },
    arial = { L["Arial Narrow"], "Fonts\\ARIALN.TTF" },
}
local fontChoices = {}
for _, k in ipairs({ "default", "serif", "skurri", "friz", "arial" }) do fontChoices[#fontChoices + 1] = { k, FONTS[k][1] } end

-- Sounds: choice key -> { label, SOUNDKIT name }. The game's own sounds; one this client lacks is not listed. "custom" plays what
-- the user typed: a SoundKit id ("1234"), a file id ("file:567890") or a path to a sound file ("Interface\\AddOns\\Mine\\ding.ogg").
local SOUNDS = {
    ready = { L["Ready check"], "READY_CHECK" }, raid = { L["Raid warning"], "RAID_WARNING" }, tell = { L["Whisper"], "TELL_MESSAGE" },
    levelup = { L["Level up"], "UI_LEVEL_UP" }, questdone = { L["Quest complete"], "IG_QUEST_LIST_COMPLETE" },
    ping = { L["Map ping"], "MAP_PING" }, click = { L["Soft click"], "IG_MAINMENU_OPTION_CHECKBOX_ON" },
    toast = { L["Toast"], "UI_BNET_TOAST" }, invite = { L["Invitation"], "IG_PLAYER_INVITE" }, coin = { L["Coins"], "LOOT_WINDOW_COIN_SOUND" },
    auction = { L["Auction house"], "AUCTION_WINDOW_OPEN" },
}
local SOUND_ORDER = { "ready", "raid", "tell", "levelup", "questdone", "ping", "click", "toast", "invite", "coin", "auction" }
local soundChoices = { { "none", L["None"] } }
for _, k in ipairs(SOUND_ORDER) do
    local nm = SOUNDS[k][2]
    if not SOUNDKIT or SOUNDKIT[nm] then soundChoices[#soundChoices + 1] = { k, SOUNDS[k][1] } end -- kept when SOUNDKIT is unknown (tests)
end
soundChoices[#soundChoices + 1] = { "custom", L["Custom"] }
N.SoundChoices = soundChoices -- shared with other modules (ClassAlerts)

--- Pure: how to play a choice: "kit", SoundKit id | "file", file id or path; nil for nothing to play.
function N.Resolve(key, custom)
    if key == "custom" then
        if type(custom) ~= "string" then return nil end
        custom = custom:match("^%s*(.-)%s*$")
        if custom:match("^%d+$") then return "kit", tonumber(custom) end
        local id = custom:match("^file:%s*(%d+)$")
        if id then return "file", tonumber(id) end
        if custom:find("[\\/]") or custom:lower():match("%.ogg$") or custom:lower():match("%.mp3$") then return "file", custom end
        return nil
    end
    local s = SOUNDS[key]
    local id = s and SOUNDKIT and SOUNDKIT[s[2]]
    if id then return "kit", id end
end

local function playResolved(kind, v)
    if kind == "kit" and PlaySound then pcall(PlaySound, v)
    elseif kind == "file" and PlaySoundFile then pcall(PlaySoundFile, v, "Master") end
end

--- Play a choice's sound now (the settings picker's listen button): no throttle.
function N.Preview(key, custom) playResolved(N.Resolve(key, custom)) end

local lastSound = 0
--- Play a choice's sound; sounds closer than 0.3 s apart are dropped.
function N.Play(key, custom)
    local kind, v = N.Resolve(key, custom)
    local now = GetTime()
    if not kind or now - lastSound < 0.3 then return end
    lastSound = now
    playResolved(kind, v)
end

--- Play the sound saved under db[soundKey] (and its custom text db[soundKey .. "Custom"]).
function N.PlayKey(db, soundKey) N.Play(db[soundKey], db[soundKey .. "Custom"]) end

local M = CW.Modules.Register("Notices", {
    category = "interface",
    title = L["Info messages"],
    desc = L["Replaces the game's yellow info text (quest progress, skill-ups, spells learned...) by clean rows with icons in a movable widget."],
    icon = "chat",
    default = false,
    defaults = { showQuest = true, showSkill = true, showLearn = true, showFlight = true, showOther = true,
        hideBlizzard = true, hold = 5, rows = 6, up = false, anim = "slide", icons = true, bars = true,
        customColors = false, colorQuest = { 1, 0.69, 0 }, colorSkill = { 0.25, 0.75, 0.25 }, colorLearn = { 1, 0.69, 0 },
        colorFlight = { 0.91, 0.87, 0.78 }, colorOther = { 0.91, 0.87, 0.78 }, colorError = { 0.88, 0.39, 0.36 }, colorDone = { 0.25, 0.75, 0.25 },
        soundQuest = "none", soundSkill = "none", soundLearn = "none", soundFlight = "none", soundOther = "none", soundError = "none", showErrors = false, errorPresets = {}, errorWords = "", ignoredMode = "vanilla", muteErrorSpeech = false, savedErrorSpeech = nil, soundDone = "questdone",
        bgAlpha = 100, width = 300, font = "default", fontSize = 12, outline = false, sparks = true },
    options = {
        { key = "hideBlizzard", basic = true, group = L["Behaviour"], type = "check", label = L["Hide the game's yellow text"], hint = L["Removes the game's own line for the messages shown here."] },
        { key = "showQuest", basic = true, group = L["Messages"], type = "check", label = L["Quest progress"], hint = L["Objective counts, quests accepted and completed."] },
        { key = "showSkill", group = L["Messages"], type = "check", label = L["Profession skill"], hint = L["Show profession skill-ups."] },
        { key = "showLearn", group = L["Messages"], type = "check", label = L["Spells and recipes learned"], hint = L["New spells, abilities and recipes."] },
        { key = "showFlight", group = L["Messages"], type = "check", label = L["Flight paths"], hint = L["A new flight path discovered."] },
        { key = "showOther", group = L["Messages"], type = "check", label = L["Other messages"], hint = L["Every other yellow line."] },
        { key = "showErrors", basic = true, group = L["Messages"], type = "check", label = L["Error messages"], hint = L["The game's red error lines (\"Out of range\", \"Not enough mana\"...); repeats show a count instead of stacking."] },
        { key = "errorPresets", group = L["Messages"], type = "blacklist", items = presetItems, wordsKey = "errorWords", label = L["Ignored errors"], hint = L["Choose which common errors are never shown here, and add your own words."] },
        { key = "ignoredMode", group = L["Messages"], type = "choice", label = L["Ignored errors are"], hint = L["Back to the game's red line, or removed completely."],
            choices = { { "vanilla", L["Shown by the game"] }, { "hide", L["Removed completely"] } } },
        { key = "muteErrorSpeech", group = L["Messages"], type = "check", label = L["Mute the character's error voice"], hint = L["With errors removed completely: also silences the voice line (\"I can't do that yet\"). It switches off the game's \"Error speech\" sound setting while the module is on, then puts it back."] },
        { key = "hold", basic = true, group = L["Behaviour"], type = "number", min = 2, max = 20, step = 1, label = L["Display time (seconds)"], hint = L["How long a row stays fully visible."] },
        { key = "rows", group = L["Behaviour"], type = "number", min = 1, max = MAX_ROWS, step = 1, label = L["Maximum lines"], hint = L["Older lines are removed beyond this."] },
        { key = "up", group = L["Appearance"], type = "check", label = L["New lines on top"], hint = L["Otherwise new lines are added at the bottom."] },
        { key = "anim", group = L["Appearance"], type = "choice", label = L["Animation"], hint = L["How a row appears. Each type of message can override it in its own group."],
            choices = animChoices },
        { key = "bgAlpha", basic = true, group = L["Appearance"], type = "number", min = 0, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["0 removes the background: only the text, icon and bar remain."] },
        { key = "width", group = L["Appearance"], type = "number", min = 200, max = 500, step = 10, label = L["Width"], hint = L["Width of each row."] },
        { key = "font", group = L["Appearance"], type = "choice", choices = fontChoices, label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
        { key = "fontSize", basic = true, group = L["Appearance"], type = "number", min = 9, max = 22, step = 1, label = L["Text size"], hint = L["Size of the row text; rows grow with it."] },
        { key = "outline", group = L["Appearance"], type = "check", label = L["Text outline"], hint = L["An outline that keeps the text readable without a background."] },
        { key = "sparks", group = L["Appearance"], type = "check", label = L["Sparkles on progress bars"], hint = L["Small sparks at the end of a bar while it fills and a burst when the objective is done."] },
        { key = "customColors", basic = true, group = L["Colours"], type = "check", label = L["Custom colours"], hint = L["Colour each type of message yourself; otherwise the theme's colours are used."] },
        { key = "colorQuest", group = L["Colours"], type = "color", label = L["Quest progress"], hint = L["Colour of quest rows and their bar."] },
        { key = "colorSkill", group = L["Colours"], type = "color", label = L["Profession skill"], hint = L["Colour of skill-up rows."] },
        { key = "colorLearn", group = L["Colours"], type = "color", label = L["Spells and recipes learned"], hint = L["Colour of rows for new spells and recipes."] },
        { key = "colorFlight", group = L["Colours"], type = "color", label = L["Flight paths"], hint = L["Colour of flight path rows."] },
        { key = "colorOther", group = L["Colours"], type = "color", label = L["Other messages"], hint = L["Colour of every other row."] },
        { key = "colorError", group = L["Colours"], type = "color", label = L["Error messages"], hint = L["Colour of error rows."] },
        { key = "colorDone", group = L["Colours"], type = "color", label = L["Completed colour"], hint = L["Colour a quest objective turns to when it is done."] },
        { key = "soundQuest", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundQuestCustom", play = function(k, c) N.Preview(k, c) end, label = L["Quest progress"], hint = L["Sound played when a quest objective moves."] },
        { key = "soundDone", basic = true, group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundDoneCustom", play = function(k, c) N.Preview(k, c) end, label = L["Objective completed"], hint = L["Sound played when a quest objective is done (with the green transition)."] },
        { key = "soundSkill", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundSkillCustom", play = function(k, c) N.Preview(k, c) end, label = L["Profession skill"], hint = L["Sound played on a skill-up."] },
        { key = "soundLearn", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundLearnCustom", play = function(k, c) N.Preview(k, c) end, label = L["Spells and recipes learned"], hint = L["Sound played when you learn a spell or recipe."] },
        { key = "soundFlight", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundFlightCustom", play = function(k, c) N.Preview(k, c) end, label = L["Flight paths"], hint = L["Sound played when a flight path is discovered."] },
        { key = "soundError", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundErrorCustom", play = function(k, c) N.Preview(k, c) end, label = L["Error messages"], hint = L["Sound played for an error."] },
        { key = "soundOther", group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundOtherCustom", play = function(k, c) N.Preview(k, c) end, label = L["Other messages"], hint = L["Sound played for every other message."] },
        { key = "icons", group = L["Appearance"], type = "check", label = L["Show icons"], hint = L["An icon in front of each row."] },
        { key = "bars", group = L["Appearance"], type = "check", label = L["Show progress bars"], hint = L["A bar under quest objectives that have a count."] },
    },
})
N.mod = M
M.def.defaults.soundDoneCustom = ""

-- Font per message type: each overrides the global font, size and outline ("same as global" by default).
do
    local fonts = { { "inherit", L["Same as global"] } }
    for _, c in ipairs(fontChoices) do fonts[#fonts + 1] = c end
    local outlines = { { "inherit", L["Same as global"] }, { "on", L["On"] }, { "off", L["Off"] } }
    local names = { quest = L["Quest progress"], skill = L["Profession skill"], learn = L["Spells and recipes learned"],
        flight = L["Flight paths"], info = L["Other messages"], error = L["Error messages"] }
    for _, kind in ipairs({ "quest", "skill", "learn", "flight", "info", "error" }) do
        local suf, group = KINDS[kind][6], L["Fonts"] .. ": " .. names[kind]
        M.def.defaults["font" .. suf], M.def.defaults["size" .. suf], M.def.defaults["outline" .. suf] = "inherit", 0, "inherit"
        local o = M.def.options
        M.def.defaults["anim" .. suf] = "inherit"
        M.def.defaults[KINDS[kind][5] .. "Custom"] = ""
        o[#o + 1] = { key = "anim" .. suf, group = L["Animation"] .. ": " .. names[kind], type = "choice", choices = animOwnChoices, label = L["Animation"], hint = L["Overrides the global animation for this type of message."] }
        o[#o + 1] = { key = "font" .. suf, group = group, type = "choice", choices = fonts, label = L["Font"], hint = L["Overrides the global font for this type of message."] }
        o[#o + 1] = { key = "size" .. suf, group = group, type = "number", min = 0, max = 22, step = 1, label = L["Text size"], hint = L["0 = the global text size."] }
        o[#o + 1] = { key = "outline" .. suf, group = group, type = "choice", choices = outlines, label = L["Text outline"], hint = L["Overrides the global outline for this type of message."] }
    end
end

local entries, samples, rows = {}, {}, {}
local frame, driver, errHooked
N.entries = entries -- exposed for tests

local function newRow()
    local r = CreateFrame("Frame", nil, frame)
    r.bg = CreateFrame("Frame", nil, r, "BackdropTemplate") -- own frame: its opacity is a setting
    r.bg:SetAllPoints()
    Theme.Surface(r.bg, "bgRow", "border")
    local fg = CreateFrame("Frame", nil, r) -- everything drawn over the background
    fg:SetAllPoints()
    fg:SetFrameLevel(r.bg:GetFrameLevel() + 2)
    r.fg = fg
    r.flash = fg:CreateTexture(nil, "OVERLAY") -- pulse when a row is updated
    r.flash:SetAllPoints()
    r.flash:SetTexture("Interface\\Buttons\\WHITE8X8")
    r.flash:SetBlendMode("ADD")
    r.flash:SetAlpha(0)
    r.icon = fg:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(24, 24)
    r.icon:SetPoint("LEFT", 8, 0)
    r.title = Theme.CreateFontString(fg, 12, "text")
    r.title:SetWordWrap(false)
    r.title:SetJustifyH("LEFT")
    r.count = Theme.CreateFontString(fg, 11, "muted")
    r.bar = Theme.CreateProgressBar(fg, 8, "gold")
    r.tip = fg:CreateTexture(nil, "OVERLAY") -- soft halo at the end of the bar
    r.tip:SetTexture(Theme.Art.glow); r.tip:SetBlendMode("ADD"); r.tip:SetSize(26, 26); r.tip:SetAlpha(0)
    r.sparks = {}
    for i = 1, N_SPARKS do
        local sp = Theme.CreateIcon(fg, "star", 8, "goldBright")
        sp:SetBlendMode("ADD"); sp:SetAlpha(0)
        r.sparks[i] = sp
    end
    r:SetSize(rowW, rowH)
    r:Hide()
    return r
end

--- Pure: font path, size and flags of a message type: its own setting, else the global one.
function N.FontFor(kind, db)
    local suf = (KINDS[kind] or KINDS.info)[6]
    local font = db["font" .. suf]
    if not FONTS[font] then font = db.font end
    local size = db["size" .. suf]
    size = (type(size) == "number" and size > 0) and max(9, size) or (db.fontSize or 12)
    local o = db["outline" .. suf]
    local outline = o == "on" or (o ~= "off" and db.outline)
    return FONTS[font] and FONTS[font][2] or STANDARD_TEXT_FONT, size, outline and "OUTLINE" or ""
end

--- The colour of a message type: the user's when custom colours are on, else the theme's.
function N.KindColor(kind, db)
    local k = KINDS[kind] or KINDS.info
    local c = db.customColors and db[k[4]]
    return (type(c) == "table" and c[1] and c) or Theme.Palette[k[3]]
end
function N.DoneColor(db)
    local c = db.customColors and db.colorDone
    return (type(c) == "table" and c[1] and c) or Theme.Palette.green
end

local function setFont(fs, path, size, flags)
    if fs:SetFont(path, size, flags) == false then fs:SetFont(STANDARD_TEXT_FONT, size, flags) end
end

--- Row size and widget height from the settings (text size drives the height).
local function applyDims()
    local db = M.db
    local biggest = db.fontSize or 12
    for kind in pairs(KINDS) do biggest = max(biggest, (select(2, N.FontFor(kind, db)))) end -- rows are as tall as the biggest text
    rowW, rowH = db.width or 300, biggest + 26
    if frame then frame:SetSize(rowW, MAX_ROWS * (rowH + GAP)) end
    for _, r in ipairs(rows) do r:SetSize(rowW, rowH) end
end

local function build()
    if frame then return frame end
    frame = HUD.Create("notices", { w = rowW, h = MAX_ROWS * (rowH + GAP), point = "TOP", x = 0, y = -250,
        label = L["Info messages"], panel = false })
    for i = 1, MAX_ROWS do rows[i] = newRow() end
    applyDims()
    return frame
end

local function fillRow(r, e, db)
    local k = KINDS[e.kind] or KINDS.info
    local path, size, flags = N.FontFor(e.kind, db)
    setFont(r.title, path, size, flags); setFont(r.count, path, max(8, size - 1), flags)
    local ba = (db.bgAlpha or 100) / 100
    r.bg:SetShown(ba > 0); r.bg:SetAlpha(ba)
    r.base = N.KindColor(e.kind, db)
    r.isCheck = nil
    r.icon:SetShown(db.icons)
    if db.icons then r.icon:SetTexture(Theme.IconPath(k[2])) end
    r.title:SetText(N.Title(e))
    local left = db.icons and 40 or 10
    local bar = db.bars and e.cur and e.max and e.max > 0
    r.hasBar = bar and true or false
    r.title:ClearAllPoints()
    r.count:ClearAllPoints(); r.bar:ClearAllPoints()
    if bar then
        r.title:SetPoint("TOPLEFT", left, -6); r.title:SetPoint("RIGHT", r, "RIGHT", -10, 0)
        r.bar:SetPoint("BOTTOMLEFT", left, 6); r.bar:SetPoint("RIGHT", r, "RIGHT", -(size * 3 + 16), 0)
        r.count:SetPoint("LEFT", r.bar, "RIGHT", 6, 0)
        r.count:SetText(e.cur .. "/" .. e.max)
        r.bar:Show(); r.count:Show()
    else
        r.title:SetPoint("LEFT", left, 0); r.title:SetPoint("RIGHT", r, "RIGHT", -10, 0)
        r.bar:Hide(); r.count:Hide()
    end
    for _, sp in ipairs(r.sparks) do sp:SetAlpha(0) end
    r.tip:SetAlpha(0)
    r.shown = e
end

--- Per-frame look of a row: the bar eases to its value, sparks at its tip, gold -> green once the objective is done.
local function animateRow(r, e, db, now, dt)
    local green, base = N.DoneColor(db), r.base or Theme.Palette.text
    local kdone = e.doneAt and N.Ease((now - e.doneAt) / DONE_FADE) or 0
    local cr, cg, cb = N.Mix(base, green, kdone)
    r.title:SetTextColor(cr, cg, cb)
    if db.icons then
        local check = kdone >= 0.5
        if check ~= r.isCheck then
            r.isCheck = check
            r.icon:SetTexture(Theme.IconPath(check and "check" or (KINDS[e.kind] or KINDS.info)[2]))
        end
        r.icon:SetVertexColor(cr, cg, cb)
    end
    if not r.hasBar then
        if e.done and not e.doneAt then e.doneAt = now; N.PlayKey(db, "soundDone") end
        return
    end
    local target = min(1, e.cur / e.max)
    e.disp = e.disp or max(0, (e.cur - 1) / e.max)
    local waiting = now - e.first < SLIDE + BAR_DELAY -- a new row shows its old value until it has fully appeared
    local moving = not waiting and math.abs(target - e.disp) > 0.002
    if not waiting then e.disp = moving and e.disp + (target - e.disp) * min(1, (dt or 0.016) * 6) or target end
    if not waiting and not moving and e.done and not e.doneAt then e.doneAt, e.born = now, now; N.PlayKey(db, "soundDone") end -- the bar arrived: turn green, hold again
    r.bar:SetProgress(e.disp, 1)
    local fr, fg, fb = N.Mix(db.customColors and base or Theme.Palette.gold, green, kdone)
    r.bar.fill:SetVertexColor(fr, fg, fb)
    r.count:SetTextColor(N.Mix(Theme.Palette.muted, green, kdone))
    local burst = e.doneAt and now - e.doneAt < 0.9
    local live = db.sparks and (moving or burst or (e.pulse and now - e.pulse < 0.9))
    local inner = r.bar:GetWidth() - 4
    for i, sp in ipairs(r.sparks) do
        if live then
            local dx, dy, a, sz = N.Spark(now, i)
            sp:ClearAllPoints()
            sp:SetPoint("CENTER", r.bar, "LEFT", 2 + inner * e.disp + dx, dy)
            sp:SetSize(sz, sz); sp:SetVertexColor(fr + (1 - fr) * 0.4, fg + (1 - fg) * 0.4, fb + (1 - fb) * 0.4)
            sp:SetAlpha(a * (burst and 1 or 0.7))
        else
            sp:SetAlpha(0)
        end
    end
    if live then
        r.tip:ClearAllPoints(); r.tip:SetPoint("CENTER", r.bar, "LEFT", 2 + inner * e.disp, 0)
        r.tip:SetVertexColor(fr, fg, fb); r.tip:SetAlpha(burst and 0.9 or 0.55)
    else
        r.tip:SetAlpha(0)
    end
end

local function arm() if driver then driver:SetScript("OnUpdate", CW.Modules.Wrap("Notices tick", N.Tick)) end end

--- One animation step: expire rows, ease positions, fade, pulse. Stops itself when nothing is left to draw.
function N.Tick(_, dt)
    if not (frame and M.enabled) then return end
    local db, now = M.db, GetTime()
    local hold = db.hold or 5
    for i = #entries, 1, -1 do
        if N.Expired(now - entries[i].born, hold, N.AnimFor(entries[i].kind, db)) then table.remove(entries, i) end
    end
    local list = entries
    if HUD.editing and #entries == 0 then -- sample rows so the widget can be placed
        if not samples[1] then
            samples = { { kind = "quest", title = L["Young Wolf slain"], cur = 3, max = 10 }, { kind = "skill", title = L["Mining skill: 76"] },
                { kind = "flight", title = L["New flight path discovered"] } }
        end
        for _, s in ipairs(samples) do s.first, s.born = now - 1, now - 1 end
        list = samples
    end
    local n = min(#list, db.rows or 6)
    for i, r in ipairs(rows) do
        local e = list[i]
        if not e or i > n then
            r:Hide()
        else
            if r.shown ~= e then fillRow(r, e, db) end
            local k = n - i -- 0 = newest
            local target = db.up and -k * (rowH + GAP) or k * (rowH + GAP)
            e.y = e.y and (e.y + (target - e.y) * min(1, (dt or 0.016) * 12)) or target
            local anim = N.AnimFor(e.kind, db)
            local dx, dy, sc = N.Appear(anim, (now - e.first) / SLIDE)
            r:SetScale(sc)
            r:ClearAllPoints() -- offsets are in the row's own (scaled) units
            if db.up then r:SetPoint("TOPRIGHT", frame, "TOPRIGHT", dx / sc, (e.y + dy) / sc)
            else r:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", dx / sc, (e.y + dy) / sc) end
            r:SetAlpha(N.Alpha(now - e.first, now - e.born, hold, anim))
            animateRow(r, e, db, now, dt)
            local fa = e.pulse and max(0, 0.3 * (1 - (now - e.pulse) / 0.5)) or 0
            r.flash:SetVertexColor(N.Mix(r.base or Theme.Palette.goldBright, N.DoneColor(db), e.doneAt and 1 or 0))
            r.flash:SetAlpha(e.kind == "error" and 0 or fa) -- no flash behind a red error
            r:Show()
        end
    end
    if #list == 0 and driver then driver:SetScript("OnUpdate", nil) end
end

--- Add a classified message, or update the row that has the same key.
function N.Add(c)
    if not (M.enabled and c) then return end
    local k = KINDS[c.kind]
    if not (k and M.db[k[1]]) then return end
    build()
    local now = GetTime()
    if not c.done then N.PlayKey(M.db, KINDS[c.kind][5]) end -- a completed line has the "done" sound
    for _, e in ipairs(entries) do
        if e.key == c.key then
            local n = (e.count or 1) + 1
            for f, v in pairs(c) do e[f] = v end
            e.count = n
            e.born, e.pulse = now, now
            for _, r in ipairs(rows) do if r.shown == e then r.shown = nil end end -- redraw with the new text/count
            arm()
            return e
        end
    end
    c.first, c.born, c.count = now, now, 1
    entries[#entries + 1] = c
    while #entries > (M.db.rows or 6) do table.remove(entries, 1) end
    arm()
    return c
end

-- Takes the game's yellow line off the error frame right after it is added (a post-hook: nothing is replaced, no taint).
-- shortcut: Clear() drops every line the frame holds, red errors too; fine for a one-line frame, switch to a filtered
-- re-add if it ever annoys.
function M:HideBlizzard()
    if errHooked or not (UIErrorsFrame and hooksecurefunc) then return end
    errHooked = true
    hooksecurefunc(UIErrorsFrame, "AddMessage", function(f, msg, r, g, b)
        if not (M.enabled and M.db.hideBlizzard and f.Clear) then return end
        if not (r and g and b) then return end
        local red = r > 0.9 and g < 0.3 and b < 0.3
        if not (red or (r > 0.9 and g > 0.9 and b < 0.2)) then return end -- yellow info or red error only
        if red and N.Ignored(msg, M.db) then if M.db.ignoredMode == "hide" and f.Clear then f:Clear() end return end
        local c = N.Classify(msg, red)
        local k = c and KINDS[c.kind]
        if k and M.db[k[1]] then f:Clear() end
    end)
end

--- The game's "Error speech" sound setting is turned off while errors are removed completely and the option is on;
--- the previous value is kept in the settings and restored as soon as it no longer applies.
function M:ApplyErrorSpeech()
    local db = self.db
    local want = self.enabled and db.ignoredMode == "hide" and db.muteErrorSpeech
    if want and db.savedErrorSpeech == nil then
        local ok, cur = pcall(GetCVar, "Sound_EnableErrorSpeech")
        if ok and cur ~= nil then
            db.savedErrorSpeech = cur
            pcall(SetCVar, "Sound_EnableErrorSpeech", "0")
        end
    elseif not want and db.savedErrorSpeech ~= nil then
        pcall(SetCVar, "Sound_EnableErrorSpeech", db.savedErrorSpeech)
        db.savedErrorSpeech = nil
    end
end

function M:OnEnable() driver = driver or CreateFrame("Frame"); build(); applyDims(); self:HideBlizzard(); self:ApplyErrorSpeech() end
function M:OnDisable()
    self.enabled = false -- the restore below reads it before the framework sets it
    self:ApplyErrorSpeech()
    if driver then driver:SetScript("OnUpdate", nil) end
    for _, r in ipairs(rows) do r:Hide(); r.shown = nil end
    for i = #entries, 1, -1 do entries[i] = nil end
end
function M:OnOption() self:ApplyErrorSpeech(); applyDims(); for _, r in ipairs(rows) do r.shown = nil end arm() end

M:On("UI_INFO_MESSAGE", function(self, _, _, msg) N.Add(N.Classify(msg)) end)
-- the message is the last argument whatever the client's argument order (id, message)
M:On("UI_ERROR_MESSAGE", function(self, _, a, b)
    local msg = type(b) == "string" and b or a
    if type(msg) == "string" and not N.Ignored(msg, self.db) then N.Add(N.Classify(msg, true)) end
end)
M:Every(0.25, function() if HUD.editing then arm() end end)
