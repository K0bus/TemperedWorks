local ADDON_NAME, CW = ...
local L = CW.L

-- Admin view (/tw admin): every recipe of the game data with the source information we still miss. For each one it
-- gives the Wowhead addresses to open by hand, a small form to type what you find (NPC, zone, coordinates, price),
-- and export / import of everything as the text of Data/RecipeSources.lua. Nothing is fetched automatically.
local Theme = CW.Theme
local AV = {}
CW.AdminView = AV

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local PAD, LIST_W, ROW_H = 14, 340, 24
local LINES = { 164, 165, 171, 185, 186, 197, 202, 333, 129 }
local ICON_DIR = "Interface\\Icons\\"
-- name (used when the player does not know the profession) and icon of each skill line
local LINE_INFO = {
    [164] = { L["Blacksmithing"], "Trade_BlackSmithing" }, [165] = { L["Leatherworking"], "Trade_LeatherWorking" },
    [171] = { L["Alchemy"], "Trade_Alchemy" }, [185] = { L["Cooking"], "INV_Misc_Food_15" },
    [186] = { L["Mining"], "Trade_Mining" }, [197] = { L["Tailoring"], "Trade_Tailoring" },
    [202] = { L["Engineering"], "Trade_Engineering" }, [333] = { L["Enchanting"], "Trade_Engraving" },
    [129] = { L["First Aid"], "Spell_Holy_SealOfSacrifice" },
}

--- Name and icon of a skill line: the player's own profession when learned, else the built-in fallback.
local function lineLook(line)
    local prof = CW.RouteManager:GetProfession(line)
    local info = LINE_INFO[line] or {}
    return (prof and prof.name) or info[1] or tostring(line), (prof and prof.icon) or (info[2] and (ICON_DIR .. info[2])) or 134400
end
AV.LineLook = lineLook
local KINDS = { "vendor", "trainer", "drop" }
local KIND_LABEL = { vendor = L["Vendor"], trainer = L["Trainer NPC"], drop = L["Drop"] }

local f, list, missingOnly, search, countFs, popup
local lineIdx, kindIdx = 0, 1 -- lineIdx 0 = all professions
local form = {}
AV.selected = nil

local function spellName(id)
    local n = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
    return n or format(L["Recipe %d"], id)
end

--- Forever address, e.g. https://www.wowhead.com/forever/spell=7934/anti-venom (the slug is optional: it is only
--- added for plain ASCII names, Wowhead redirects without it).
local function wowheadUrl(kind, id, name)
    local url = format("https://www.wowhead.com/forever/%s=%d", kind, id)
    if name and name ~= "" and not name:find("[\128-\255]") then
        local slug = name:lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
        if slug ~= "" then url = url .. "/" .. slug end
    end
    return url
end

AV.WowheadUrl = wowheadUrl

