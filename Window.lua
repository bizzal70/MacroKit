local addonName, ns = ...

-- A button on the game's Settings page that closes the Settings window and
-- then does `after`. It presses the Settings window's own Close button as a
-- secure click, so the close is the player's own, as if they had pressed it.
-- Closing it from addon code (HideUIPanel) can leave the controller stuck.
local function CloseSettingsThen(button, after)
    button:RegisterForClicks("AnyUp", "AnyDown")
    local function Arm()
        if InCombatLockdown and InCombatLockdown() then return end
        local close = SettingsPanel and SettingsPanel.CloseButton
        button:SetAttribute("type", close and "click" or nil)
        button:SetAttribute("clickbutton", close)
    end
    Arm()
    button:HookScript("OnShow", Arm)
    local last = -1
    button:SetScript("PostClick", function(...)
        local now = GetTime and GetTime() or 0
        if now - last < 0.3 then return end
        last = now
        after(...)
    end)
end

-- The MacroKit window (built from Look.lua, shared with GamepadMacros).
--
--   Title bar   the class in its colour and the spec being shown, the Spec
--               menu, Options.
--   Counts      ready to add, in your macros, on your bars, not learned yet,
--               and how full the character's 18 macro slots are.
--   Notice      only when there is something to say: a fight, macros left
--               from an old spec, no spec found yet.
--   List        every macro of the class and spec, under three headings:
--               Ready to add, In your macros, Not learned yet. Each row has
--               its own Add or To bar button. A class with groups in Data.lua
--               (all of them since 0.41.0) has them by when you press them instead,
--               then the extras you can skip, each with why.
--   Details     the chosen macro (or the one under the mouse or the
--               controller's cursor): what it does, its text, what it needs,
--               and its buttons.
--   Bottom      Add all ready (the controller's Y), Remove MacroKit's macros.

local L = ns.Look
local ACCENT = { 0.85, 0.63, 0.40 }
local MENU_ROW = 26

local window, list, details, menu, specButton, optionsButton, options
local addAllButton, removeButton, extrasButton
local menuRows = {}
local ticks = {}
local chosen, hovered          -- the chosen macro's name; the macro under the mouse
local removeArmed, removeOneArmed, extrasArmed = false, nil, false
local shownMacros = {}         -- name -> macro, as last listed

local function ClassColour(class)
    local colour = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if colour then return colour.r, colour.g, colour.b end
    return 1, 0.82, 0
end

local function Icon(macro)
    if macro.icon then return "Interface\\Icons\\" .. macro.icon end
    local spell = macro.spells and macro.spells[1]
    if spell and C_Spell and C_Spell.GetSpellTexture then
        local ok, icon = pcall(C_Spell.GetSpellTexture, spell)
        if ok and icon then return icon end
    end
    return L.QUESTION_MARK
end

-- Puts a macro on the cursor, ready to drop onto an action bar.
local function PickUp(macro)
    if not macro or not ns.Exists(macro.name) then return end
    pcall(PickupMacro, macro.name)
end

-- The macro's text: as it is in the macro list, else as it would be added.
local function BodyOf(macro)
    local okIndex, index = pcall(GetMacroIndexByName, macro.name)
    if okIndex and type(index) == "number" and index > 0 then
        local okInfo, _, _, current = pcall(GetMacroInfo, index)
        if okInfo and type(current) == "string" then return (current:gsub("%s+$", "")) end
    end
    if macro == ns.BUFF_MACRO then return macro.body end
    return ns.BodyFor(macro)
end

-- Where a macro stands, in the window's words: "ready", "bars", "have" or
-- "needs" (with the spell it waits on).
local function Where(macro, onBars)
    local status, missing = ns.Status(macro)
    if status == "have" then return onBars[macro.name] and "bars" or "have" end
    return status, missing
end

---------------------------------------------------------------------------
-- Shift and Ctrl on a controller
---------------------------------------------------------------------------

-- A line for the details of a macro with a Shift or Ctrl choice: on a
-- controller, which can't hold them in Forever, its controller versions.
local function ShiftHint(macro)
    local body = macro and macro.body
    if type(body) ~= "string" then return nil end
    local lower = body:lower()
    local words = {}
    if lower:find("mod:shift", 1, true) then words[#words + 1] = "Shift" end
    if lower:find("mod:ctrl", 1, true) then words[#words + 1] = "Ctrl" end
    if #words == 0 or macro.extra then return nil end
    local held = "Hold " .. table.concat(words, " or ") .. " as you press it for its other choice."
    if macro.versions and #macro.versions > 0 then
        return held .. " On a controller, add " .. table.concat(macro.versions, " and ") .. " instead"
            .. (ns.PadVersionsShown() and "." or " (tick Controller versions in Options).")
    end
    return held
end
ns.ShiftHint = ShiftHint

---------------------------------------------------------------------------
-- Details
---------------------------------------------------------------------------

local Refresh

local function ShowDetails(macro)
    if not details then return end
    if not macro then
        L.ShowDetails(details, { name = "Nothing to show", how = "There are no macros here yet." })
        return
    end
    local inCombat = InCombatLockdown()
    local onBars = ns.MacrosOnBars and ns.MacrosOnBars() or {}
    local where, missing = Where(macro, onBars)
    local info = { icon = Icon(macro), name = macro.name, how = macro.how or macro.desc, body = BodyOf(macro) }
    if where == "ready" and ns.char.skipped[macro.name] then
        info.status = L.Paint(L.GREY, "You removed this one")
        info.first = { text = "Add", active = not inCombat, onClick = function() ns.AddOne(macro) end }
        info.note = "MacroKit won't add it back by itself, and Add all leaves it out. Add brings it back."
    elseif where == "ready" then
        info.status = L.Paint(L.GOLD, "Ready to add")
        info.first = { text = "Add", active = not inCombat, onClick = function() ns.AddOne(macro) end }
        info.note = "Casts your highest rank: in Forever a spell on a bar stays at the rank you put there, a macro moves up as you train."
    elseif where == "have" or where == "bars" then
        info.status = where == "bars" and L.Paint(L.BLUE, "In your macros, on your bars") or L.Paint(L.GREEN, "In your macros")
        if where == "bars" then
            info.first = { text = "Pick up", active = not inCombat, onClick = function() PickUp(macro) end }
            info.note = "Pick up puts it on your cursor, to move it to another button."
        else
            info.first = { text = "To bar", active = not inCombat, onClick = function() ns.ToBar(macro.name) end }
            info.note = "To bar puts it on the first empty button of your action bars. Or drag its row there."
        end
        if ns.char.made[macro.name] then
            local armed = removeOneArmed == macro.name
            info.second = { text = armed and "Press again" or "Remove", active = not inCombat, onClick = function()
                if removeOneArmed == macro.name then
                    removeOneArmed = nil
                    ns.RemoveOne(macro.name)
                    return
                end
                removeOneArmed = macro.name
                ShowDetails(macro)
                C_Timer.After(4, function()
                    if removeOneArmed == macro.name then removeOneArmed = nil; ns.RefreshWindow() end
                end)
            end }
        else
            info.note = (info.note or "") .. " You made this one yourself, so MacroKit leaves it alone."
        end
    else
        info.status = L.Paint(L.GREY, "Needs " .. tostring(missing))
        info.grey = true
        info.note = "It's ready as soon as you learn " .. tostring(missing) .. " (from your class trainer, or your talents)."
    end
    local why = ns.ExtraWhy(macro.name)
    if why then info.note = "You can skip this one. " .. why .. ". " .. (info.note or "") end
    local shift = ShiftHint(macro)
    if shift then info.note = shift .. " " .. (info.note or "") end
    L.ShowDetails(details, info)
end

local function Choose(name)
    chosen = name
    removeOneArmed = nil
    list:Mark(shownMacros[name])
    ShowDetails(shownMacros[name])
end

---------------------------------------------------------------------------
-- The Spec menu
---------------------------------------------------------------------------

local function CloseMenu() if menu then menu:Hide() end end

local function OpenMenu()
    local choices, own = ns.SpecChoices()
    if not choices then return end
    local current = ns.char.view or ns.ActiveSpec() or own
    for index, choice in ipairs(choices) do
        local option = menuRows[index]
        if not option then
            option = CreateFrame("Button", nil, menu)
            option:SetHeight(MENU_ROW)
            option:SetPoint("TOPLEFT", 1, -1 - (index - 1) * MENU_ROW)
            option:SetPoint("TOPRIGHT", -1, -1 - (index - 1) * MENU_ROW)
            local hover = option:CreateTexture(nil, "HIGHLIGHT")
            hover:SetAllPoints()
            hover:SetColorTexture(1, 0.85, 0.45, 0.2)
            option.mark = option:CreateTexture(nil, "ARTWORK")
            option.mark:SetSize(4, MENU_ROW - 10)
            option.mark:SetPoint("LEFT", 5, 0)
            option.mark:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
            option.label = L.Text(option, "GameFontHighlight")
            option.label:SetPoint("LEFT", 16, 0)
            option:SetScript("OnClick", function(self)
                ns.char.view = self.key
                CloseMenu()
                ns.RefreshWindow()
                -- Picking a spec can make its macros addable.
                ns.ScheduleCheck()
            end)
            menuRows[index] = option
        end
        option.key = choice.key
        option.label:SetText(choice.label)
        option.mark:SetShown(choice.key == current)
        option:Show()
    end
    for index = #choices + 1, #menuRows do menuRows[index]:Hide() end
    menu:SetHeight(#choices * MENU_ROW + 2)
    menu:Show()
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function RowHeight()
    return math.max(44, math.floor(L.FontSize("GameFontHighlight") * 3 + 8))
end

local function Fill(row, macro, onBars, inCombat)
    local where, missing = Where(macro, onBars)
    row.icon:SetTexture(Icon(macro))
    row.icon:SetDesaturated(where == "needs")
    row.name:SetText(macro.name)
    row.name:SetTextColor(where == "needs" and 0.65 or 1, where == "needs" and 0.65 or 1, where == "needs" and 0.65 or 1)
    row.desc:SetText(ns.ExtraWhy(macro.name) or macro.desc or "")
    row.tag:SetText(ns.char.fresh[macro.name] and "|cffff5050New|r" or "")
    row.mode = nil
    if where == "ready" then
        row.status:SetText(ns.char.skipped[macro.name] and L.Paint(L.GREY, "Removed") or "")
        row.mode = "add"
        row.add:SetLabel("Add")
        row.add:Show()
        row.add:SetActive(not inCombat and ns.FreeSlots() > 0)
    elseif where == "have" then
        row.status:SetText(L.Paint(L.GREEN, "In your macros"))
        row.mode = "bar"
        row.add:SetLabel("To bar")
        row.add:Show()
        row.add:SetActive(not inCombat)
    elseif where == "bars" then
        row.status:SetText(L.Paint(L.BLUE, "On your bars"))
        row.add:Hide()
    else
        row.status:SetText(L.Paint(L.GREY, "Needs " .. tostring(missing)))
        row.add:Hide()
    end
    row.macro = macro
end

function Refresh()
    if not window then return end
    local inCombat = InCombatLockdown()
    local _, spec = ns.ClassAndSpec()
    local macros, class, shown = ns.WindowList(ns.char.view or ns.ActiveSpec())
    local className = ns.ClassAndSpecNames()
    local hasSpecs = ns.SpecChoices() ~= nil

    -- Title bar: the class in its colour, and the spec being shown.
    local r, g, b = ClassColour(class)
    local specLabel = macros and hasSpecs and (shown == "shared" and "Every spec" or ns.SpecName(class, shown)) or nil
    window.subtitle:SetText(("|cff%02x%02x%02x%s|r"):format(r * 255, g * 255, b * 255, className or "Your class")
        )     -- the spec is on the Spec button
    if macros and hasSpecs then
        specButton:SetLabel("Spec: " .. specLabel .. "  v")
        specButton:Show()
    else
        specButton:Hide()
        CloseMenu()
    end

    -- Sort into the three headings.
    local onBars = ns.MacrosOnBars and ns.MacrosOnBars() or {}
    local ready, have, later, pad, removed, bars = {}, {}, {}, {}, {}, 0
    local showPad = ns.PadVersionsShown()
    -- By when you press them, for a class that has that.
    local set = ns.SETS[select(2, UnitClass("player"))]
    local groups, groupOf, grouped, skip = set and set.groups, {}, {}, {}
    for index, group in ipairs(groups or {}) do
        grouped[index] = {}
        for place, name in ipairs(group) do groupOf[name] = { index, place } end
    end
    local other = {}
    local function Group(macro)
        if not groups then return end
        local at = groupOf[macro.name]
        if ns.ExtraWhy(macro.name) then skip[#skip + 1] = macro
        elseif at then table.insert(grouped[at[1]], macro)
        else other[#other + 1] = macro end
    end
    for _, macro in ipairs(macros or {}) do
        local where = Where(macro, onBars)
        if macro.extra and (where == "ready" or where == "needs") then
            -- A controller version not added: listed on its own, only when
            -- it can be added.
            if showPad and where == "ready" then pad[#pad + 1] = macro; Group(macro) end
        elseif where == "ready" and ns.char.skipped[macro.name] then
            -- One you removed: listed apart, not counted as ready, and left
            -- out of Add all, so cleaning up stays cleaned up.
            removed[#removed + 1] = macro
        elseif where == "ready" and ns.ExtraWhy(macro.name) then Group(macro)
        elseif where == "ready" then ready[#ready + 1] = macro; Group(macro)
        elseif where == "needs" then later[#later + 1] = macro
        else
            have[#have + 1] = macro
            Group(macro)
            if where == "bars" then bars = bars + 1 end
        end
    end
    local entries = {}
    shownMacros = {}
    local function Section(title, group)
        if #group == 0 then return end
        entries[#entries + 1] = { head = title .. " (" .. #group .. ")" }
        for _, macro in ipairs(group) do
            entries[#entries + 1] = { item = macro }
            shownMacros[macro.name] = macro
        end
    end
    if groups then
        for index, group in ipairs(groups) do
            table.sort(grouped[index], function(a, b) return groupOf[a.name][2] < groupOf[b.name][2] end)
            Section(group.title, grouped[index])
        end
        Section("Other", other)
        Section("Extras you can skip", skip)
    else
        Section("Ready to add", ready)
        Section("In your macros", have)
        Section("Controller versions", pad)
    end
    Section("You removed", removed)
    Section("Not learned yet", later)
    local rows = list:Set(entries, function(row, macro) Fill(row, macro, onBars, inCombat) end)
    ns.rows = rows

    -- The counts and how full the macro slots are.
    local okCount, _, used = pcall(GetNumMacros)
    L.SetStats(window, {
        { "ready to add", #ready, L.GOLD },
        { "in your macros", #have, L.GREEN },
        { "on your bars", bars, L.BLUE },
        { "not learned yet", #later, L.GREY },
    }, "Character macros", okCount and tonumber(used) or 0, MAX_CHARACTER_MACROS or 18)

    -- Nothing to list.
    local message
    if not macros then
        message = ("There are no macros for %s yet."):format(className or "your class")
    elseif #entries == 0 then
        message = "Nothing to show for this spec."
    end
    list.empty:SetText(message or "")
    list.empty:SetShown(message ~= nil)

    -- The notice line: a fight first, then macros from an old spec, then
    -- where the spec will come from.
    local stale = macros and ns.StaleMacros() or {}
    local left = macros and ns.LeftoverMacros() or {}
    local full = ns.FreeSlots() <= 0
    local extras = groups and ns.ExtrasHere() or {}
    if #extras == 0 then extrasArmed = false end
    if extrasArmed then
        L.SetNotice(window, "Press again to remove: " .. table.concat(extras, ", ") .. ".")
    elseif #left > 0 then
        local names = {}
        for index, macro in ipairs(left) do if index <= 4 then names[index] = macro.name end end
        L.SetNotice(window, ("%d macro%s here %s for another class (%s%s)."):format(#left, #left > 1 and "s" or "", #left > 1 and "are" or "is",
            table.concat(names, ", "), #left > 4 and (" and %d more"):format(#left - 4) or ""),
            "Clear them", function() ns.ClearLeftovers() end, true, not inCombat)
    elseif #stale > 0 then
        L.SetNotice(window, #stale .. " macro" .. (#stale > 1 and "s" or "") .. " MacroKit added no longer fit your spec: "
            .. table.concat(stale, ", ") .. ".", "Clear them", function() ns.ClearStale() end, true, not inCombat)
    elseif inCombat then
        L.SetNotice(window, "In a fight: macros can't be added or changed until it's over.")
    elseif full and #ready > 0 then
        -- Name the ones not on a bar: the first to go when making room.
        local idle = {}
        for _, macro in ipairs(have) do
            if not onBars[macro.name] and ns.char.made[macro.name] and #idle < 4 then idle[#idle + 1] = macro.name end
        end
        L.SetNotice(window, "Your character macro slots are full. Remove one to add another"
            .. (#idle > 0 and ("; not on your bars: " .. table.concat(idle, ", ") .. ".") or "."))
    elseif macros and hasSpecs and spec == nil and shown == "shared" then
        L.SetNotice(window, "Your spec shows once you learn a talent spell. Until then, pick yours in the Spec menu.",
            "Pick spec", OpenMenu, false)
    else
        L.SetNotice(window, nil)
    end
    L.Layout(window, 400)
    -- The list and the details share the body.
    list.frame:ClearAllPoints()
    list.frame:SetPoint("TOPLEFT", window.body, "TOPLEFT")
    list.frame:SetPoint("BOTTOMRIGHT", window.body, "BOTTOMRIGHT", -(L.DETAIL + L.GAP), 0)
    details:ClearAllPoints()
    details:SetPoint("TOPRIGHT", window.body, "TOPRIGHT")
    details:SetPoint("BOTTOMRIGHT", window.body, "BOTTOMRIGHT")
    details:SetWidth(L.DETAIL)
    ns.windowScale = window:GetScale()

    -- The chosen macro stays chosen while it is listed; else the first.
    if not (chosen and shownMacros[chosen]) then
        local first = rows[1]
        chosen = first and first.macro and first.macro.name or nil
    end
    list:Mark(shownMacros[chosen])
    ShowDetails(hovered and shownMacros[hovered.name] and hovered or shownMacros[chosen])

    -- The buttons along the bottom.
    local addable = 0
    for _, macro in ipairs(ready) do if not macro.manual then addable = addable + 1 end end
    addAllButton:SetLabel(addable > 0 and ("Add all ready (" .. addable .. ")") or "Add all ready")
    addAllButton:SetActive(addable > 0 and not inCombat and not full)
    removeButton:SetLabel(removeArmed and "Press again to remove them" or "Remove MacroKit's macros")
    removeButton:SetActive(next(ns.char.made) ~= nil and not inCombat)
    removeButton:ClearAllPoints()
    removeButton:SetPoint("LEFT", addAllButton, "RIGHT", L.GAP, 0)
    -- The extras' button stands where the hint is, while there are any.
    extrasButton:SetShown(#extras > 0)
    extrasButton:SetLabel(extrasArmed and "Press again to remove" or ("Remove extras (" .. #extras .. ")"))
    extrasButton:SetActive(not inCombat)
    window.foot.hint:SetShown(#extras == 0)

    -- Options, when open.
    if options and options:IsShown() then
        ticks.auto:SetTicked(ns.char.auto)
        ticks.buffs:SetTicked(ns.db.buffReminder ~= false)
        ticks.tips:SetTicked(ns.db.actionTooltips ~= false)
        ticks.quiet:SetTicked(ns.QuietAll())
        ticks.button:SetTicked(ns.db.minimapButton ~= false)
        ticks.spot:SetLabel("Buff row place: " .. (ns.BuffSpotLabel and ns.BuffSpotLabel() or "?"))
        ticks.spot:SetActive(ns.db.buffReminder ~= false and not inCombat)
        ticks.pad:SetTicked(ns.PadVersionsShown())
        ticks.dim:SetTicked(ns.db.dimIdle ~= false)
        -- The seal check is a paladin's only (Ret Rotation's opener).
        local _, class = UnitClass("player")
        ticks.light:SetShown(ns.Moment.Mine() ~= nil)
        ticks.light:SetTicked(ns.Moment.On())
        ticks.seals:SetShown(class == "PALADIN")
        ticks.seals:SetTicked(ns.char.sealChat ~= false)
    end
end

---------------------------------------------------------------------------
-- Building it
---------------------------------------------------------------------------

local function BuildOptions()
    options = L.Cover(window, "Options")
    local y = -50
    local function Place(widget, height)
        widget:ClearAllPoints()
        widget:SetPoint("TOPLEFT", 18, y)
        widget:SetPoint("RIGHT", options, "RIGHT", -18, 0)
        y = y - (height or 46)
    end
    ticks.auto = L.Tick(options, "Add new macros by themselves as I learn their spells",
        "Keeps " .. (ns.RESERVE or 3) .. " character macro slots free for your own. A macro you remove here is not added back.",
        function() SlashCmdList.MACROKIT(ns.char.auto and "auto off" or "auto on"); ns.RefreshWindow() end)
    Place(ticks.auto)
    ticks.buffs = L.Tick(options, "Show my missing buffs and gathering tracking",
        "A row of buttons on screen: press one to cast that buff. The Missing Buff macro casts the first.",
        function() SlashCmdList.MACROKIT("buffs") end)
    Place(ticks.buffs)
    ticks.spot = L.Button(options, "Buff row place", function() ns.NextBuffSpot(); ns.RefreshWindow() end, nil, 220, 28)
    ticks.spot:ClearAllPoints()
    ticks.spot:SetPoint("TOPLEFT", 48, y + 4)
    y = y - 40
    -- Shift and Ctrl choices as macros of their own, for a controller.
    ticks.pad = L.Tick(options, "Controller versions of Shift and Ctrl choices",
        "In Forever a controller can't hold Shift or Ctrl for a macro, so macros like Crusader Seal or Pick Pocket do the other choice on a button of their own.",
        function()
            ns.db.padVersions = not ns.PadVersionsShown()
            ns.RefreshWindow()
        end)
    Place(ticks.pad)
    -- The short switches sit two to a line (0.25.0 added two, and the
    -- cover has no room for more full-width lines above Done).
    local function Half(widget, column)
        widget:ClearAllPoints()
        if column == 1 then
            widget:SetPoint("TOPLEFT", 18, y)
            widget:SetPoint("RIGHT", options, "CENTER", -8, 0)
        else
            widget:SetPoint("TOPLEFT", options, "TOP", 8, y)
            widget:SetPoint("RIGHT", options, "RIGHT", -18, 0)
            y = y - 34
        end
    end
    ticks.tips = L.Tick(options, "Explain MacroKit's macros in button tooltips", nil,
        function() SlashCmdList.MACROKIT("tooltips"); ns.RefreshWindow() end)
    Half(ticks.tips, 1)
    ticks.quiet = L.Tick(options, "Hide \"Spell is not ready yet\" messages", nil,
        function() SlashCmdList.MACROKIT("quiet") end)
    Half(ticks.quiet, 2)
    ticks.button = L.Tick(options, "Show the minimap button", nil,
        function() SlashCmdList.MACROKIT("button"); ns.RefreshWindow() end)
    Half(ticks.button, 1)
    -- These two were slash commands only before 0.25.0. Both apply at once:
    -- dim greys or lights up the buttons straight away.
    ticks.dim = L.Tick(options, "Gray idle buttons, glow on Missing Buff", nil,
        function() SlashCmdList.MACROKIT("dim"); ns.RefreshWindow() end)
    Half(ticks.dim, 2)
    -- Turning it on lights the buttons for a moment, to show what it looks like.
    ticks.light = L.Tick(options, "Light up a spell when its moment comes", nil,
        function() SlashCmdList.MACROKIT("light") end)
    ticks.seals = L.Tick(options, "Chat line when the Crusader wasn't judged", nil,
        function() SlashCmdList.MACROKIT("seals chat"); ns.RefreshWindow() end)
    Half(ticks.seals, 2)
    ticks.light:ClearAllPoints()
    ticks.light:SetPoint("TOPLEFT", 18, y + 34)
    ticks.light:SetPoint("RIGHT", options, "CENTER", -8, 0)
    options:SetScript("OnShow", function() ns.RefreshWindow() end)
end

local function CreateWindow()
    window = L.Window({ name = addonName .. "Window", title = "MacroKit", icon = "Interface\\Icons\\INV_Misc_Note_01",
        accent = ACCENT, db = ns.db })
    -- Closing the window counts as having seen what was new. Set before
    -- CloseWithPadB, whose hooks must come after it.
    window:SetScript("OnHide", function()
        CloseMenu()
        if options then options:Hide() end
        if ns.Backup.page then ns.Backup.page:Hide() end
        if ns.Training.page then ns.Training.page:Hide() end
        hovered = nil
        ns.char.fresh = {}
        if ns.UpdateBadge then ns.UpdateBadge() end
    end)
    ns.CloseWithPadB(window, addonName .. "Window")

    -- Title bar: Options, then the Spec menu, left of the close button.
    optionsButton = L.Button(window.head, "Options", function()
        CloseMenu()
        ns.Backup.page:Hide()
        ns.Training.page:Hide()
        if options:IsShown() then options:Hide() else options:Show() end
    end, nil, 84, 30)
    optionsButton:SetPoint("RIGHT", window.close, "LEFT", -8, 0)
    specButton = L.Button(window.head, "Spec", function()
        if menu:IsShown() then CloseMenu() else OpenMenu() end
    end, nil, 150, 30)
    specButton:SetPoint("RIGHT", optionsButton, "LEFT", -8, 0)
    local how = L.Button(window.head, "How to use", function()
        -- Closing the window clears the New marks: not for this.
        local fresh = ns.char.fresh
        ns.ShowHowTo(window)
        ns.char.fresh = fresh
    end, nil, 104, 30)
    how:SetPoint("RIGHT", specButton, "LEFT", -8, 0)
    window.how = how
    -- Copies of the action bars (Backup.lua).
    local bars = L.Button(window.head, "My bars", function()
        CloseMenu()
        options:Hide()
        ns.Training.page:Hide()
        local page = ns.Backup.page
        if page:IsShown() then page:Hide() else page:Show() end
    end, nil, 84, 30)
    bars:SetPoint("RIGHT", how, "LEFT", -8, 0)
    window.bars = bars
    -- What the class trainer can teach (Training.lua).
    local train = L.Button(window.head, "Training", function()
        CloseMenu()
        options:Hide()
        ns.Backup.page:Hide()
        local page = ns.Training.page
        if page:IsShown() then page:Hide() else page:Show() end
    end, nil, 84, 30)
    train:SetPoint("RIGHT", bars, "LEFT", -8, 0)
    window.train = train
    window.subtitle:SetPoint("RIGHT", train, "LEFT", -8, 0)     -- cut short, never under the buttons
    window.subtitle:SetWordWrap(false)
    -- With a controller, B shuts an open page first, then the window.
    local function OpenPage()
        return ns.Backup.page:IsShown() and ns.Backup.page or ns.Training.page:IsShown() and ns.Training.page or options:IsShown() and options or nil
    end
    window.padHints = function() return { close = OpenPage() and "Back" or nil } end
    window.padBack = function()
        local open = OpenPage()
        if open then open:Hide() end
        return open ~= nil
    end
    menu = CreateFrame("Frame", addonName .. "SpecMenu", window)
    menu:SetWidth(220)
    menu:SetPoint("TOPRIGHT", specButton, "BOTTOMRIGHT", 0, -4)
    menu:SetFrameStrata("DIALOG")
    menu:EnableMouse(true)
    menu.padCover = true
    if ns.DPad then ns.DPad.Cover(window, menu) end
    L.Fill(menu, 0.08, 0.08, 0.1, 0.98)
    L.Outline(menu, 0.7)
    menu:Hide()

    list = L.List(window.body, {
        rowHeight = RowHeight,
        onSelect = function(row) CloseMenu(); Choose(row.macro.name) end,
        onHover = function(row)
            hovered = row and row.macro or nil
            ShowDetails(hovered or shownMacros[chosen])
        end,
        onDrag = function(row) PickUp(row.macro) end,
        onAction = function(row)
            Choose(row.macro.name)
            if row.mode == "bar" then ns.ToBar(row.macro.name) else ns.AddOne(row.macro) end
        end,
    })
    details = L.Details(window.body)
    details.window = window   -- for its Read all page

    -- The controller's cursor starts on the chosen macro, else the first.
    window.padFirst = function()
        if ns.Backup.page:IsShown() then return ns.Backup.First() end
        if ns.Training.page:IsShown() then return ns.Training.First() end
        for _, row in ipairs(list.rows) do
            if row:IsShown() and row.macro and row.macro.name == chosen then return row end
        end
        local first = list.rows[1]
        return first and first:IsShown() and first or addAllButton
    end

    -- The controller's cursor arriving on a row (or its button) chooses it.
    local follow = window.SmartNavigationOnSelect
    window.SmartNavigationOnSelect = function(self, button)
        if follow then follow(self, button) end
        local row = button and button.lookRow
        if row and row.train then ns.Try("pad reads", ns.Training.Describe, row) end
        if row and row.macro then ns.Try("pad choose", Choose, row.macro.name) end
    end

    addAllButton = L.Button(window.foot, "Add all ready", function() ns.Install(false) end, "go", 150, 34)
    addAllButton:SetPoint("LEFT", L.PAD, 0)
    if ns.DPad then ns.DPad.Go(addAllButton) end
    -- Deleting asks for a second press, within 4 seconds.
    removeButton = L.Button(window.foot, "Remove MacroKit's macros", function()
        if removeArmed then
            removeArmed = false
            ns.Remove()
            return
        end
        removeArmed = true
        Refresh()
        C_Timer.After(4, function()
            if removeArmed then removeArmed = false; ns.RefreshWindow() end
        end)
    end, nil, 150, 34)
    -- Says which ones (the notice line), then asks for a second press.
    extrasButton = L.Button(window.foot, "Remove extras", function()
        if extrasArmed then
            extrasArmed = false
            ns.RemoveExtras()
            return
        end
        extrasArmed = true
        Refresh()
        C_Timer.After(6, function()
            if extrasArmed then extrasArmed = false; ns.RefreshWindow() end
        end)
    end, nil, 150, 34)
    extrasButton:SetPoint("LEFT", removeButton, "RIGHT", L.GAP, 0)
    extrasButton:Hide()
    window.foot.hint:SetText("Drag a row to your bars, or press To bar.\nEvery macro casts your highest rank.")
    window.foot.hint:SetPoint("LEFT", removeButton, "RIGHT", L.GAP, 0)
    BuildOptions()
    ns.Backup.Build(window)
    ns.Training.Build(window)
end

function ns.ToggleWindow()
    if not ns.char then return end
    if not window then CreateWindow() end
    if window:IsShown() then
        window:Hide()
    elseif not ns.HowToFirst(window) then
        Refresh()
        ns.Training.Refresh()      -- its lines are made now: nothing may be made in an open window
        window:Show()
        if ns.UpdateBadge then ns.UpdateBadge() end
        -- Measured again once on screen, in case a font was not ready.
        C_Timer.After(0, function() if window:IsShown() then Refresh() end end)
    end
end

-- The steps "How to use" shows (HowTo.lua). They follow what is switched on,
-- and name the rotation macro of this character's class when it has one.
ns.HOWTO = {
    title = "How to use MacroKit",
    back = "To see this again: How to use, at the top of MacroKit's window.",
    toggle = "ToggleWindow",
    shown = function() return ns.WindowShown() end,
    steps = function()
        local steps = {}
        local function Step(icon, head, text)
            steps[#steps + 1] = { icon = "Interface\\Icons\\" .. icon, head = head, text = text }
        end
        local all = ns.PadHints.PadUI() and ns.PadHints.Fill("{Y} Add all ready", 18) or "Add all ready"
        Step("INV_Misc_Note_01", ns.char.auto and "Your macros add themselves" or "Add your macros", ns.char.auto
            and "MacroKit adds the ones for your class by itself, as you learn their spells."
            or "They're ready-made for your class. Press Add next to one, or " .. all .. " for all of them.")
        Step("INV_Misc_Bag_08", "Put them on your bars", "Press To bar next to a macro. It goes on your first empty button. Bars a mess later? My bars puts them back the way they were.")
        local ok, list = pcall(ns.Wanted)
        for _, macro in ipairs(ok and type(list) == "table" and list or {}) do
            local known, state = pcall(ns.Status, macro)
            -- Only one that can be used now, not one still to be learned.
            if known and state ~= "needs" and type(macro.name) == "string" and macro.name:find("Rotation$") then
                Step("INV_Sword_04", "One button for a whole fight",
                    "Put " .. macro.name .. " on a button and press it again and again. It picks your next spell.")
                break
            end
        end
        if ns.db.buffReminder ~= false then
            Step("Spell_Holy_PowerWordShield", "Missing a buff?",
                "Its icon shows on screen: press it to cast the buff. Or add the Missing Buff macro and use a button.")
        end
        Step("INV_Misc_Book_09", "Leveled up, or changed talents?",
            "MacroKit keeps its macros up to date. A number on its minimap button means there are new ones. Training shows which spells to learn, and what they cost.")
        return steps
    end,
}

function ns.WindowShown()
    return window ~= nil and window:IsShown()
end

-- Listed in the game's own Options > AddOns, with a button that opens the
-- window: that's where many players look first.
local function RegisterSettings()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("MacroKit")
    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetWidth(520)
    text:SetJustifyH("LEFT")
    text:SetText("Ready-made macros for your class and talents, with a row of your missing buffs. Everything is set in MacroKit's window.")
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate,SecureActionButtonTemplate")
    open:SetSize(220, 26)
    -- A secure button can't be anchored to a line of text (the game refuses
    -- and the page is never listed): to the page, just below the text.
    open:SetPoint("TOPLEFT", text:GetParent(), "TOPLEFT", 16, -58 - math.max(15, text.GetStringHeight and tonumber((text:GetStringHeight())) or 30))
    open:SetText("Open MacroKit")
    CloseSettingsThen(open, function()
        if not ns.WindowShown() then ns.ToggleWindow() end
    end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "MacroKit")
    Settings.RegisterAddOnCategory(category)
end
ns.Try("RegisterSettings", RegisterSettings)

-- The action bars changing: the To bar buttons follow.
local barWatcher = CreateFrame("Frame")
pcall(barWatcher.RegisterEvent, barWatcher, "ACTIONBAR_SLOT_CHANGED")
for _, event in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do pcall(barWatcher.RegisterEvent, barWatcher, event) end
-- At login every bar slot fires this at once: one refresh a moment later.
local barPending = false
barWatcher:SetScript("OnEvent", function()
    if barPending then return end
    barPending = true
    C_Timer.After(0.2, function()
        barPending = false
        ns.RefreshWindow()
    end)
end)

-- The minimap badge looks at every macro, so a burst of changes (a
-- level-up saving each macro again) counts them once, a moment later.
local badgePending = false
local function ScheduleBadge()
    if not ns.UpdateBadge or badgePending then return end
    badgePending = true
    C_Timer.After(0.2, function()
        badgePending = false
        ns.UpdateBadge()
    end)
end

-- Called whenever macros, spells, spec or combat change.
function ns.RefreshWindow()
    ScheduleBadge()
    if window and window:IsShown() then
        Refresh()
        if ns.Backup.page:IsShown() then ns.Backup.Refresh() end
        if ns.Training.page:IsShown() then ns.Training.Refresh() end
    end
end

-- For the tests: the window's parts.
function ns.WindowParts()
    return { window = window, list = list, details = details, options = options, ticks = ticks,
        addAll = addAllButton, remove = removeButton, spec = specButton, optionsButton = optionsButton }
end
