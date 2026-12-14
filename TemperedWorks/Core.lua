local ADDON_NAME, CW = ...
local L = CW.L

local DEFAULTS = {
    drawerExpanded = true, ahCut = 0.05, replaceBlizzard = true, listProfit = true,
    autoNet = true, autoNoGreen = false, autoLadder = true, travelGoldPerHour = 0, craftGoldPerHour = 10, roiGreyBelow = 10, roiGreenFrom = 30, useSafeEstimate = false, showMinimap = true, minimapAngle = 215,
    windowOpacity = 0.7, theme = "forge", accent = "", accentColor = "C88E23", settingsMode = "simple", hudLockCombat = true, onboarded = false,
}
CW.DEFAULTS = DEFAULTS
local print, C_Timer = print, C_Timer

local function mergeDefaults(db, defaults)
    for k, v in pairs(defaults) do
        if db[k] == nil then db[k] = v end
    end
    return db
end

-- Coalesce bursts of events (bag updates, skill lines, recipe list updates) into one refresh.
local pending, recipesDirty = false, false
local function scheduleRefresh()
    if pending or not CW.db then return end
    pending = true
    C_Timer.After(0.15, function()
        pending = false
        if recipesDirty then
            recipesDirty = false
            CW.Recipes.Refresh()
            CW.Links.Capture()
            CW.RouteManager:CacheRecipes()
        end
        CW.ShoppingList.InvalidateNeeds()
        CW.RouteManager:Refresh()
    end)
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "TRADE_SKILL_SHOW", "TRADE_SKILL_DATA_SOURCE_CHANGED",
                     "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_CLOSE", "NEW_RECIPE_LEARNED", "TRACKED_RECIPE_UPDATE",
                     "TRADE_SKILL_FAVORITES_CHANGED", "SPELL_DATA_LOAD_RESULT", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "SKILL_LINES_CHANGED", "BAG_UPDATE_DELAYED",
                     "GET_ITEM_INFO_RECEIVED", "SPELLS_CHANGED" }) do
    events:RegisterEvent(e)
end

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_REGEN_DISABLED" and CW.db and CW.SelfTest then CW.SelfTest.CombatSample() end -- one sample per session, for the unit-frame probe
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        -- Settings open in Simple mode on a new account; an account that already ran migrations keeps the full list it knew
        if TemperedWorksDB and TemperedWorksDB.dbVersion and TemperedWorksDB.settingsMode == nil then TemperedWorksDB.settingsMode = "advanced" end
        TemperedWorksDB = mergeDefaults(TemperedWorksDB or {}, DEFAULTS)
        TemperedWorksCharDB = TemperedWorksCharDB or {}
        CW.db, CW.charDB = TemperedWorksDB, TemperedWorksCharDB
        CW.Migrations.Run(CW.db, CW.charDB)
        CW.Theme.SetTheme(CW.db.theme, CW.db.accent, CW.db.accentColor) -- before any view is built (PLAYER_LOGIN)
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        CW.RouteManager:Init()
        CW.Takeover.Setup()
        CW.Minimap.Setup()
        CW.Sources.Setup()
        CW.HUD.HookEditMode() -- widgets follow the game's Edit Mode
        CW.Errors.Hook()
        C_Timer.After(8, CW.Changelog.Maybe)
        C_Timer.After(5, CW.Welcome.Maybe) -- the first-run assistant, once
        C_Timer.After(6, CW.Presets.CheckLayoutResult)
        C_Timer.After(9, CW.SelfTest.WarnDuplicates)
        CW.Modules.Init() -- optional modules start once the saved variables exist
        C_Timer.After(1, CW.Theme.Preload) -- warm the textures before the window is first opened
        local naowh = CW.Takeover.IsAddOnLoaded("NaowhForever_Professions")
        if naowh and CW.Takeover.Replacing() then
            print("|cffd4af37TemperedWorks:|r " .. L["NaowhForever_Professions is enabled and also covers the profession window. Disable it to let TemperedWorks replace it (or use /tw replace off)."])
        end
    elseif CW.db and CW.charDB.recipeCache then
        -- Skill-ups arrive as SKILL_LINES_CHANGED; evaluation advances steps automatically.
        if event == "TRADE_SKILL_CLOSE" then
            CW.Takeover.OnTradeSkillClosed()
        elseif event == "SPELL_DATA_LOAD_RESULT" then
            -- only names we asked for (recipes or profession spells)
            if CW.Recipes.pendingNames then recipesDirty = true elseif not CW.Spells.pendingNames then return end
        elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" or event == "TRADE_SKILL_LIST_UPDATE"
            or event == "NEW_RECIPE_LEARNED" or event == "TRADE_SKILL_FAVORITES_CHANGED" then
            recipesDirty = true
            if event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" then CW.Takeover.ShowOurs() end
        end
        scheduleRefresh()
    end