----------------------------------------------------------------------
-- List
----------------------------------------------------------------------
local function createRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(ROW_H)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetTexture(Theme.WHITE)
    r.dot = r:CreateTexture(nil, "ARTWORK")
    r.dot:SetTexture(Theme.WHITE)
    r.dot:SetSize(8, 8)
    r.dot:SetPoint("LEFT", 8, 0)
    r.tag = Theme.CreateFontString(r, 10, "muted")
    r.tag:SetPoint("RIGHT", -12, 0)
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("LEFT", r.dot, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.tag, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r:SetScript("OnClick", function(self) AV:Select(self.item.spell) end)
    return r
end

local function bindRow(r, it)
    r.item = it
    r.name:SetText(spellName(it.spell))
    local has = #CW.Sources.For(it.spell) > 0
    r.dot:SetVertexColor(Theme.Color(has and "done" or "remaining"))
    r.tag:SetText(it.kind == "item" and L["Recipe"] or L["Trainer"])
    local sel = AV.selected == it.spell
    r.hl:SetVertexColor(sel and 0.83 or 0, sel and 0.69 or 0, sel and 0.22 or 0, sel and 0.18 or 0)
end

local function allRecipes()
    local out = {}
    for line, recs in pairs(CW.RecipeData or {}) do
        if lineIdx == 0 or LINES[lineIdx] == line then
            for id, d in pairs(recs) do out[#out + 1] = { spell = id, line = line, item = d.ri and d.ri[1], kind = d.ri and "item" or "trainer" } end
        end
    end
    return out
end

function AV:Rebuild()
    local text = search:GetText():lower()
    local items, missing, total = {}, 0, 0
    for _, it in ipairs(allRecipes()) do
        total = total + 1
        local has = #CW.Sources.For(it.spell) > 0
        if not has then missing = missing + 1 end
        if (not missingOnly:GetChecked() or not has) and (text == "" or spellName(it.spell):lower():find(text, 1, true)) then
            it.name = spellName(it.spell)
            items[#items + 1] = it
        end
    end
    table.sort(items, function(a, b) if a.line ~= b.line then return a.line < b.line end return a.name < b.name end)
    list:SetItems(items, true)
    countFs:SetText(format(L["%d without source / %d recipes"], missing, total))
end

----------------------------------------------------------------------
-- Detail / form
----------------------------------------------------------------------
local function urlBox(parent, label, y)
    local fs = Theme.CreateFontString(parent, 11, "muted")
    fs:SetPoint("TOPLEFT", 14, y)
    fs:SetText(label)
    local e = Theme.CreateEditBox(parent, 10, 22)
    e:SetPoint("TOPLEFT", 14, y - 16)
    e:SetPoint("TOPRIGHT", -14, y - 16)
    e:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.url or "") end end) -- read-only
    return e
end

local function field(parent, label, w, x, y)
    local fs = Theme.CreateFontString(parent, 10, "muted")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(CW.Upper(label))
    local e = Theme.CreateEditBox(parent, w, 24)
    e:SetPoint("TOPLEFT", x, y - 14)
    return e
end

local function parseNumber(s) return tonumber((tostring(s or ""):gsub(",", "."))) end

function AV:Select(spell)
    self.selected = spell
    local d = CW.Recipes.Data(spell)
    form.title:SetText(spellName(spell))
    form.spellUrl.url = wowheadUrl("spell", spell, C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell)); form.spellUrl:SetText(form.spellUrl.url)
    local item = d and d.ri and d.ri[1]
    form.itemUrl.url = item and wowheadUrl("item", item, C_Item and C_Item.GetItemInfo and (C_Item.GetItemInfo(item))) or ""; form.itemUrl:SetText(form.itemUrl.url)
    form.itemUrl:SetShown(item ~= nil); form.itemLabel:SetShown(item ~= nil)
    local lines = {}
    for _, e in ipairs(CW.Sources.For(spell)) do lines[#lines + 1] = CW.Sources.Line(e) end
    form.known:SetText(#lines > 0 and table.concat(lines, "\n") or (Theme.Hex("muted") .. L["No source yet."] .. "|r"))
    kindIdx = (d and d.ri) and 1 or 2
    form.kind.text:SetText(KIND_LABEL[KINDS[kindIdx]])
    list:Refresh()
end

function AV:Save()
    local spell = self.selected
    if not spell then return end
    local e = {
        kind = KINDS[kindIdx], npc = form.npc:GetText(), zone = form.zone:GetText(),
        x = parseNumber(form.x:GetText()), y = parseNumber(form.y:GetText()),
        cost = (parseNumber(form.cost:GetText()) or 0) * 10000, -- typed in gold
    }
    if CW.Sources.AddManual(spell, e) then
        for _, box in ipairs({ form.npc, form.zone, form.x, form.y, form.cost }) do box:SetText("") end
        self:Select(spell)
        self:Rebuild()
    end
end

local function textPopup(title, text, onAccept)
    if not popup then
        popup = CreateFrame("Frame", nil, f, "BackdropTemplate")
        popup:SetPoint("CENTER")
        popup:SetSize(560, 360)
        popup:SetFrameLevel(f:GetFrameLevel() + 40)
        popup:EnableMouse(true)
        Theme.Surface(popup, "bgTop", "gold")
        popup.title = Theme.CreateFontString(popup, 14, "goldBright")
        popup.title:SetPoint("TOPLEFT", 16, -14)
        popup.scroll = CreateFrame("ScrollFrame", nil, popup)
        popup.scroll:SetPoint("TOPLEFT", 16, -44)
        popup.scroll:SetPoint("BOTTOMRIGHT", -16, 52)
        popup.edit = CreateFrame("EditBox", nil, popup.scroll)
        popup.edit:SetMultiLine(true)
        popup.edit:SetAutoFocus(false)
        popup.edit:SetFont(STANDARD_TEXT_FONT, 11, "")
        popup.edit:SetTextColor(Theme.Color("text"))
        popup.edit:SetWidth(520)
        popup.edit:SetScript("OnEscapePressed", function() popup:Hide() end)
        popup.scroll:SetScrollChild(popup.edit)
        popup.ok = Theme.CreatePrimaryButton(popup, 120, 26, L["Import"])
        popup.ok:SetPoint("BOTTOMRIGHT", -16, 14)
        popup.close = Theme.CreateButton(popup, 100, 26, L["Close"])
        popup.close:SetPoint("RIGHT", popup.ok, "LEFT", -8, 0)
        popup.close:SetScript("OnClick", function() popup:Hide() end)
    end
    popup.title:SetText(title)
    popup.edit:SetText(text or "")
    popup.onAccept = onAccept
    popup.ok:SetShown(onAccept ~= nil)
    popup.ok:SetScript("OnClick", function() if popup.onAccept then popup.onAccept(popup.edit:GetText()) end popup:Hide() end)
    popup:Show()
    popup.edit:SetFocus()
    if not onAccept then popup.edit:HighlightText() end
end

----------------------------------------------------------------------
-- View
----------------------------------------------------------------------
function AV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    -- profession selector: a button showing the choice, opening a list of profession icons + names
    local lineBtn = Theme.CreateButton(f, 190, 28, "")
    lineBtn:SetPoint("TOPLEFT", PAD, -PAD)
    lineBtn.icon = lineBtn:CreateTexture(nil, "ARTWORK")
    lineBtn.icon:SetSize(20, 20)
    lineBtn.icon:SetPoint("LEFT", 6, 0)
    lineBtn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    lineBtn.text:ClearAllPoints()
    lineBtn.text:SetPoint("LEFT", lineBtn.icon, "RIGHT", 8, 0)
    lineBtn.text:SetJustifyH("LEFT")
    lineBtn.arrow = Theme.CreateIcon(lineBtn, "chevron_down", 10, "muted")
    lineBtn.arrow:SetPoint("RIGHT", -8, 0)
    self.lineBtn = lineBtn

    local menu = CreateFrame("Frame", nil, f, "BackdropTemplate")
    menu:SetPoint("TOPLEFT", lineBtn, "BOTTOMLEFT", 0, -2)
    menu:SetSize(190, 6 + (#LINES + 1) * 26)
    menu:SetFrameLevel(f:GetFrameLevel() + 30)
    Theme.Surface(menu, "bgTop", "gold")
    menu:Hide()
    local function choose(idx)
        lineIdx = idx
        local line = LINES[idx]
        if line then
            local name, icon = lineLook(line)
            lineBtn.text:SetText(name); lineBtn.icon:SetTexture(icon)
        else
            lineBtn.text:SetText(L["All professions"]); lineBtn.icon:SetTexture(Theme.IconPath("list"))
        end
        menu:Hide()
        if search then AV:Rebuild() end -- the list does not exist yet while the view is being built
    end
    AV.ChooseLine = choose
    for idx = 0, #LINES do
        local row = CreateFrame("Button", nil, menu)
        row:SetPoint("TOPLEFT", 3, -3 - idx * 26)
        row:SetPoint("TOPRIGHT", -3, -3 - idx * 26)
        row:SetHeight(26)
        row.hl = row:CreateTexture(nil, "BACKGROUND")
        row.hl:SetAllPoints()
        row.hl:SetTexture(Theme.WHITE)
        row.hl:SetVertexColor(0.83, 0.69, 0.22, 0.18)
        row.hl:Hide()
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(20, 20)
        row.icon:SetPoint("LEFT", 6, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.name = Theme.CreateFontString(row, 12, "text")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
        local line = LINES[idx]
        if line then
            local name, icon = lineLook(line)
            row.name:SetText(name); row.icon:SetTexture(icon)
            row.line = line
        else
            row.name:SetText(L["All professions"]); row.icon:SetTexture(Theme.IconPath("list"))
        end
        row:SetScript("OnEnter", function(self) self.hl:Show() end)
        row:SetScript("OnLeave", function(self) self.hl:Hide() end)
        row:SetScript("OnClick", function() choose(idx) end)
        menu["row" .. idx] = row
    end
    lineBtn:SetScript("OnClick", function() menu:SetShown(not menu:IsShown()) end)
    self.lineMenu = menu
    choose(0)
    missingOnly = Theme.CreateCheckbox(f, L["Missing only"], function() AV:Rebuild() end)
    missingOnly:SetPoint("LEFT", lineBtn, "RIGHT", 110, 0)
    missingOnly:SetChecked(true)

    search = Theme.CreateEditBox(f, LIST_W, 26)
    search:SetPoint("TOPLEFT", lineBtn, "BOTTOMLEFT", 0, -8)
    search.placeholder = Theme.CreateFontString(search, 11, "muted")
    search.placeholder:SetPoint("LEFT", 8, 0)
    search.placeholder:SetText(L["Search"])
    search:HookScript("OnTextChanged", function(self) self.placeholder:SetShown(self:GetText() == ""); AV:Rebuild() end)

    countFs = Theme.CreateFontString(f, 11, "muted")
    countFs:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -6)

    list = CW.VirtualList.Create(f, ROW_H, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", countFs, "BOTTOMLEFT", 0, -6)
    list.frame:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", PAD, 52)
    list.frame:SetWidth(LIST_W)

    local exportBtn = Theme.CreateButton(f, 110, 26, L["Export"])
    exportBtn:SetPoint("BOTTOMLEFT", PAD, PAD)
    exportBtn:SetScript("OnClick", function() textPopup(L["Export: copy this into Data/RecipeSources.lua"], CW.Sources.Export(), nil) end)
    local importBtn = Theme.CreateButton(f, 110, 26, L["Import"])
    importBtn:SetPoint("LEFT", exportBtn, "RIGHT", 8, 0)
    importBtn:SetScript("OnClick", function()
        textPopup(L["Import: paste an export here"], "", function(text)
            print("|cffd4af37TemperedWorks:|r " .. format(L["%d sources imported."], CW.Sources.Import(text)))
            AV:Rebuild()
        end)
    end)

    -- right: selected recipe
    local p = CreateFrame("Frame", nil, f, "BackdropTemplate")
    p:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + LIST_W + 12, -PAD)
    p:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD, PAD)
    Theme.Surface(p, "bgTop", "border")
    form.panel = p
    form.title = Theme.CreateFontString(p, 16, "goldBright")
    form.title:SetPoint("TOPLEFT", 14, -14)
    form.title:SetText(L["Select a recipe."])
    form.spellUrl = urlBox(p, L["Wowhead: recipe spell"], -44)
    form.itemLabel = Theme.CreateFontString(p, 11, "muted")
    form.itemLabel:SetPoint("TOPLEFT", 14, -92)
    form.itemLabel:SetText(L["Wowhead: recipe item"])
    form.itemUrl = Theme.CreateEditBox(p, 10, 22)
    form.itemUrl:SetPoint("TOPLEFT", 14, -108)
    form.itemUrl:SetPoint("TOPRIGHT", -14, -108)
    form.itemUrl:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.url or "") end end)

    form.known = Theme.CreateFontString(p, 11, "text")
    form.known:SetPoint("TOPLEFT", 14, -144)
    form.known:SetPoint("RIGHT", p, "RIGHT", -14, 0)
    form.known:SetJustifyH("LEFT")
    form.known:SetJustifyV("TOP")
    form.known:SetHeight(70)
    form.known:SetWordWrap(true)

    local fy = -226
    form.kind = Theme.CreateButton(p, 120, 24, KIND_LABEL.vendor)
    form.kind:SetPoint("TOPLEFT", 14, fy - 14)
    local kindLabel = Theme.CreateFontString(p, 10, "muted")
    kindLabel:SetPoint("TOPLEFT", 14, fy)
    kindLabel:SetText(CW.Upper(L["Type"]))
    form.kind:SetScript("OnClick", function(b) kindIdx = kindIdx % #KINDS + 1; b.text:SetText(KIND_LABEL[KINDS[kindIdx]]) end)
    form.npc = field(p, L["NPC"], 200, 146, fy)
    form.zone = field(p, L["Zone"], 190, 356, fy)
    form.x = field(p, "X", 70, 14, fy - 56)
    form.y = field(p, "Y", 70, 92, fy - 56)
    form.cost = field(p, L["Price (gold)"], 90, 170, fy - 56)

    local here = Theme.CreateButton(p, 170, 24, L["Use my position"])
    here:SetPoint("TOPLEFT", 270, fy - 70)
    here:SetScript("OnClick", function()
        local map, x, y = CW.Sources.Position()
        local info = map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
        if info then form.zone:SetText(info.name) end
        if x then form.x:SetText(tostring(x)); form.y:SetText(tostring(y)) end
        local n = UnitExists and UnitExists("target") and UnitName("target")
        if n then form.npc:SetText(n) end
    end)
    local save = Theme.CreatePrimaryButton(p, 130, 28, L["Save"])
    save:SetPoint("BOTTOMRIGHT", -14, 14)
    save:SetScript("OnClick", function() AV:Save() end)
    local clear = Theme.CreateButton(p, 160, 28, L["Clear my entries"])
    clear:SetPoint("RIGHT", save, "LEFT", -8, 0)
    clear:SetScript("OnClick", function()
        if AV.selected then CW.Sources.ClearLocal(AV.selected); AV:Select(AV.selected); AV:Rebuild() end
    end)
    return f
end

function AV:Show()
    CW.MainFrame:SetTitle(L["Recipe sources (admin)"])
    self:Rebuild()
    if self.selected then self:Select(self.selected) end
end

function AV:Refresh() end
