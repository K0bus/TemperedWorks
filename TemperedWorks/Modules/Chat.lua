local ADDON_NAME, CW = ...
local L = CW.L

-- Chat: a quieter, better integrated chat window. Blizzard's extra buttons are hidden, tabs and background fade in on hover,
-- the edit box is flat and no longer "sticky", channel tags are short, names use class colours, lines get a timestamp, web
-- addresses become clickable (a pop-up lets you copy them), spam is dropped, keywords ping, and the last lines of every chat
-- window come back (greyed) after a /reload or a new login.
--
-- Everything made transparent is forced to alpha 0 (never Hide(): Blizzard keeps showing it) and put back when the module is
-- turned off; hooks stay installed but test M.enabled first.
local Theme = CW.Theme
local format, gsub, lower, concat, floor = string.format, string.gsub, string.lower, table.concat, math.floor
local date = date or (os and os.date)
local wipe = wipe or function(t) for k in pairs(t) do t[k] = nil end end

local C = {}
CW.Chat = C

local MAX_LINES = 200

----------------------------------------------------------------------
-- Pure helpers
----------------------------------------------------------------------
--- Comma-separated text -> list of trimmed non-empty items.
function C.List(s)
    local out = {}
    for item in (s or ""):gmatch("[^,]+") do
        item = item:match("^%s*(.-)%s*$")
        if item ~= "" then out[#out + 1] = item end
    end
    return out
end

local URL_COLOR = "|cff33ff99"
-- One whitespace-free word -> the same word with its web address (if any) turned into a link.
local function linkWord(w)
    local pre, url = w:match("^(.-)(https?://.+)$")
    if not url then
        pre, url = w:match("^([%(%[\"']*)(www%.[^%.]+%.[^%.].*)$")
    end
    if not url or url:find("|", 1, true) then return w end
    local core, post = url:match("^(.-)([%.,;:!%?%)%]\"']*)$")
    if core == "" then return w end
    return format("%s%s|Hurl:%s|h[%s]|h|r%s", pre, URL_COLOR, core, core, post)
end

--- Web addresses (http://, https://, www.) -> clickable `url:` links; existing hyperlinks are left untouched.
function C.Linkify(msg)
    if not msg:find("http", 1, true) and not msg:find("www.", 1, true) then return msg end
    local out, pos = {}, 1
    while true do
        local a, b = msg:find("|H.-|h.-|h", pos)
        out[#out + 1] = (msg:sub(pos, (a or #msg + 1) - 1):gsub("%S+", linkWord))
        if not a then break end
        out[#out + 1] = msg:sub(a, b)
        pos = b + 1
    end
    return concat(out)
end

--- Item / spell links with their icon in the label, quest links with their level and a difficulty colour. `icon(kind, id)` returns a
--- texture id or path (or nil), `color(level)` a "rrggbb" hex (or nil); both are only asked for links that need them.
function C.RichLinks(msg, icon, color)
    if not msg:find("|H", 1, true) then return msg end
    msg = gsub(msg, "|H(item):(%d+)([^|]*)|h%[([^%]|]-)%]|h", function(kind, id, rest, name)
        if name:find("|T", 1, true) then return nil end
        local ic = icon(kind, tonumber(id))
        return ic and format("|H%s:%s%s|h[|T%s:0|t %s]|h", kind, id, rest, ic, name) or nil
    end)
    msg = gsub(msg, "|H(spell):(%d+)([^|]*)|h%[([^%]|]-)%]|h", function(kind, id, rest, name)
        if name:find("|T", 1, true) then return nil end
        local ic = icon(kind, tonumber(id))
        return ic and format("|H%s:%s%s|h[|T%s:0|t %s]|h", kind, id, rest, ic, name) or nil
    end)
    msg = gsub(msg, "(|c%x%x%x%x%x%x%x%x)|Hquest:(%d+):(%-?%d+)([^|]*)|h%[([^%]|]-)%]|h", function(col, id, level, rest, name)
        local lv = tonumber(level)
        if not lv or lv < 1 or name:find("^%[?%d+%]") then return nil end
        local hex = color(lv)
        return format("%s|Hquest:%s:%s%s|h[[%d] %s]|h", hex and ("|cff" .. hex) or col, id, level, rest, lv, name)
    end)
    return msg
end

-- Short channel tags, keyed by the hyperlink's target (language independent). Numbered channels become their number.
local TAGS = { GUILD = "G", OFFICER = "O", PARTY = "Gr", PARTY_LEADER = "GrL", RAID = "R", RAID_LEADER = "RL", RAID_WARNING = "RW",
    INSTANCE_CHAT = "I", INSTANCE_CHAT_LEADER = "IL", SAY = "S", YELL = "Y" }
function C.Abbrev(msg)
    return (gsub(msg, "|Hchannel:([^|]+)|h%[([^%]]+)%]|h", function(target, name)
        local n = name:match("^(%d+)%.")
        local tag = n or TAGS[target:upper()]
        return tag and format("|Hchannel:%s|h[%s]|h", target, tag) or nil
    end))
end

--- Dim "HH:MM:SS | " in front of a line. mode "24" or "12" (hours), `secs` adds the seconds; "off" (or unknown) leaves the line alone.
function C.Stamp(msg, t, mode, secs)
    if mode == "sec" then mode, secs = "24", true end -- value of the first version
    if (mode ~= "24" and mode ~= "12") or not date then return msg end
    local f = (mode == "12" and "%I:%M" or "%H:%M") .. (secs and ":%S" or "") .. (mode == "12" and " %p" or "")
    return format("|cff808080%s |||r %s", date(f, t), msg) -- "||" is a literal pipe
end

--- Hyperlinks (keeping their label) and inline textures removed; colours stay.
function C.Plain(s)
    s = gsub(s, "|H.-|h(.-)|h", "%1")
    s = gsub(s, "|K.-|k", "?") -- Battle.net name placeholder: unreadable outside the chat
    return (gsub(gsub(s, "|T.-|t", ""), "|A.-|a", ""))
end

--- The line in its own colour: every |r gives the base colour back.
function C.Colorize(s, r, g, b)
    if not r then return s end
    local c = format("|cff%02x%02x%02x", floor(r * 255 + 0.5), floor((g or r) * 255 + 0.5), floor((b or r) * 255 + 0.5))
    return c .. gsub(s, "|r", "|r" .. c) .. "|r"
end

--- Plain text: colours, hyperlinks (keeps their label) and inline textures removed.
function C.Strip(s)
    s = gsub(s, "|H.-|h(.-)|h", "%1")
    s = gsub(s, "|T.-|t", ""):gsub("|A.-|a", "")
    s = gsub(s, "|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return (gsub(s, "||", "|"))
end

--- Colours removed, hyperlinks kept (restored lines stay clickable).
function C.Mute(s) return (gsub(gsub(s, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")) end

--- true when the lowercase message matches one of the Lua patterns (a bad pattern is ignored).
function C.IsSpam(msg, patterns)
    local m = lower(msg)
    for _, p in ipairs(patterns) do
        local ok, hit = pcall(string.find, m, p)
        if ok and hit then return true end
    end
    return false
end

--- Position (a, b) of the first keyword found in the message (case-insensitive, plain text); nil when none.
function C.FindKeyword(msg, words)
    local m = lower(msg)
    for _, w in ipairs(words) do
        local a, b = m:find(lower(w), 1, true)
        if a then return a, b end
    end
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local PUBLIC = { CHAT_MSG_SAY = true, CHAT_MSG_YELL = true, CHAT_MSG_CHANNEL = true }
local FILTERED = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL", "CHAT_MSG_EMOTE", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
    "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING",
    "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM" }

local M = CW.Modules.Register("Chat", {
    category = "interface",
    subpages = {
        { title = L["Tabs"], icon = "list", groups = { L["Tabs"], L["Buttons"] }, desc = L["Tab look, and the menu and scroll buttons."] },
        { title = L["Text and filters"], icon = "list", groups = { L["Text"], L["Filters"] }, desc = L["Message text, links, and the spam and keyword filters."] },
    },
    title = L["Chat"],
    desc = L["A quieter chat: hidden buttons, tabs that fade in on hover, a flat edit box, short channel names, class colours, timestamps, clickable links, spam filter, keyword alerts, and the last lines restored after a reload."],
    icon = "chat",
    default = false,
    defaults = { fade = true, bgAlpha = 40, fadeDelay = 2, flatEdit = true, noSticky = true, classColors = true, abbrev = true,
        stamp = "24", stampSeconds = true, urls = true, spam = true, spamList = "wts.-boost,boost.-%d+k,%d+k.- per run,paypal,cheap.-gold",
        ping = true, pingWords = "", persist = true,
        showMenuBtn = false, showScrollBtn = false, snapEdge = true, edgeX = 0, unlock = true, frameW = 0, frameH = 0, fontSize = 0,
        bgColor = { 0, 0, 0 }, copyColors = true, richLinks = true, layout = "", applyLayout = true,
        tabStyle = "text", tabSize = 0, tabColor = { 0.64, 0.58, 0.47 }, tabHover = { 0.91, 0.87, 0.78 }, tabActive = { 1, 0.69, 0 } },
    charDefaults = { history = {}, sent = {} },
    options = {
        { key = "fade", basic = true, group = L["Chat"], type = "check", label = L["Fade tabs and background"], hint = L["Tabs and the chat background only show while the mouse is over the chat."] },
        { key = "bgAlpha", group = L["Chat"], type = "number", min = 0, max = 100, step = 5, label = L["Background opacity on hover (%)"], hint = L["How opaque the chat background gets when the mouse is over it."] },
        { key = "fadeDelay", group = L["Chat"], type = "number", min = 0, max = 10, step = 1, label = L["Fade delay (s)"], hint = L["Seconds before tabs and background fade out after the mouse leaves."] },
        { key = "unlock", basic = true, group = L["Window"], type = "check", label = L["Movable and resizable"], hint = L["Unlocks the chat windows so they can be dragged by their tab and resized from the corner."] },
        { key = "frameW", group = L["Window"], type = "number", min = 0, max = 1200, step = 10, label = L["Width"], hint = L["Width of the chat windows in pixels; 0 leaves the size the game uses."] },
        { key = "frameH", group = L["Window"], type = "number", min = 0, max = 800, step = 10, label = L["Height"], hint = L["Height of the chat windows in pixels; 0 leaves the size the game uses."] },
        { key = "fontSize", basic = true, group = L["Window"], type = "number", min = 0, max = 24, step = 1, label = L["Text size"], hint = L["Font size of the chat text; 0 leaves the game's setting."] },
        { key = "bgColor", group = L["Window"], type = "color", label = L["Background colour"], hint = L["Colour of the chat background (its opacity is set above)."] },
        { key = "showMenuBtn", group = L["Buttons"], type = "check", label = L["Show the menu buttons"], hint = L["The game's chat menu, voice channel and social buttons."] },
        { key = "showScrollBtn", group = L["Buttons"], type = "check", label = L["Show the scroll buttons"], hint = L["The game's scroll arrows and the jump-to-bottom button."] },
        { key = "snapEdge", group = L["Buttons"], type = "check", label = L["Close up when the scroll buttons are hidden"], hint = L["Moves the main chat window next to the screen edge so the empty column left by the hidden buttons does not remain."] },
        { key = "edgeX", group = L["Buttons"], type = "number", min = 0, max = 300, step = 1, label = L["Distance from the screen edge"], hint = L["Pixels between the screen's left edge and the main chat window when closing up."] },
        { key = "tabStyle", basic = true, group = L["Tabs"], type = "choice", label = L["Tab style"], hint = L["Text only, a flat box behind each tab, or an underline under the selected tab."],
          choices = { { "text", L["Text only"] }, { "flat", L["Flat boxes"] }, { "underline", L["Underline"] } } },
        { key = "tabSize", group = L["Tabs"], type = "number", min = 0, max = 20, step = 1, label = L["Tab text size"], hint = L["Font size of the tab names; 0 leaves the game's size."] },
        { key = "tabColor", group = L["Tabs"], type = "color", label = L["Tab colour"], hint = L["Colour of an unselected tab."] },
        { key = "tabHover", group = L["Tabs"], type = "color", label = L["Tab colour on hover"], hint = L["Colour of a tab under the mouse."] },
        { key = "tabActive", group = L["Tabs"], type = "color", label = L["Selected tab colour"], hint = L["Colour of the selected tab, and of its underline."] },
        { key = "flatEdit", group = L["Chat"], type = "check", label = L["Flat edit box"], hint = L["Replaces the game's edit box art with a flat dark box under the active chat window."] },
        { key = "noSticky", group = L["Chat"], type = "check", label = L["Always start on Say"], hint = L["The edit box returns to Say after each message instead of staying on whisper, party or the last channel."] },
        { key = "persist", group = L["Chat"], type = "check", label = L["Restore messages after a reload"], hint = L["Keeps the last 200 lines of each chat window and shows them again, led by a grey », after a reload or a new login. Input history is kept too."] },
        { key = "abbrev", group = L["Text"], type = "check", label = L["Short channel names"], hint = L["[1. General] becomes [1], [Guild] becomes [G], and so on."] },
        { key = "classColors", group = L["Text"], type = "check", label = L["Class-coloured names"], hint = L["Player names use their class colour in every channel."] },
        { key = "stamp", basic = true, group = L["Text"], type = "choice", label = L["Timestamps"], hint = L["A dim time in front of each line, like 14:03:22 | message. The game's own timestamps are turned off while this is on."],
          choices = { { "24", L["24 hours"] }, { "12", L["12 hours"] }, { "off", L["Off"] } } },
        { key = "stampSeconds", group = L["Text"], type = "check", label = L["Seconds in timestamps"], hint = L["Shows the seconds as well as hours and minutes."] },
        { key = "copyColors", group = L["Text"], type = "check", label = L["Colours in the copy window"], hint = L["The copy window shows the lines in the same colours as the chat (the colour codes are copied with the text)."] },
        { key = "richLinks", basic = true, group = L["Text"], type = "check", label = L["Richer links"], hint = L["Item and spell links get their icon, quest links their level, coloured by difficulty for you."] },
        { key = "applyLayout", group = L["Window"], type = "check", label = L["Restore the saved chat layout at login"], hint = L["Puts the chat windows back where /tw chat layout save left them: position and size. The layout travels with presets."] },
        { key = "urls", basic = true, group = L["Text"], type = "check", label = L["Clickable links"], hint = L["Web addresses become links; clicking one opens a box with the address selected, ready for Ctrl+C."] },
        { key = "spam", basic = true, group = L["Filters"], type = "check", label = L["Spam filter"], hint = L["Hides say, yell and channel messages that match one of the patterns below."] },
        { key = "spamList", group = L["Filters"], type = "text", label = L["Spam patterns"], hint = L["Comma-separated Lua patterns, matched against the lowercase message (.- means anything). A pattern cannot contain a comma."] },
        { key = "ping", group = L["Filters"], type = "check", label = L["Keyword alerts"], hint = L["Plays a soft sound and highlights the word when your name or one of the keywords below is written."] },
        { key = "pingWords", group = L["Filters"], type = "text", label = L["Extra keywords"], hint = L["Comma-separated words besides your character name."] },
    },
})
C.mod = M

local function maxWindows() return NUM_CHAT_WINDOWS or 10 end
local function eachFrame(fn)
    for i = 1, maxWindows() do
        local f = _G["ChatFrame" .. i]
        if f then fn(f, i) end
    end
end

----------------------------------------------------------------------
-- Forced alpha (Blizzard keeps resetting it with its own fade code)
----------------------------------------------------------------------
local forced = {}   -- object -> true
local mouseOf = {}  -- object -> mouse state before we muted it

local function force(o, a)
    if not (o and o.SetAlpha) then return end
    if not forced[o] then
        forced[o] = true
        if hooksecurefunc then
            hooksecurefunc(o, "SetAlpha", function(self, v)
                local want = M.enabled and self.twAlpha
                if want and v ~= want then self:SetAlpha(want) end
            end)
        end
    end
    o.twAlpha = a
    o:SetAlpha(a)
end

--- Invisible and deaf to the mouse (the object and its direct children).
local function suppress(o)
    if not o then return end
    force(o, 0)
    for _, x in ipairs({ o, o.GetChildren and o:GetChildren() }) do
        if x.EnableMouse and mouseOf[x] == nil then
            mouseOf[x] = x.IsMouseEnabled and x:IsMouseEnabled() or false
            x:EnableMouse(false)
        end
    end
end

--- Give an object back to the game (visible, mouse as it was).
local function release(o)
    if not o then return end
    if o.twAlpha then o.twAlpha = nil; o:SetAlpha(1) end
    for _, x in ipairs({ o, o.GetChildren and o:GetChildren() }) do
        if x.EnableMouse and mouseOf[x] ~= nil then
            if mouseOf[x] then x:EnableMouse(true) end
            mouseOf[x] = nil
        end
    end
end

--- Hide (or give back) a list of objects.
local function setHidden(objs, hide)
    for _, o in ipairs(objs) do if hide then suppress(o) else release(o) end end
end

local function restoreAll()
    for o in pairs(forced) do o.twAlpha = nil; o:SetAlpha(1) end
    for o, was in pairs(mouseOf) do if was then o:EnableMouse(true) end end
    wipe(mouseOf)
end

----------------------------------------------------------------------
-- Frames: buttons, clamp, tabs, background, fade
----------------------------------------------------------------------
local TAB_ART = { "Left", "Middle", "Right", "SelectedLeft", "SelectedMiddle", "SelectedRight", "HighlightLeft", "HighlightMiddle",
    "HighlightRight", "Glow" }
local fadeTargets = {}  -- { obj, kind = "tab" | "bg" }
local clamp = {}
local cur, hoverT = 0, 0

local function setupFrames()
    local db = M.db
    setHidden({ _G.ChatFrameMenuButton, _G.ChatFrameChannelButton, _G.QuickJoinToastButton }, not db.showMenuBtn)
    wipe(fadeTargets)
    eachFrame(function(f, i)
        local n = "ChatFrame" .. i
        setHidden({ _G[n .. "ButtonFrame"], f.ScrollToBottomButton, f.buttonFrame, _G[n .. "ButtonFrameBottomButton"] }, not db.showScrollBtn)
        if f.GetClampRectInsets and not clamp[f] then clamp[f] = { f:GetClampRectInsets() } end
        f:SetClampRectInsets(0, 0, 0, 0)
        if db.unlock and FCF_SetLocked then pcall(FCF_SetLocked, f, nil) end
        local tab = _G[n .. "Tab"]
        if tab then
            for _, part in ipairs(TAB_ART) do suppress(_G[n .. "Tab" .. part]); suppress(tab[part]) end
            fadeTargets[#fadeTargets + 1] = { tab, "tab", f }
        end
        local bg = _G[n .. "Background"]
        if bg and bg.SetVertexColor then bg:SetVertexColor(db.bgColor[1], db.bgColor[2], db.bgColor[3]) end
        fadeTargets[#fadeTargets + 1] = { bg, "bg" }
    end)
    fadeTargets[#fadeTargets + 1] = { _G.GeneralDockManager, "tab" }
end

--- Size and font of the chat windows (0 = whatever the game uses), applied now and after the game re-docks them.
local function applySize()
    local db = M.db
    eachFrame(function(f)
        if db.frameW > 0 then f:SetWidth(db.frameW) end
        if db.frameH > 0 then f:SetHeight(db.frameH) end
        if db.fontSize > 0 and FCF_SetChatWindowFontSize then pcall(FCF_SetChatWindowFontSize, nil, f, db.fontSize) end
    end)
end

--- Main chat window against the screen edge (only x is set; y stays where it is). Absolute, so repeating it changes nothing.
local function snapToEdge()
    local f = _G.ChatFrame1
    if not (M.db.snapEdge and not M.db.showScrollBtn and f and f.GetLeft) then return end
    local l, b = f:GetLeft(), f:GetBottom()
    if not (l and b) or math.abs(l - M.db.edgeX) < 0.5 then return end
    f:ClearAllPoints()
    f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", M.db.edgeX, b)
end

--- Tab colours, size and the optional flat box / underline.
local function styleTab(tab, frame)
    local db = M.db
    local n = tab:GetName()
    local fs = tab.Text or (n and _G[n .. "Text"])
    local sel = frame == _G.SELECTED_CHAT_FRAME
    if fs and fs.SetTextColor then
        local c = sel and db.tabActive or (MouseIsOver and MouseIsOver(tab)) and db.tabHover or db.tabColor
        fs:SetTextColor(c[1], c[2], c[3])
        if db.tabSize > 0 and fs.twSize ~= db.tabSize and fs.GetFont then
            local font, _, flags = fs:GetFont()
            if font then fs:SetFont(font, db.tabSize, flags or ""); fs.twSize = db.tabSize end
        end
    end
    if db.tabStyle == "text" then
        if tab.twBg then tab.twBg:Hide(); tab.twLine:Hide() end
        return
    end
    if not tab.twBg then
        tab.twBg = tab:CreateTexture(nil, "BACKGROUND")
        tab.twBg:SetAllPoints()
        tab.twLine = tab:CreateTexture(nil, "OVERLAY")
        tab.twLine:SetHeight(2)
        tab.twLine:SetPoint("BOTTOMLEFT"); tab.twLine:SetPoint("BOTTOMRIGHT")
    end
    tab.twBg:SetShown(db.tabStyle == "flat")
    tab.twBg:SetColorTexture(0.08, 0.08, 0.08, sel and 0.9 or 0.55)
    tab.twLine:SetShown(sel)
    tab.twLine:SetColorTexture(db.tabActive[1], db.tabActive[2], db.tabActive[3], 1)
end

local function hovering()
    if not MouseIsOver then return false end
    local over = false
    eachFrame(function(f, i)
        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if (f:IsShown() and (MouseIsOver(f) or MouseIsOver(_G["ChatFrame" .. i .. "Tab"] or f)))
            or (eb and eb.HasFocus and eb:HasFocus()) then over = true end
    end)
    return over or (_G.GeneralDockManager and MouseIsOver(_G.GeneralDockManager)) or false
end

local lastCopyAlpha
function M:Tick()
    if not self.db.fade then
        if cur ~= 1 then cur = 1 end
    else
        local now = GetTime and GetTime() or 0
        if hovering() then hoverT = now end
        local target = (now - hoverT <= self.db.fadeDelay) and 1 or 0
        cur = cur + (target - cur) * 0.35
        if math.abs(cur - target) < 0.02 then cur = target end
    end
    local bg = (self.db.fade and cur or 1) * self.db.bgAlpha / 100
    for _, t in ipairs(fadeTargets) do
        local o, kind, frame = t[1], t[2], t[3]
        if o then
            if kind == "bg" then force(o, bg)
            else
                if self.db.fade then force(o, cur) elseif o.twAlpha then o.twAlpha = nil; o:SetAlpha(1) end
                if frame then styleTab(o, frame) end
            end
        end
    end
    if self.copyBtn and lastCopyAlpha ~= cur then lastCopyAlpha = cur; self.copyBtn:SetAlpha(cur) end
end

----------------------------------------------------------------------
-- Edit box: flat look, anchor, no sticky type, saved input history
----------------------------------------------------------------------
local EDIT_ART = { "Left", "Mid", "Right", "FocusLeft", "FocusMid", "FocusRight" }
local stickyOld, colorOld = {}, {}

-- This client does not recall history on plain Up/Down by itself (other chat addons do it in Lua too): browse our own
-- list on OnKeyDown. Secure commands (/cast, /ping...) never enter it: SetText would plant tainted text for a protected
-- re-send. Alt+Up/Down stays the game's own recall.
local recent = {} -- lines sent this session (and the saved ones, see M:Replay)

local function remember(t)
    if issecretvalue and issecretvalue(t) then return end
    local cmd = t:match("^(/[^%s]+)")
    if cmd and IsSecureCmd and IsSecureCmd(cmd) then return end
    if recent[#recent] == t then return end
    recent[#recent + 1] = t
    if #recent > MAX_LINES then table.remove(recent, 1) end
end

local function recall(eb, key)
    if IsAltKeyDown and IsAltKeyDown() then return end
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
    local n = #recent
    if n == 0 then return end
    local i = eb.twIdx or n + 1
    if key == "UP" then
        if i > n then eb.twTop = eb:GetText() end -- what was being typed, back on Down
        i = math.max(1, i - 1)
    else
        i = math.min(n + 1, i + 1)
    end
    eb.twIdx = i
    eb:SetText(recent[i] or eb.twTop or "")
    if eb.SetCursorPosition then eb:SetCursorPosition(#eb:GetText()) end
end

local function anchorEdit(eb)
    local f = eb and (eb.chatFrame or _G[(eb:GetName() or ""):gsub("EditBox$", "")])
    if not (M.enabled and M.db.flatEdit and f) then return end
    eb:ClearAllPoints()
    eb:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -4)
    eb:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -4)
    eb:SetHeight(24)
end

local function setupEdit()
    eachFrame(function(f, i)
        local n = "ChatFrame" .. i .. "EditBox"
        local eb = _G[n]
        if not eb then return end
        if M.db.flatEdit then
            for _, part in ipairs(EDIT_ART) do suppress(_G[n .. part]); suppress(eb[part]) end
            if not eb.twBg then
                local bg = CreateFrame("Frame", nil, eb, "BackdropTemplate")
                bg:SetAllPoints()
                bg:SetFrameLevel(math.max(0, eb:GetFrameLevel() - 1))
                Theme.ApplyBackdrop(bg, "bg", "border")
                bg:SetBackdropColor(0.08, 0.08, 0.08, 0.9)
                eb.twBg = bg
            end
            eb.twBg:Show()
            anchorEdit(eb)
        else
            for _, part in ipairs(EDIT_ART) do release(_G[n .. part]); release(eb[part]) end
            if eb.twBg then eb.twBg:Hide() end
        end
        if not eb.twHooked then
            eb.twHooked = true
            if eb.SetHistoryLines then eb:SetHistoryLines(MAX_LINES) end
            if eb.SetAltArrowKeyMode then eb:SetAltArrowKeyMode(false) end -- Up/Down browse history without Alt
            -- the game can reset the Alt requirement when the box opens: re-apply on every focus
            eb:HookScript("OnEditFocusGained", function(self)
                if M.enabled and self.SetAltArrowKeyMode then self:SetAltArrowKeyMode(false) end
            end)
            eb:HookScript("OnKeyDown", function(self, key)
                if M.enabled and (key == "UP" or key == "DOWN") then recall(self, key) end
            end)
            eb:HookScript("OnHide", function(self) self.twIdx, self.twTop = nil, nil end)
            eb:HookScript("OnTextChanged", function(self)
                local t = self:GetText()
                if t and t ~= "" then self.twLast = t end
            end)
            eb:HookScript("OnEnterPressed", function(self)
                local t = self.twLast
                self.twLast = nil
                self.twIdx = nil
                if not M.enabled or not t or not t:find("%S") then return end
                remember(t)
                if not M.db.persist then return end
                local s = M.cdb.sent
                if s[#s] == t then return end
                s[#s + 1] = t
                if #s > MAX_LINES then table.remove(s, 1) end
            end)
        end
    end)
end

local function setSticky(on)
    if not ChatTypeInfo then return end
    for t, info in pairs(ChatTypeInfo) do
        if type(info) == "table" and info.sticky ~= nil then
            if on then
                if stickyOld[t] == nil then stickyOld[t] = info.sticky end
                info.sticky = 0
            elseif stickyOld[t] ~= nil then
                info.sticky = stickyOld[t]
            end
        end
    end
    if not on then wipe(stickyOld) end
end

local function setClassColors(on)
    if not (ChatTypeInfo and SetChatColorNameByClass) then return end
    for t, info in pairs(ChatTypeInfo) do
        if type(info) == "table" then
            if on then
                if colorOld[t] == nil then colorOld[t] = info.colorNameByClass and true or false end
                pcall(SetChatColorNameByClass, t, true)
            elseif colorOld[t] ~= nil then
                pcall(SetChatColorNameByClass, t, colorOld[t])
            end
        end
    end
    if not on then wipe(colorOld) end
end

----------------------------------------------------------------------
-- Message pipeline: filter (spam, links, ping) then AddMessage wrapper (tags, stamp, history)
----------------------------------------------------------------------
local lastPing = 0
local function ping()
    local now = GetTime and GetTime() or 0
    if now - lastPing < 2 then return end
    lastPing = now
    if PlaySound then PlaySound((SOUNDKIT and SOUNDKIT.TELL_MESSAGE) or 3081) end
end

local function keywords()
    local w = C.List(M.db.pingWords)
    local me = UnitName and UnitName("player")
    if me and me ~= "" then w[#w + 1] = me end
    return w
end

local function secret(v) return issecretvalue and issecretvalue(v) end

local function linkIcon(kind, id)
    local ok, ic
    if kind == "item" then
        ok, ic = pcall(function() return select(5, GetItemInfoInstant(id)) end)
    elseif _G.C_Spell and C_Spell.GetSpellTexture then
        ok, ic = pcall(C_Spell.GetSpellTexture, id)
    elseif _G.GetSpellTexture then
        ok, ic = pcall(GetSpellTexture, id)
    end
    return ok and ic and not secret(ic) and ic or nil
end

local function levelHex(level)
    local U = CW.Modules.Get and CW.Modules.Get("UnitFrames")
    local ok, r, g, b = pcall(function() return U.LevelColor(level) end)
    if not (ok and r) then return nil end
    return format("%02x%02x%02x", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
end

local function filter(_, event, msg, author, ...)
    if not M.enabled or type(msg) ~= "string" or secret(msg) then return false end
    local db, new = M.db, msg
    if msg:find("|H", 1, true) then C.raw = msg end -- for /tw chatraw
    local mine = type(author) == "string" and not secret(author) and UnitName and author:match("^[^-]+") == UnitName("player")
    if db.spam and PUBLIC[event] and not mine and C.IsSpam(msg, C.List(db.spamList)) then return true end
    if db.urls then new = C.Linkify(new) end
    if db.richLinks then new = C.RichLinks(new, linkIcon, levelHex) end
    if db.ping and not mine then
        local a, b = C.FindKeyword(msg, keywords())
        if a then
            ping()
            if not new:find("|", 1, true) then new = new:sub(1, a - 1) .. "|cffffd100" .. new:sub(a, b) .. "|r" .. new:sub(b + 1) end
        end
    end
    if new ~= msg then return false, new, author, ... end
    return false
end

local wrapped = {}   -- frame -> original AddMessage

local function record(frame, text, r, g, b)
    local name = frame:GetName()
    if not (name and M.db.persist) then return end
    local h = M.cdb.history
    local t = h[name]
    if not t then t = {}; h[name] = t end
    t[#t + 1] = { text, r, g, b, time and time() or 0 }
    if #t > MAX_LINES then table.remove(t, 1) end
end

local wrap_all
local function wrap(frame)
    if wrapped[frame] or frame == _G.COMBATLOG then return end
    local orig = frame.AddMessage
    if not orig then return end
    wrapped[frame] = orig
    frame.AddMessage = function(self, text, r, g, b, ...)
        C.seen = (C.seen or 0) + 1
        if type(text) == "string" and not secret(text) and text:find("|H", 1, true) then C.shown = text end
        if M.enabled and type(text) == "string" and not secret(text) then
            if M.db.abbrev then text = C.Abbrev(text) end
            record(self, text, r, g, b)
            text = C.Stamp(text, time and time() or 0, M.db.stamp, M.db.stampSeconds)
        end
        return orig(self, text, r, g, b, ...)
    end
end

wrap_all = function() eachFrame(wrap) end

--- Put back the saved lines (marked with a grey ») straight through the original AddMessage: no stamp, not recorded again.
function M:Replay()
    local prev = self.prev
    self.prev = nil
    if not prev then return end
    for name, lines in pairs(prev) do
        local f, orig = _G[name], nil
        orig = f and wrapped[f]
        if orig and #lines > 0 then
            for _, ln in ipairs(lines) do
                orig(f, "|cff808080»|r " .. ln[1], ln[2] or 1, ln[3] or 1, ln[4] or 1)
            end
            orig(f, "|cff808080» " .. L["previous session"] .. "|r", 0.5, 0.5, 0.5)
        end
    end
    local sent = self.cdb.sent
    for _, t in ipairs(sent) do remember(t) end
    eachFrame(function(_, i)
        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if eb and eb.AddHistoryLine then for _, t in ipairs(sent) do eb:AddHistoryLine(t) end end
    end)
end

----------------------------------------------------------------------
-- Copy: URL pop-up and a window with the text of a chat window
----------------------------------------------------------------------
-- no `StaticPopupDialogs = StaticPopupDialogs or {}`: assigning the global taints it for every addon (taint.log)
StaticPopupDialogs["TEMPEREDWORKS_CHAT_URL"] = {
    text = L["Copy the link with Ctrl+C:"],
    button1 = CLOSE or "Close",
    hasEditBox = true,
    editBoxWidth = 320,
    OnShow = function(self, url)
        local eb = self.editBox or self.EditBox
        eb:SetText(url or ""); eb:SetFocus(); eb:HighlightText()
    end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
    EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

if hooksecurefunc and SetItemRef then
    hooksecurefunc("SetItemRef", function(link)
        local url = M.enabled and type(link) == "string" and link:match("^url:(.+)$")
        if url and StaticPopup_Show then StaticPopup_Show("TEMPEREDWORKS_CHAT_URL", nil, nil, url) end
    end)
end

--- Plain text of a chat window's recorded lines (timestamped), oldest first.
function C.Transcript(name, mode, secs, colors)
    local out = {}
    for _, ln in ipairs(M.cdb.history[name] or {}) do
        local line = C.Stamp(ln[1], ln[5], mode == "off" and "24" or mode, secs)
        out[#out + 1] = colors and C.Colorize(C.Plain(line), ln[2], ln[3], ln[4]) or C.Strip(line)
    end
    return concat(out, "\n")
end

--- Text of what the chat window shows right now (its own lines, already stamped); falls back to the recorded history.
function C.FrameText(frame, colors)
    local out = {}
    if frame and frame.GetNumMessages and frame.GetMessageInfo then
        for i = 1, frame:GetNumMessages() do
            local ok, text, r, g, b = pcall(frame.GetMessageInfo, frame, i)
            if ok and type(text) == "string" and text ~= "" and not secret(text) then
                out[#out + 1] = colors and C.Colorize(C.Plain(text), r, g, b) or C.Strip(text)
            end
        end
    end
    return concat(out, "\n")
end

local copyFrame
function M:ShowCopy()
    local f = SELECTED_CHAT_FRAME or _G.ChatFrame1
    local name = f and f:GetName() or "ChatFrame1"
    if not copyFrame then
        copyFrame = CreateFrame("Frame", "TemperedWorksChatCopy", UIParent, "BackdropTemplate")
        copyFrame:SetSize(520, 360)
        copyFrame:SetPoint("CENTER")
        copyFrame:SetFrameStrata("DIALOG")
        copyFrame:SetMovable(true); copyFrame:EnableMouse(true)
        copyFrame:RegisterForDrag("LeftButton")
        copyFrame:SetScript("OnDragStart", copyFrame.StartMoving)
        copyFrame:SetScript("OnDragStop", copyFrame.StopMovingOrSizing)
        Theme.Surface(copyFrame, "bg", "border")
        local close = Theme.CreateIconButton(copyFrame, 20, "x", L["Close"], "common-icon-redx")
        close:SetPoint("TOPRIGHT", -6, -6)
        close:SetScript("OnClick", function() copyFrame:Hide() end)
        copyFrame.title = Theme.CreateFontString(copyFrame, 14, "goldBright")
        copyFrame.title:SetPoint("TOPLEFT", 14, -12)
        copyFrame.title:SetText(L["Copy chat"])
        local find = Theme.CreateEditBox(copyFrame, 160, 20)
        find:SetPoint("TOPRIGHT", -34, -9)
        find:SetAutoFocus(false)
        find:SetScript("OnTextChanged", function(self2) if copyFrame.refill then copyFrame.refill(self2:GetText()) end end)
        find:SetScript("OnEscapePressed", function(self2) self2:SetText(""); self2:ClearFocus() end)
        copyFrame.find = find
        local hint = Theme.CreateFontString(copyFrame, 11, "muted")
        hint:SetPoint("RIGHT", find, "LEFT", -6, 0)
        hint:SetText(L["Search"])
        -- same construction as the import box of the admin view (a plain ScrollFrame), scrolled with the mouse wheel
        local sf = CreateFrame("ScrollFrame", nil, copyFrame)
        sf:SetPoint("TOPLEFT", 14, -38); sf:SetPoint("BOTTOMRIGHT", -14, 14)
        sf:SetFrameLevel(copyFrame:GetFrameLevel() + 2)
        sf:EnableMouseWheel(true)
        sf:SetScript("OnMouseWheel", function(self, delta)
            local max = self:GetVerticalScrollRange() or 0
            self:SetVerticalScroll(math.min(max, math.max(0, (self:GetVerticalScroll() or 0) - delta * 45)))
        end)
        local eb = CreateFrame("EditBox", nil, sf)
        eb:SetMultiLine(true); eb:SetAutoFocus(false)
        if ChatFontNormal then eb:SetFontObject(ChatFontNormal) else eb:SetFont(STANDARD_TEXT_FONT, 12, "") end
        eb:SetTextColor(1, 1, 1, 1)
        eb:SetMaxLetters(0); eb:SetMaxBytes(0) -- 0 = no limit (a limit would cut the text, even in the middle of an accented letter)
        eb:SetWidth(490)
        eb:SetHeight(300)
        eb:SetScript("OnEscapePressed", function() copyFrame:Hide() end)
        sf:SetScrollChild(eb)
        copyFrame.edit = eb
        Theme.CloseOnEscape(copyFrame)
    end
    -- our own record first (it is what we know is filled); the window's own lines when the record is empty
    local text = C.Transcript(name, self.db.stamp, self.db.stampSeconds, self.db.copyColors)
    if text == "" then text = C.FrameText(f, self.db.copyColors) end
    if text == "" then -- say why instead of showing an empty box
        local live = f and f.GetNumMessages and f:GetNumMessages() or 0
        text = format(L["Nothing to copy (lines in the window: %d, recorded: %d, intercepted: %d, wrapped: %s)."],
            live, #(M.cdb.history[name] or {}), C.seen or 0, tostring(wrapped[f] ~= nil))
    end
    local full = text
    copyFrame.refill = nil
    copyFrame.find:SetText("")
    local _, nl = text:gsub("\n", "")
    copyFrame.edit:SetText(text)
    copyFrame.stage = "colours"
    if text ~= "" and (copyFrame.edit:GetText() or "") == "" then -- the box refused the escape codes: plain text then
        text = C.Strip(text)
        copyFrame.edit:SetText(text)
        copyFrame.stage = "plain"
    end
    copyFrame.edit:SetHeight(math.max(300, (nl + 2) * 15)) -- a multi-line box keeps the height it was given: without it the text is clipped away
    copyFrame.refill = function(q) -- only the lines holding the search word (plain, case-insensitive)
        local shown, count = full, nl
        if q and q ~= "" then
            local keep, lq = {}, lower(q)
            for line in full:gmatch("[^\n]+") do
                if lower(C.Strip(line)):find(lq, 1, true) then keep[#keep + 1] = line end
            end
            shown, count = concat(keep, "\n"), #keep
        end
        copyFrame.edit:SetText(shown)
        copyFrame.edit:SetHeight(math.max(300, (count + 2) * 15))
    end
    copyFrame:Show()
    copyFrame.edit:SetFocus(); copyFrame.edit:HighlightText()
    -- newest lines are at the bottom: scroll there once the box has its size (the range is only known after layout)
    local function toBottom()
        local sf = copyFrame.edit:GetParent()
        sf:SetVerticalScroll(sf:GetVerticalScrollRange() or 0)
    end
    toBottom()
    if C_Timer then C_Timer.After(0, toBottom); C_Timer.After(0.1, toBottom) end
    if self.debugCopy and C_Timer then -- /tw chat debug: what the box really holds
        C_Timer.After(0.2, function()
            local e, sf = copyFrame.edit, copyFrame.edit:GetParent()
            print(format("TW copy [" .. tostring(copyFrame.stage) .. "]: text %d chars, box text %d, maxLetters %s, maxBytes %s, box %sx%s, visible %s, scroll area %sx%s",
                #text, #(e:GetText() or ""), tostring(e.GetMaxLetters and e:GetMaxLetters()), tostring(e.GetMaxBytes and e:GetMaxBytes()),
                tostring(e:GetWidth()), tostring(e:GetHeight()), tostring(e:IsVisible()), tostring(sf:GetWidth()), tostring(sf:GetHeight())))
        end)
    end
end

----------------------------------------------------------------------
-- Standard tabs and the saved layout
----------------------------------------------------------------------
local TAB_SET = {
    { L["Guild"], { "GUILD", "OFFICER", "GUILD_ACHIEVEMENT" } },
    { L["Whispers"], { "WHISPER", "BN_WHISPER" } },
    { L["Group"], { "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER" } },
}

local function hasWindow(name)
    for i = 1, maxWindows() do
        local n = GetChatWindowInfo and GetChatWindowInfo(i)
        if n == name then return true end
    end
end

--- /tw chat tabs: one window each for guild, whispers and group chat (the ones that already exist are left alone).
function M:MakeTabs(say)
    if not (FCF_OpenNewWindow and ChatFrame_RemoveAllMessageGroups and ChatFrame_AddMessageGroup) then say(L["This client has no chat window API for this."]) return end
    local n = 0
    for _, def in ipairs(TAB_SET) do
        if not hasWindow(def[1]) then
            local ok, f = pcall(FCF_OpenNewWindow, def[1])
            if ok and f then
                pcall(ChatFrame_RemoveAllMessageGroups, f)
                for _, g in ipairs(def[2]) do pcall(ChatFrame_AddMessageGroup, f, g) end
                n = n + 1
            end
        end
    end
    wrap_all()
    say(format(L["%d chat tab(s) created."], n))
end

--- Position and size of every shown chat window, as one string ("ChatFrame1,BOTTOMLEFT,BOTTOMLEFT,10,20,400,200;...").
function M:SaveLayout()
    local out = {}
    eachFrame(function(f, i)
        local point, rel, relPoint, x, y = f:GetPoint(1)
        if f:IsShown() and point and (rel == UIParent or rel == nil) then
            out[#out + 1] = format("ChatFrame%d,%s,%s,%d,%d,%d,%d", i, point, relPoint, floor((x or 0) + 0.5), floor((y or 0) + 0.5),
                floor(f:GetWidth() + 0.5), floor(f:GetHeight() + 0.5))
        end
    end)
    self.db.layout = concat(out, ";")
    return #out
end

function M:ApplyLayout()
    local n = 0
    for entry in (self.db.layout or ""):gmatch("[^;]+") do
        local name, point, relPoint, x, y, w, h = entry:match("^(ChatFrame%d+),(%a+),(%a+),(%-?%d+),(%-?%d+),(%d+),(%d+)$")
        local f = name and _G[name]
        if f and f:IsShown() then
            f:ClearAllPoints()
            f:SetPoint(point, UIParent, relPoint, tonumber(x), tonumber(y))
            f:SetSize(tonumber(w), tonumber(h))
            if FCF_SavePositionAndDimensions then pcall(FCF_SavePositionAndDimensions, f) end
            n = n + 1
        end
    end
    return n
end

CW.Modules.RegisterCommand(M, "chat", function(self, arg, _, say)
    arg = arg or ""
    if arg == "debug" then self.debugCopy = true end
    if arg == "tabs" then self:MakeTabs(say) return end
    if arg == "layout save" then say(format(L["Chat layout saved (%d window(s))."], self:SaveLayout())) return end
    if arg == "layout" or arg == "layout apply" then say(format(L["Chat layout applied (%d window(s))."], self:ApplyLayout())) return end
    if arg == "copy" or arg == "debug" or arg == "" then self:ShowCopy() end
end)

----------------------------------------------------------------------
-- Lifecycle
----------------------------------------------------------------------
local filtersOn = false
local function setFilters(on)
    if on == filtersOn or not (ChatFrame_AddMessageEventFilter and ChatFrame_RemoveMessageEventFilter) then return end
    filtersOn = on
    for _, e in ipairs(FILTERED) do
        (on and ChatFrame_AddMessageEventFilter or ChatFrame_RemoveMessageEventFilter)(e, filter)
    end
end

-- The game's own timestamps would double ours: switched off while ours are on, put back afterwards.
local function blizzardStamps()
    if not (GetCVar and SetCVar) then return end
    local db = M.db
    local ours = M.enabled and db.stamp ~= "off"
    if ours then
        local cv = GetCVar("showTimestamps")
        if cv and cv ~= "none" then db.stampBackup = cv; pcall(SetCVar, "showTimestamps", "none") end
        if _G.CHAT_TIMESTAMP_FORMAT then db.stampBackupFmt = _G.CHAT_TIMESTAMP_FORMAT; _G.CHAT_TIMESTAMP_FORMAT = nil end
    else
        if db.stampBackup then pcall(SetCVar, "showTimestamps", db.stampBackup); db.stampBackup = nil end
        if db.stampBackupFmt then _G.CHAT_TIMESTAMP_FORMAT = db.stampBackupFmt; db.stampBackupFmt = nil end
    end
end

local hooked
function M:Apply()
    blizzardStamps()
    setupFrames()
    applySize()
    snapToEdge()
    setupEdit()
    setSticky(self.db.noSticky)
    setClassColors(self.db.classColors)
    if not self.copyBtn and _G.ChatFrame1 then
        local b = Theme.CreateIconButton(_G.ChatFrame1, 18, "c", L["Copy chat"], "chat-icon")
        b:SetPoint("TOPRIGHT", _G.ChatFrame1, "TOPRIGHT", -2, -2)
        b:SetScript("OnClick", function() M:ShowCopy() end)
        self.copyBtn = b
    end
    if self.copyBtn then self.copyBtn:Show() end
end

function M:OnEnable()
    if not self.prev then -- saved lines of the previous session, taken before this session adds its own
        local snap = {}
        for name, lines in pairs(self.cdb.history) do snap[name] = { unpack(lines) } end
        self.prev = self.db.persist and snap or nil
    end
    eachFrame(wrap)
    setFilters(true)
    self:Apply()
    if not hooked and hooksecurefunc then
        hooked = true
        if ChatEdit_ActivateChat then hooksecurefunc("ChatEdit_ActivateChat", anchorEdit) end
        if ChatEdit_UpdateHeader then hooksecurefunc("ChatEdit_UpdateHeader", anchorEdit) end
        if FCF_DockUpdate then hooksecurefunc("FCF_DockUpdate", function() if M.enabled then applySize() end end) end
    end
end

function M:OnDisable()
    blizzardStamps()
    setFilters(false)
    setSticky(false)
    setClassColors(false)
    restoreAll()
    for f, c in pairs(clamp) do f:SetClampRectInsets(unpack(c)) end
    eachFrame(function(_, i)
        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if eb and eb.twBg then eb.twBg:Hide() end
    end)
    if self.copyBtn then self.copyBtn:Hide() end
end

function M:OnOption() if self.enabled then self:Apply() end end

M:On("PLAYER_ENTERING_WORLD", function(self, _, initial, reloading)
    if initial or reloading then
        applySize(); snapToEdge(); self:Replay()
        if self.db.applyLayout and self.db.layout ~= "" then self:ApplyLayout() end
    end -- frames have their final place by now
end)
M:Every(0.05, function(self) self:Tick() end)

--- /tw chatraw: the last line with a link, as the game gave it to the filter and as it reached the chat window (| written ||):
--- shows whether a quest or item link arrives intact or already stripped.
CW.Modules.RegisterCommand(M, "chatraw", function(_, _, _, say)
    local function esc(t) return t and (t:gsub("|", "||")) or "none yet: send or receive a line with a link first" end
    say("filter: " .. esc(C.raw))
    say("window: " .. esc(C.shown))
end)
