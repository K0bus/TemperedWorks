local ADDON_NAME, CW = ...
local L = CW.L

-- Fishing mode's chat: the game's chat fades out with the rest of the interface, so the messages that matter (whispers,
-- group, guild, say / yell, and optionally the public channels) show here, a few clean lines that fade after a while.
-- The game's input line is untouched: Enter still opens it to answer. Events come from the FishingMode part (mod:On).

local Theme, HUD = CW.Theme, CW.HUD
local format = string.format

local FC = { lines = {} }
CW.FishingChat = FC

local W, LINE_GAP = 340, 5

-- event -> ChatTypeInfo key and kind (for the filters)
FC.EVENTS = {
    CHAT_MSG_WHISPER = { "WHISPER", "whisper" }, CHAT_MSG_WHISPER_INFORM = { "WHISPER_INFORM", "whisper" },
    CHAT_MSG_BN_WHISPER = { "BN_WHISPER", "whisper" }, CHAT_MSG_BN_WHISPER_INFORM = { "BN_WHISPER_INFORM", "whisper" },
    CHAT_MSG_PARTY = { "PARTY", "group" }, CHAT_MSG_PARTY_LEADER = { "PARTY_LEADER", "group" },
    CHAT_MSG_RAID = { "RAID", "group" }, CHAT_MSG_RAID_LEADER = { "RAID_LEADER", "group" },
    CHAT_MSG_RAID_WARNING = { "RAID_WARNING", "group" },
    CHAT_MSG_GUILD = { "GUILD", "guild" }, CHAT_MSG_OFFICER = { "OFFICER", "guild" },
    CHAT_MSG_SAY = { "SAY", "say" }, CHAT_MSG_YELL = { "YELL", "say" }, CHAT_MSG_EMOTE = { "EMOTE", "say" },
    CHAT_MSG_CHANNEL = { "CHANNEL", "channel" },
}

--- Pure: does the options `db` want messages of `kind`?
function FC.Wants(db, kind)
    if kind == "whisper" then return db.chatWhisper ~= false end
    if kind == "group" then return db.chatGroup ~= false end
    if kind == "guild" then return db.chatGuild ~= false end
    if kind == "say" then return db.chatSay ~= false end
    if kind == "channel" then return db.chatChannels == true end
    return false
end

local function short(name)
    if type(name) ~= "string" then return "?" end
    if Ambiguate then
        local ok, s = pcall(Ambiguate, name, "short")
        if ok and s then return s end
    end
    return (name:gsub("%-.*$", ""))
end
-- character names hold no space or dash: what follows is the realm, however the client joins it
local function bare(name) return (short(name):match("^[^%s%-]+")) or short(name) end

local function classColored(name, guid)
    if guid and GetPlayerInfoByGUID and RAID_CLASS_COLORS then
        local ok, _, class = pcall(GetPlayerInfoByGUID, guid)
        local c = ok and class and RAID_CLASS_COLORS[class]
        if c then return format("|cff%02x%02x%02x%s|r", c.r * 255, c.g * 255, c.b * 255, name) end
    end
    return name
end

--- Pure: the parts of one line: `who` (name, class coloured), `text` (the message), `tag` (a short muted prefix or nil).
function FC.Format(event, msg, author, chan, guid)
    local who = classColored(bare(author), guid)
    if event == "CHAT_MSG_WHISPER_INFORM" or event == "CHAT_MSG_BN_WHISPER_INFORM" then
        return { tag = L["to"], who = who, text = msg }
    elseif event == "CHAT_MSG_EMOTE" then
        return { who = who, text = msg, emote = true }
    elseif event == "CHAT_MSG_CHANNEL" and chan then
        return { tag = tostring(chan), who = who, text = msg }
    end
    local tag = ({ CHAT_MSG_PARTY = L["Party"], CHAT_MSG_PARTY_LEADER = L["Party"], CHAT_MSG_RAID = L["Raid"],
        CHAT_MSG_RAID_LEADER = L["Raid"], CHAT_MSG_RAID_WARNING = L["Raid"], CHAT_MSG_GUILD = L["Guild"], CHAT_MSG_OFFICER = L["Officer"] })[event]
    return { tag = tag, who = who, text = msg }
end

--- Pure: one line as shown: muted tag, name, then the message (an emote reads as a sentence).
function FC.LineText(p, mutedHex, textHex)
    local head = (p.tag and (mutedHex .. p.tag .. "|r  ") or "") .. p.who
    if p.emote then return head .. " " .. textHex .. p.text .. "|r" end
    return head .. "  " .. textHex .. p.text .. "|r"
end

local function colorOf(key, chan)
    local info = ChatTypeInfo and (ChatTypeInfo[key .. (chan and tostring(chan) or "")] or ChatTypeInfo[key])
    if info and info.r then return info.r, info.g, info.b end
    return Theme.Color("text")
end