end)

SLASH_TEMPEREDWORKS1 = "/tw"
SLASH_TEMPEREDWORKS2 = "/temperedworks"
local function say(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

--- /tw dump <recipeID>: print what the client returns for a recipe (to verify API fields in-game).
local function dump(id)
    local T = C_TradeSkillUI
    local key, base = CW.Recipes.OpenKey()
    say(format("open profession: %s (%s)", tostring(key), base and base.professionName or "none"))
    if T and T.GetAllRecipeIDs then
        local ids = T.GetAllRecipeIDs() or {}
        local learned = 0
        for _, rid in ipairs(ids) do
            local info = T.GetRecipeInfo(rid)
            if info and info.learned then learned = learned + 1 end
        end
        say(format("GetAllRecipeIDs: %d recipes, %d learned", #ids, learned))
        id = id or ids[1]
    end
    if not id then return end
    local info = T.GetRecipeInfo(id)
    say("GetRecipeInfo(" .. id .. "):")
    for k, v in pairs(info or {}) do say("  " .. tostring(k) .. " = " .. tostring(v)) end
    local ok, sch = pcall(T.GetRecipeSchematic, id, false)
    if ok and sch then
        say(format("schematic: output=%s qty=%s-%s slots=%d", tostring(sch.outputItemID), tostring(sch.quantityMin),
            tostring(sch.quantityMax), #(sch.reagentSlotSchematics or {})))
    else
        say("GetRecipeSchematic failed")
    end
end

SlashCmdList["TEMPEREDWORKS"] = function(msg)
    if not CW.charDB or not CW.charDB.routes then
        say(L["not ready yet."])
        return
    end
    local cmd, arg, arg2, arg3 = (msg or ""):match("^(%S*)%s*(%S*)%s*(%S*)%s*(%S*)")
    if cmd == "dump" then
        dump(tonumber(arg))
    elseif cmd == "frames" then -- dump the game's profession window structure to the saved variables
        local n = CW.Takeover.DumpFrames()
        say(n and format("%d frames/regions saved: /reload, then send TemperedWorks.lua from the SavedVariables folder.", n)
            or "Open a profession first (Blizzard_Professions is not loaded).")
    elseif cmd == "questie" then
        CW.Sources.QuestieReport(say, arg == "all" and "all" or tonumber(arg))
    elseif cmd == "ahdebug" then
        -- Lists which auction house APIs this client has (open the auction house first), to pick the right one.
        local function has(n) return _G[n] ~= nil and "yes" or "no" end
        for _, n in ipairs({ "AuctionFrame", "AuctionHouseFrame", "QueryAuctionItems", "GetNumAuctionItems", "GetAuctionItemInfo",
            "GetAuctionItemLink", "PlaceAuctionBid", "CanSendAuctionQuery", "AuctionFrame_Show", "AuctionFrameTab_OnClick", "AUCTION_FRAME_TABS" }) do
            say(n .. ": " .. has(n))
        end
        local C = _G.C_AuctionHouse
        say("C_AuctionHouse: " .. (C and "yes" or "no"))
        local names = {}
        for k, v in pairs(C or {}) do if type(v) == "function" then names[#names + 1] = k end end
        table.sort(names)
        if #names > 0 then say(table.concat(names, ", ")) end
        local fr = _G.AuctionFrame or _G.AuctionHouseFrame
        say("frame: " .. (fr and (fr:GetName() or "?") .. " shown=" .. tostring(fr:IsShown()) .. " numTabs=" .. tostring(fr.numTabs) or "none (open the auction house first)"))
        for i = 1, (fr and fr.numTabs or 0) do local t = _G[(fr:GetName() or "") .. "Tab" .. i]; if t then say("tab" .. i .. ": " .. tostring(t:GetText())) end end
    elseif cmd == "admin" then
        CW.MainFrame:OpenAdmin()
        CW.MainFrame:GetFrame():Show()
    elseif cmd == "sources" then
        if arg == "merchant" then CW.Sources.DebugMerchant(say) else CW.Sources.Report(say, tonumber(arg)) end
    elseif cmd == "owner" then
        CW.OwnerPanel.Report(say)
    elseif cmd == "spells" then
        CW.Spells.Report(say)
    elseif cmd == "profspells" then
        CW.Spells.ReportProfessions(say)
    elseif cmd == "settings" or cmd == "config" then
        CW.MainFrame:OpenSettings()
    elseif cmd == "theme" then
        local list = {}
        for _, t in ipairs(CW.Theme.THEMES) do
            list[#list + 1] = t.id
            if t.id == arg then CW.db.theme = t.id end
        end
        say(format(L["Theme: %s (%s). Type /reload to apply it."], CW.db.theme, table.concat(list, ", ")))
    elseif cmd == "accent" then
        local list = {}
        if arg == "custom" and arg2:match("^%x%x%x%x%x%x$") then CW.db.accentColor = arg2:upper() end -- /tw accent custom RRGGBB
        for _, a in ipairs(CW.Theme.AccentChoices()) do
            list[#list + 1] = a[1] == "" and "off" or a[1]:lower()
            if arg == list[#list] then CW.db.accent = a[1] end
        end
        say(format(L["Accent: %s (%s). Type /reload to apply it."], CW.db.accent == "" and "off" or CW.db.accent, table.concat(list, ", ")))
    elseif cmd == "hud" then
        say(CW.HUD.ToggleEditing() and L["Widget editing on: drag the widgets, then type /tw hud again to lock them."] or L["Widget editing off."])
    elseif cmd == "toast" then
        CW.Toast.Show({ key = "demo", title = "TemperedWorks", text = L["Notifications look like this. Click to dismiss."], duration = 8 })
    elseif cmd == "prof" then -- ticker / event cost per module: /tw prof on, play a minute, /tw prof
        local M = CW.Modules
        if arg == "on" or arg == "off" then
            M.prof = arg == "on"
            say("prof: " .. arg)
        elseif arg == "reset" then
            M.stats = {}
            say("prof: reset")
        else
            local rows = {}
            for k, v in pairs(M.stats) do rows[#rows + 1] = { k, v } end
            local per, order = {}, {}
            for k, v in pairs(M.stats) do -- total per module: labels start with the module name
                local name = k:match("^(%S+)")
                if not per[name] then per[name] = { ms = 0, n = 0, kb = 0 }; order[#order + 1] = name end
                local p = per[name]; p.ms, p.n, p.kb = p.ms + v.ms, p.n + v.n, p.kb + v.kb
            end
            table.sort(order, function(a, b) return per[a].ms > per[b].ms end)
            local head = { "Per module (ms total, calls, KB allocated):" }
            for i = 1, math.min(#order, 15) do
                local p = per[order[i]]
                head[#head + 1] = format("%s: %.1f ms, %d calls, %.0f KB", order[i], p.ms, p.n, p.kb)
            end
            local su = {}
            for k, v in pairs(M.startup) do su[#su + 1] = { k, v } end
            table.sort(su, function(a, b) return a[2].ms > b[2].ms end)
            head[#head + 1] = "\nStartup (OnEnable, this session):"
            for i = 1, math.min(#su, 12) do head[#head + 1] = format("%s: %.2f ms, %.0f KB", su[i][1], su[i][2].ms, su[i][2].kb) end
            head[#head + 1] = "\nTop callbacks:"
            table.sort(rows, function(a, b) return a[2].ms > b[2].ms end)
            if #rows == 0 then say("prof: no data (/tw prof on, wait, /tw prof)") end
            local lines = head
            for i = 1, math.min(#rows, 25) do
                local v = rows[i][2]
                lines[#lines + 1] = format("%s: %.1f ms total, %d calls, %.3f ms avg, %.2f ms max | %.0f KB allocated (%.2f KB/call)",
                    rows[i][1], v.ms, v.n, v.ms / v.n, v.max, v.kb, v.kb / v.n)
            end
            -- by memory too: the top allocators are the ones that feed the garbage collector
            table.sort(rows, function(a, b) return a[2].kb > b[2].kb end)
            lines[#lines + 1] = "\nTop allocators:"
            for i = 1, math.min(#rows, 10) do
                lines[#lines + 1] = format("%s: %.0f KB, %d calls", rows[i][1], rows[i][2].kb, rows[i][2].n)
            end
            if #rows > 0 then CW.ReportView.Show("TemperedWorks profile", table.concat(lines, "\n")) end
        end
    elseif cmd == "mem" then -- memory audit over time, see MemAudit.lua
        local sub, rest = (msg or ""):match("^mem%s*(%S*)%s*(.-)%s*$")
        CW.MemAudit.Command(sub, rest, say)
    elseif cmd == "changelog" or cmd == "news" then
        CW.Changelog.Show()
    elseif cmd == "welcome" then
        CW.Welcome.Show()
    elseif cmd == "advice" then
        local A = CW.Modules.Get("Advisor")
        if arg == "list" and A and A.enabled then A:PrintList(say) else CW.MainFrame:OpenAdvisor() end
    elseif cmd == "spellbook" then
        CW.SpellBook.Dump()
    elseif cmd == "trainer" then
        local class = arg and arg:upper()
        if not CW.Modules.IsEnabled("ClassTrainer") then say(L["The Class trainer module is turned off."])
        else CW.MainFrame:OpenTrainer(class and CW.ClassTrainerData[class] and class or nil) end
    elseif cmd == "layout" then
        local pend = CW.db.layoutPending
        if pend then
            CW.ReportView.Show(L["Edit Mode layout to import by hand"], L["In Edit Mode, open the Layout menu, choose Import, paste this text and name the layout.\n\n"] .. pend.code)
        else
            say(L["No Edit Mode layout is waiting."])
        end
    elseif cmd == "preset" or cmd == "presets" then
        CW.MainFrame:OpenSettings(); CW.Settings:OpenPage("presets")
    elseif cmd == "keys" then
        -- /tw keys: who has the keyboard right now (debugging "the game ignores my keys while a window is open").
        -- The chat box has it while you type this command; run it from a macro / key bind to see the real state.
        -- Some game frames answer with "secret" values in restricted contexts: every test is protected, such frames are skipped.
        local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
        say("keyboard focus (edit box): " .. (focus and (focus:GetName() or focus:GetObjectType()) or "none"))
        local n, f = 0, EnumerateFrames and EnumerateFrames()
        while f and n < 20 do
            -- edit boxes are keyboard-enabled by default and say nothing: only frames that capture keys are listed
            local ok, hit = pcall(function() if f:GetObjectType() ~= "EditBox" and f:IsKeyboardEnabled() and f:IsVisible() then return true end end)
            if ok and hit == true then
                n = n + 1
                local prop = f.GetPropagateKeyboardInput and select(2, pcall(f.GetPropagateKeyboardInput, f))
                say(format("  captures keys: %s (%s)%s", f:GetName() or "<anonymous>", f:GetObjectType(),
                    prop == nil and "" or prop == true and ", passes keys on" or ", KEEPS the keys"))
            end
            f = EnumerateFrames(f)
        end
        say(n == 0 and "no visible frame captures the keyboard" or format("%d frame(s) listed", n))
        local act = GetBindingAction and GetBindingAction("ESCAPE", true)
        say("Escape is bound to: " .. tostring(act))
        local win = _G.TemperedWorksFrame
        if win and win.IsProtected then
            local ok, prot, explicit = pcall(win.IsProtected, win)
            say(format("TemperedWorksFrame protected: %s (explicit: %s)", ok and tostring(prot) or "?", ok and tostring(explicit) or "?"))
        end
    elseif cmd == "errors" then
        CW.Errors.Show()
    elseif cmd == "selftest" then
        CW.SelfTest.Show()
    elseif cmd == "apiscan" then -- developer tool: what this client really exposes (see ApiScan.lua)
        if arg == "clear" then CW.ApiScan.Clear(say) else CW.ApiScan.Run(say) end
    elseif cmd == "modules" then
        local mods = CW.Modules.List()
        if #mods == 0 then say(L["No optional module installed."]) end
        for _, m in ipairs(mods) do say(format("%s (%s): %s", m.title, m.name, m.enabled and L["on"] or L["off"])) end
    elseif cmd == "module" then
        if CW.Modules.SetEnabled(arg, arg2 ~= "off") then
            say(format("%s: %s", arg, arg2 ~= "off" and L["on"] or L["off"]))
        else
            say(format(L["Unknown module: %s"], arg))
        end
    elseif cmd == "help" or cmd == "?" then
        say(L["/tw  toggle the window   /tw settings   /tw replace on|off   /tw hud   /tw theme   /tw accent   /tw modules   /tw toast   /tw session   /tw flights [reset]   /tw fish [on|off|reset|journal|probe]   /tw tonic   /tw gear   /tw guide   /tw infobar   /tw skin   /tw vis   /tw zone   /tw chat copy   /tw lootreset   /tw rolls   /tw bags   /tw bank [item]   /tw spells   /tw owner   /tw sources   /tw admin   /tw dump [recipeID]   /tw ahdebug   /tw errors   /tw selftest   /tw welcome   /tw changelog   /tw presets   /tw layout   /tw advice   /tw trainer [CLASS]   /tw journal"])
    elseif cmd == "replace" then
        CW.Takeover.SetReplacing(arg ~= "off")
        say(arg ~= "off" and L["Blizzard profession window replacement: on"] or L["Blizzard profession window replacement: off"])
    elseif CW.Modules.commands[cmd] and CW.Modules.commands[cmd].mod.enabled then
        local c = CW.Modules.commands[cmd]
        c.fn(c.mod, arg, arg2, say, arg3)
    else
        CW.MainFrame:Toggle()
    end
end
