local ADDON_NAME, CW = ...
local L = CW.L

-- Tooltip: restyles the game's tooltips like TemperedWorks's own widgets (same fill and amber hairline as the HUD), tints the
-- border by item quality / unit, and offers the usual customisations (fonts, health bar, anchor, scale, IDs).
-- The tooltip's lines and layout stay the client's; the game's own fill is made transparent, never hidden.
local Theme = CW.Theme
local pcall, pairs, ipairs, select, type = pcall, pairs, ipairs, select, type

local T = {}
CW.TooltipSkin = T -- (CW.Tooltip is the addon's own tooltip helpers, UI/Tooltips.lua)

local NAMES = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }

local FONTS = {
    serif = { L["Serif (Morpheus)"], "Fonts\\MORPHEUS.TTF" },
    skurri = { L["Skurri"], "Fonts\\SKURRI.TTF" },
    friz = { L["Friz Quadrata"], "Fonts\\FRIZQT__.TTF" },
    arial = { L["Arial Narrow"], "Fonts\\ARIALN.TTF" },
}
local fontChoices = { { "default", L["Game default"] } }
for _, k in ipairs({ "serif", "skurri", "friz", "arial" }) do fontChoices[#fontChoices + 1] = { k, FONTS[k][1] } end

local A, TX, U, P = L["Appearance"], L["Text"], L["Unit tooltips"], L["Position"]
local M = CW.Modules.Register("Tooltip", {
    category = "interface",
    title = L["Tooltips"],
    desc = L["TemperedWorks look for the game's tooltips (same fill and amber border as the widgets), with many display options, and price and farm lines on item tooltips."],
    icon = "star",
    default = false,
    -- three parts, each with its switch: look (this file), price (PriceTip.lua), farm (Farm.lua)
    subpages = {
        { title = L["Prices"], icon = "coin_gold", groups = { L["Lines"] }, desc = L["Item tooltips show the auction price, the vendor price and what selling nets after the cut."] },
        { title = L["Farm"], icon = "pin", groups = { L["Tooltip"], L["World map"] }, desc = L["Item tooltips tell where to farm a crafting material: creatures near your level that drop it and the nodes it comes from."] },
    },
    defaults = { look = true, price = false, farm = false, auction = true, vendor = true, best = true, rows = 3, slack = 4,
        pinMobs = true, pinElites = false, pinNodes = false, skin = true, bgOpacity = 90, quality = true, unitColor = "class", scale = 100,
        customFont = false, font = "default", headerSize = 14, textSize = 12, outline = false, colorName = true,
        hideHealthBar = false, hideInCombat = false, ids = false,
        anchor = "default", offsetX = 0, offsetY = 0 },
    options = {
        { key = "look", basic = true, group = A, type = "check", label = L["Restyle the tooltips"], hint = L["The style, text, unit and position options of this page apply only while this is on."] },
        { key = "skin", basic = true, group = A, type = "check", label = L["TemperedWorks style"], hint = L["Dark rounded background and amber hairline border instead of the game's default."] },
        { key = "bgOpacity", basic = true, group = A, type = "number", min = 30, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["How opaque the tooltip background is."] },
        { key = "quality", basic = true, group = A, type = "check", label = L["Item quality border"], hint = L["Border in the item's quality colour."] },
        { key = "unitColor", group = A, type = "choice", label = L["Unit border"], hint = L["Border colour on units: class colour (players), reaction colour (hostile, neutral, friendly), or none."],
            choices = { { "class", L["Class"] }, { "reaction", L["Reaction"] }, { "off", L["Off"] } } },
        { key = "scale", basic = true, group = A, type = "number", min = 70, max = 150, step = 5, label = L["Tooltip size (%)"], hint = L["Scale of the tooltips."] },
        { key = "customFont", group = TX, type = "check", label = L["Custom text"], hint = L["Use the font, sizes and outline below instead of the game's."] },
        { key = "font", group = TX, type = "choice", choices = fontChoices, label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
        { key = "headerSize", group = TX, type = "number", min = 10, max = 24, step = 1, label = L["Title size"], hint = L["Size of the first line (name)."] },
        { key = "textSize", group = TX, type = "number", min = 8, max = 20, step = 1, label = L["Text size"], hint = L["Size of the other lines; small lines are two points smaller."] },
        { key = "outline", group = TX, type = "check", label = L["Text outline"], hint = L["Draw an outline around the text."] },
        { key = "colorName", group = U, type = "check", label = L["Colour the name"], hint = L["Colour the name line of a unit like its border."] },
        { key = "hideHealthBar", basic = true, group = U, type = "check", label = L["Hide the health bar"], hint = L["Remove the green health bar under a unit's tooltip."] },
        { key = "hideInCombat", group = U, type = "check", label = L["Hide in combat"], hint = L["World tooltips (units, objects under the mouse) are not shown while you fight."] },
        { key = "ids", basic = true, group = U, type = "check", label = L["Show IDs"], hint = L["Add the item or spell ID at the bottom of its tooltip."] },
        { key = "anchor", basic = true, group = P, type = "choice", label = L["Anchor"], hint = L["Where world tooltips appear: screen corner, on the cursor, or beside it."],
            choices = { { "default", L["Screen corner"] }, { "cursor", L["On the cursor"] }, { "cursorRight", L["Beside the cursor"] } } },
        { key = "offsetX", group = P, type = "number", min = -200, max = 200, step = 5, label = L["Horizontal offset"], hint = L["Shift from the cursor (cursor anchors only)."] },
        { key = "offsetY", group = P, type = "number", min = -200, max = 200, step = 5, label = L["Vertical offset"], hint = L["Shift from the cursor (cursor anchors only)."] },
        { key = "price", basic = true, group = L["Lines"], type = "check", label = L["Price lines"], hint = L["Add the prices to item tooltips."] },
        { key = "auction", basic = true, group = L["Lines"], type = "check", label = L["Auction price"], hint = L["The auction price estimate (needs Auctionator)."] },
        { key = "vendor", basic = true, group = L["Lines"], type = "check", label = L["Vendor price"], hint = L["What a vendor pays for one."] },
        { key = "best", basic = true, group = L["Lines"], type = "check", label = L["Best way to sell"], hint = L["Auction (after the cut) or vendor, whichever pays more."] },
        { key = "farm", basic = true, group = L["Tooltip"], type = "check", label = L["Farm hints"], hint = L["Item tooltips and the world map tell where to farm crafting materials."] },
        { key = "rows", basic = true, group = L["Tooltip"], type = "number", min = 1, max = 6, step = 1, label = L["Creatures listed"], hint = L["How many creatures the item tooltip lists."] },
        { key = "slack", group = L["Tooltip"], type = "number", min = 0, max = 10, step = 1, label = L["Level margin"], hint = L["A creature is listed when its level is at most this far from yours."] },
        { key = "pinMobs", basic = true, group = L["World map"], type = "check", label = L["Creatures at your level"], hint = L["Areas of the world map where creatures near your level spawn (approximate centre, not exact spots)."] },
        { key = "pinElites", group = L["World map"], type = "check", label = L["Elites and rares"], hint = L["Areas where elites and rare creatures of the zone's level band spawn."] },
        { key = "pinNodes", group = L["World map"], type = "check", label = L["Herbs and ore"], hint = L["Areas where the crafting materials' nodes (herbs, ore...) are most common."] },
    },
})
T.mod = M
local look = M:Part("look") -- the restyle: every handler below runs while the module AND this switch are on
T.look = look

local function rgb(c, d1, d2, d3)
    if type(c) ~= "table" then return d1, d2, d3 end
    return c.r or c[1] or d1, c.g or c[2] or d2, c.b or c[3] or d3
end

--- Pure: colour (r, g, b) of a unit by `mode` ("class" = players only, "reaction" = everyone), nil for none.
function T.UnitTint(unit, mode)
    if not unit or (issecretvalue and issecretvalue(unit)) or mode == "off" or not UnitExists or not UnitExists(unit) then return nil end
    if UnitIsPlayer and UnitIsPlayer(unit) and mode == "class" then
        local _, class = UnitClass(unit)
        local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if c then return c.r, c.g, c.b end
        return nil
    end
    if mode ~= "reaction" then return nil end
    local r = UnitReaction and UnitReaction("player", unit)
    if not r then return nil end
    return Theme.Color(r <= 2 and "remaining" or r == 3 and "orange" or r == 4 and "yellow" or "green")
end

--- Border colour for what the tooltip shows (item quality, else unit), or nil for the plain amber border.
function T.ItemLink(tip, data)
    local ok, _, link = pcall(tip.GetItem, tip)
    if ok and link then return link end
    if data and data.hyperlink then return data.hyperlink end
    local d = tip.GetTooltipData and select(2, pcall(tip.GetTooltipData, tip))
    return type(d) == "table" and d.hyperlink or nil
end

--- Item quality colour of what the tooltip shows. Tries, in order: the link's colour code, GetItemInfo, the quality by item ID,
--- then the colour of the tooltip's own title line (the game already tints it by quality).
function T.QualityColor(link, tip)
    if type(link) ~= "string" then return nil end
    local r, g, b = link:match("|c%x%x(%x%x)(%x%x)(%x%x)")
    if r then return tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255 end
    local q = GetItemInfo and select(3, GetItemInfo(link))
    if not q and C_Item and C_Item.GetItemQualityByID then
        local id = tonumber(link:match("item:(%d+)"))
        q = id and C_Item.GetItemQualityByID(id)
    end
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c then return c.r, c.g, c.b end
    local name = tip and tip.GetName and tip:GetName()
    local line = name and _G[name .. "TextLeft1"]
    if line and line.GetTextColor then
        local lr, lg, lb = line:GetTextColor()
        if type(lr) == "number" then return lr, lg, lb end
    end
end

function T.BorderFor(tip, db, data)
    if db.quality then
        local r, g, b = T.QualityColor(T.ItemLink(tip, data), tip)
        if r then return r, g, b end
    end
    local ok, _, unit = pcall(tip.GetUnit, tip)
    if ok then return T.UnitTint(unit, db.unitColor) end
end

----------------------------------------------------------------------
-- Skin
----------------------------------------------------------------------
local skins = setmetatable({}, { __mode = "k" })
local function skinOf(tip)
    local s = skins[tip]
    if s == nil and Theme.CanSlice() then
        s = { fill = Theme.Slice(tip, Theme.Art.hudBg, 12, "BACKGROUND", -6),
              edge = Theme.Slice(tip, Theme.Art.hudBorder, 12, "BACKGROUND", -5),
              glow = Theme.Slice(tip, Theme.Art.hudBorder, 12, "BACKGROUND", -4) }
        s.glow:SetBlendMode("ADD") -- second tinted pass: brings the greyed amber art back to full brightness
    end
    skins[tip] = s or false
    return s or nil
end

-- The game's own fill/border: transparent while our skin is up, back to the defaults otherwise.
local function gameLook(tip, hidden, br, bg, bb)
    local ns = tip.NineSlice
    if ns and ns.SetAlpha then
        ns:SetAlpha(hidden and 0 or 1)
        if br and ns.SetBorderColor then ns:SetBorderColor(br, bg, bb, 1) end
    elseif tip.SetBackdropColor then
        if hidden then
            tip:SetBackdropColor(0, 0, 0, 0); tip:SetBackdropBorderColor(0, 0, 0, 0)
        else
            local fr, fg, fb = rgb(_G.TOOLTIP_DEFAULT_BACKGROUND_COLOR, 0.09, 0.09, 0.19)
            local er, eg, eb = rgb(br and { br, bg, bb } or _G.TOOLTIP_DEFAULT_COLOR, 1, 1, 1)
            tip:SetBackdropColor(fr, fg, fb, 1); tip:SetBackdropBorderColor(er, eg, eb, 1)
        end
    end
end

local function showSkin(s, on)
    if s then s.fill:SetShown(on); s.edge:SetShown(on); s.glow:SetShown(false) end
end

function T.Style(tip, data)
    if not (look.enabled and tip) then return end
    local db = M.db
    local ok, err = pcall(function()
        local br, bg, bb = T.BorderFor(tip, db, data)
        T.last = { tip = tip.GetName and tip:GetName(), link = T.ItemLink(tip, data), color = br and { br, bg, bb }, data = data and true or false,
            skin = db.skin and skinOf(tip) and true or false }
        local s = db.skin and skinOf(tip)
        if s then
            gameLook(tip, true)
            showSkin(s, true)
            s.fill:SetAlpha((db.bgOpacity or 90) / 100)
            s.edge:SetDesaturated(br and true or false) -- the art is amber: grey it before tinting
            s.edge:SetVertexColor(br or 1, bg or 1, bb or 1)
            s.glow:SetShown(br and true or false)
            if br then s.glow:SetDesaturated(true); s.glow:SetVertexColor(br, bg, bb) end
        else
            showSkin(skins[tip] or nil, false)
            gameLook(tip, false, br, bg, bb)
        end
        if tip == _G.GameTooltip then
            local ok, _, unit = pcall(tip.GetUnit, tip)
            local r, g, b = T.UnitTint(ok and unit, db.unitColor)
            local line = _G.GameTooltipTextLeft1
            if db.colorName and r and line then line:SetTextColor(r, g, b) end
        end
    end)
    if not ok and not T.failed then -- say it once instead of failing silently
        T.failed = true
        local h = geterrorhandler and geterrorhandler()
        if h then h("TemperedWorks Tooltip: " .. tostring(err)) end
    end
end

----------------------------------------------------------------------
-- Fonts, bar, anchor
----------------------------------------------------------------------
local FONT_OBJ = { GameTooltipHeaderText = "headerSize", GameTooltipText = "textSize", GameTooltipTextSmall = "textSize" }
local orig = {}
function T.ApplyFonts()
    local db, on = M.db, look.enabled and M.db.customFont
    for name, key in pairs(FONT_OBJ) do
        local o = _G[name]
        if o and o.GetFont and o.SetFont then
            orig[name] = orig[name] or { o:GetFont() }
            local p, s, f = orig[name][1], orig[name][2], orig[name][3]
            if on then
                local size = (db[key] or s or 12) - (name == "GameTooltipTextSmall" and 2 or 0)
                local flags = db.outline and "OUTLINE" or f
                local path = FONTS[db.font] and FONTS[db.font][2] or p
                if o:SetFont(path, size, flags) == false then o:SetFont(p, size, flags) end -- Font objects return nothing on success
            elseif p then
                o:SetFont(p, s, f)
            end
        end
    end
end

local function healthBar()
    local b = _G.GameTooltip and _G.GameTooltip.StatusBar
    if type(b) ~= "table" then b = _G.GameTooltipStatusBar end
    return type(b) == "table" and b or nil
end

local function worldTip(tip) return tip.GetOwner and tip:GetOwner() == UIParent end

local function onShow(tip)
    if not look.enabled then return end
    if tip == _G.GameTooltip then
        if M.db.hideInCombat and UnitAffectingCombat and UnitAffectingCombat("player") and worldTip(tip) then tip:Hide(); return end
        local bar = healthBar()
        if M.db.hideHealthBar and bar then bar:Hide() end
    end
    T.Style(tip)
end

function look:Apply()
    T.ApplyFonts()
    for _, name in ipairs(NAMES) do
        local t = _G[name]
        if t then
            t:SetScale(self.enabled and (self.db.scale or 100) / 100 or 1)
            if self.enabled and t:IsShown() then T.Style(t) end
        end
    end
    local bar = healthBar()
    if self.enabled and self.db.hideHealthBar and bar then bar:Hide() end
end
look.OnOption = look.Apply
look.OnEnable = look.Apply

function look:OnDisable()
    self:Apply()
    for _, name in ipairs(NAMES) do
        local t = _G[name]
        if t then
            showSkin(skins[t] or nil, false)
            gameLook(t, false)
        end
    end
end

for _, name in ipairs(NAMES) do
    local t = _G[name]
    if t and t.HookScript then t:HookScript("OnShow", onShow) end
end
do
    local bar = healthBar()
    if bar and bar.HookScript then bar:HookScript("OnShow", function(b) if look.enabled and M.db.hideHealthBar then b:Hide() end end) end
end

-- After the client fills the tooltip (item, unit, spell...): the item/unit is known now.
local function postCall(tip, data)
    if not look.enabled then return end
    T.postCalls = (T.postCalls or 0) + 1
    local idTypes = Enum and Enum.TooltipDataType
    if M.db.ids and data and data.id and idTypes and (data.type == idTypes.Item or data.type == idTypes.Spell) then
        tip:AddLine(format(L["ID: %d"], data.id), 0.6, 0.6, 0.6)
        tip:Show()
    end
    T.Style(tip, data)
end
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    if TooltipDataProcessor.AllTypes then
        TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, postCall)
    elseif Enum and Enum.TooltipDataType then
        for _, kind in pairs(Enum.TooltipDataType) do pcall(TooltipDataProcessor.AddTooltipPostCall, kind, postCall) end
    end
end

if hooksecurefunc and _G.GameTooltip_SetDefaultAnchor then
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tip, parent)
        if not (look.enabled and parent) then return end
        local a = M.db.anchor
        if a == "cursor" then tip:SetOwner(parent, "ANCHOR_CURSOR", M.db.offsetX or 0, M.db.offsetY or 0)
        elseif a == "cursorRight" then tip:SetOwner(parent, "ANCHOR_CURSOR_RIGHT", M.db.offsetX or 0, M.db.offsetY or 0) end
    end)
end

CW.Modules.RegisterCommand(M, "tip", function(self, _, _, say)
    local l = T.last
    if not l then say("Tooltip: Style never ran (hover something first)."); return end
    say(format("Tooltip: last=%s link=%s color=%s skin=%s postcall=%s quality=%s", tostring(l.tip), tostring(l.link),
        l.color and format("%.2f/%.2f/%.2f", l.color[1], l.color[2], l.color[3]) or "none", tostring(l.skin), tostring(T.postCalls or 0),
        tostring(self.db.quality)))
end)