----------------------------------------------------------------------
-- View
----------------------------------------------------------------------
function FC:Build()
    if self.frame then return self.frame end
    local f = HUD.Create("fishingChat", { w = W, h = 120, point = "BOTTOMLEFT", x = 40, y = 200, label = L["Fishing chat"], panel = false })
    f.rows = {}
    f:Hide()
    self.frame = f
    return f
end

-- a line: a 2 px bar in the channel's colour, then the text (no box: the lines sit on the world with a soft shadow)
local function row(f, i)
    local r = f.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, f)
    r.bar = r:CreateTexture(nil, "ARTWORK")
    r.bar:SetTexture(Theme.WHITE)
    r.bar:SetWidth(2)
    r.bar:SetPoint("TOPLEFT", 0, -1)
    r.bar:SetPoint("BOTTOMLEFT", 0, 1)
    r.text = Theme.CreateFontString(r, 12, "text")
    r.text:SetPoint("TOPLEFT", 9, 0)
    r.text:SetWidth(W - 9)
    r.text:SetJustifyV("TOP")
    r.text:SetWordWrap(true)
    r.text:SetShadowOffset(1, -1)
    r.text:SetShadowColor(0, 0, 0, 0.95)
    r:SetWidth(W)
    f.rows[i] = r
    return r
end

--- Lay the lines out from the bottom; lines older than the fade time disappear.
function FC:Render()
    local f, M = self.frame, CW.Fishing
    if not (f and M) then return end
    local db, now = M.db, GetTime()
    local max, fade = db.chatLines or 6, db.chatFade or 60
    local shown, y = 0, 0
    for i = #self.lines, 1, -1 do
        local e = self.lines[i]
        local age = now - e.t
        if shown >= max or (fade > 0 and age > fade) then break end
        shown = shown + 1
        local r = row(f, shown)
        r.text:SetText(e.text)
        local h = math.max(14, (r.text:GetStringHeight() or 12) + 2)
        r:SetHeight(h)
        r:ClearAllPoints()
        r:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, y)
        r.bar:SetVertexColor(e.r, e.g, e.b)
        r:SetAlpha((fade > 0 and age > fade - 5) and math.max(0, (fade - age) / 5) or 1)
        r:Show()
        y = y + h + LINE_GAP
    end
    for i = shown + 1, #f.rows do f.rows[i]:Hide() end
    f:SetHeight(math.max(30, y - LINE_GAP))
end

--- Shown in fishing mode, with the option, when the game's chat is faded.
function FC:Want()
    local M, FM = CW.Fishing, CW.FishingMode
    return M and FM and FM.active and M.db.chatFeed and not M.db.keepChat and true or false
end

-- The game's input line: invisible in fishing mode until you press Enter, back as it was when the mode ends.
local hookedEB
local function editBoxes()
    local out = {}
    for i = 1, (NUM_CHAT_WINDOWS or 1) do
        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if eb and eb.SetAlpha then out[#out + 1] = eb end
    end
    return out
end
local function quiet(eb)
    local focus = eb.HasFocus and eb:HasFocus()
    if FC.inputHidden and not focus then eb:SetAlpha(0) else eb:SetAlpha(eb.twAlpha or 1) end
end

function FC:HideInput(on)
    if on == (self.inputHidden or false) then return end
    for _, eb in ipairs(editBoxes()) do
        if on then
            eb.twAlpha = eb:GetAlpha()
            if not hookedEB and eb.HookScript then
                eb:HookScript("OnEditFocusGained", quiet)
                eb:HookScript("OnEditFocusLost", quiet)
            end
        end
    end
    hookedEB = true
    self.inputHidden = on or nil
    for _, eb in ipairs(editBoxes()) do quiet(eb) end
end

function FC:Sync()
    local want = self:Want()
    self:HideInput(want)
    if want then self:Build() end
    if not self.frame then return end
    if want then self:Render() end
    if want ~= self.frame:IsShown() then self.frame:SetShown(want) end
end

--- A chat event (from the FishingMode part). Kept even while hidden: entering the mode shows the last lines.
function FC:Add(event, msg, author, chan, guid)
    local def = FC.EVENTS[event]
    local M = CW.Fishing
    if not (def and M and FC.Wants(M.db, def[2])) then return end
    if type(msg) ~= "string" or (issecretvalue and (issecretvalue(msg) or issecretvalue(author))) then return end
    local r, g, b = colorOf(def[1], event == "CHAT_MSG_CHANNEL" and chan or nil)
    local text = FC.LineText(FC.Format(event, msg, author, chan, guid), Theme.Hex("muted"), Theme.Hex("text"))
    self.lines[#self.lines + 1] = { text = text, r = r, g = g, b = b, t = GetTime() }
    while #self.lines > 30 do table.remove(self.lines, 1) end
    if self.frame and self.frame:IsShown() then self:Render() end
end
