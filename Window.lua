local addonName, ns = ...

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
--               its own Add or To bar button.
--   Details     the chosen macro (or the one under the mouse or the
--               controller's cursor): what it does, its text, what it needs,
--               and its buttons.
--   Bottom      Add all ready (the controller's Y), Remove MacroKit's macros.

local L = ns.Look
local ACCENT = { 0.85, 0.63, 0.40 }
local MENU_ROW = 26

local window, list, details, menu, specButton, optionsButton, options
local addAllButton, removeButton
local menuRows = {}
local ticks = {}
local chosen, hovered          -- the chosen macro's name; the macro under the mouse
local removeArmed, removeOneArmed = false, nil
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
-- The controller's Shift: macros with [mod:shift] need one
---------------------------------------------------------------------------

-- On a controller the game only counts Shift as held while the button named
-- in its setting GamePadEmulateShift is held. A handheld's back button set
-- to send the keyboard's Shift is not seen with the controller's buttons,
-- so the flip in these macros never happens (the author's Legion Go,
-- 2026-12-05). Set a controller button here instead.
local SHIFT_CVAR = "GamePadEmulateShift"
local SHIFT_CHOICES = {
    { key = "PADLSTICK", label = "Left stick press (L3)" },
    { key = "PADRSTICK", label = "Right stick press (R3)" },
    { key = "PADPADDLE1", label = "Back paddle 1" },
    { key = "PADPADDLE2", label = "Back paddle 2" },
    { key = "PADLTRIGGER", label = "Left trigger (LT)" },
    { key = "PADRTRIGGER", label = "Right trigger (RT)" },
    { key = "PADLSHOULDER", label = "Left bumper (LB)" },
    { key = "NONE", label = "None" },
}

function ns.PadShift()
    if not (C_CVar and C_CVar.GetCVar) then return nil end
    local ok, value = pcall(C_CVar.GetCVar, SHIFT_CVAR)
    if not ok or type(value) ~= "string" then return nil end
    return value
end

function ns.PadShiftLabel(value)
    value = value or ns.PadShift()
    if value == nil then return nil end
    if value == "" or value == "NONE" then return "None" end
    for _, choice in ipairs(SHIFT_CHOICES) do
        if choice.key == value then return choice.label end
    end
    return value
end

-- Steps the controller's Shift to the next button on the list.
function ns.NextPadShift()
    if InCombatLockdown() or not (C_CVar and C_CVar.SetCVar) then return end
    local now, next = ns.PadShift(), 1
    for index, choice in ipairs(SHIFT_CHOICES) do
        if choice.key == now then next = index % #SHIFT_CHOICES + 1 end
    end
    local key = SHIFT_CHOICES[next].key
    if pcall(C_CVar.SetCVar, SHIFT_CVAR, key) then
        ns.Print("Controller Shift: " .. SHIFT_CHOICES[next].label .. ". Hold it and press a macro's button for its Shift choice.")
    end
    ns.RefreshWindow()
end

-- A line for the details of a macro that has a Shift choice.
local function ShiftHint(body)
    if not (type(body) == "string" and body:find("mod:shift", 1, true)) then return nil end
    local label = ns.PadShiftLabel()
    if label == nil then return "Hold Shift as you press it for its second choice." end
    if label == "None" then
        return "Hold Shift as you press it for its second choice. On a controller, pick a Shift button in Options first."
    end
    return "Hold Shift as you press it for its second choice. On a controller, Shift is " .. label .. "."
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
    if where == "ready" then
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
    local shift = ShiftHint(info.body)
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
    row.desc:SetText(macro.desc or "")
    row.tag:SetText(ns.char.fresh[macro.name] and "|cffff5050New|r" or "")
    row.mode = nil
    if where == "ready" then
        row.status:SetText("")
        row.mode = "add"
        row.add:SetLabel("Add")
        row.add:Show()
        row.add:SetActive(not inCombat)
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
        .. (specLabel and ("  |cff999999-|r  " .. specLabel) or ""))
    if macros and hasSpecs then
        specButton:SetLabel("Spec: " .. specLabel .. "  v")
        specButton:Show()
    else
        specButton:Hide()
        CloseMenu()
    end

    -- Sort into the three headings.
    local onBars = ns.MacrosOnBars and ns.MacrosOnBars() or {}
    local ready, have, later, bars = {}, {}, {}, 0
    for _, macro in ipairs(macros or {}) do
        local where = Where(macro, onBars)
        if where == "ready" then ready[#ready + 1] = macro
        elseif where == "needs" then later[#later + 1] = macro
        else
            have[#have + 1] = macro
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
    Section("Ready to add", ready)
    Section("In your macros", have)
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
    if #stale > 0 then
        L.SetNotice(window, #stale .. " macro" .. (#stale > 1 and "s" or "") .. " MacroKit added no longer fit your spec: "
            .. table.concat(stale, ", ") .. ".", "Clear them", function() ns.ClearStale() end, true, not inCombat)
    elseif inCombat then
        L.SetNotice(window, "In a fight: macros can't be added or changed until it's over.")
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
    addAllButton:SetActive(addable > 0 and not inCombat)
    removeButton:SetLabel(removeArmed and "Press again to remove them" or "Remove MacroKit's macros")
    removeButton:SetActive(next(ns.char.made) ~= nil and not inCombat)
    removeButton:ClearAllPoints()
    removeButton:SetPoint("LEFT", addAllButton, "RIGHT", L.GAP, 0)

    -- Options, when open.
    if options and options:IsShown() then
        ticks.auto:SetTicked(ns.char.auto)
        ticks.buffs:SetTicked(ns.db.buffReminder ~= false)
        ticks.tips:SetTicked(ns.db.actionTooltips ~= false)
        ticks.button:SetTicked(ns.db.minimapButton ~= false)
        ticks.spot:SetLabel("Buff row place: " .. (ns.BuffSpotLabel and ns.BuffSpotLabel() or "?"))
        ticks.spot:SetActive(ns.db.buffReminder ~= false and not inCombat)
        local shift = ns.PadShiftLabel()
        ticks.shift:SetLabel(shift and ("Shift: " .. shift) or "Not in this game")
        ticks.shift:SetActive(shift ~= nil and not inCombat)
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
    -- The controller's Shift, for the macros with a Shift choice.
    ticks.shiftText = L.Text(options, "GameFontHighlight")
    ticks.shiftText:SetPoint("TOPLEFT", 20, y - 4)
    ticks.shiftText:SetText("Controller Shift button")
    ticks.shift = L.Button(options, "Shift", function() ns.NextPadShift() end, nil, 230, 28)
    ticks.shift:SetPoint("TOPLEFT", 260, y + 2)
    ticks.shiftNote = L.Text(options, "GameFontDisableSmall", "LEFT", true)
    ticks.shiftNote:SetPoint("TOPLEFT", 20, y - 30)
    ticks.shiftNote:SetPoint("RIGHT", options, "RIGHT", -18, 0)
    ticks.shiftNote:SetText("Held, it works as Shift for macros like Seal or Strike. A handheld's back button set to the keyboard's "
        .. "Shift doesn't count: set the back button to a stick press (L3 or R3) in the handheld's own controller settings, then pick it here.")
    y = y - 76
    ticks.tips = L.Tick(options, "Explain MacroKit's macros in action button tooltips", nil,
        function() SlashCmdList.MACROKIT("tooltips"); ns.RefreshWindow() end)
    Place(ticks.tips, 34)
    ticks.button = L.Tick(options, "Show the minimap button", nil,
        function() SlashCmdList.MACROKIT("button"); ns.RefreshWindow() end)
    Place(ticks.button, 34)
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
        hovered = nil
        ns.char.fresh = {}
        if ns.UpdateBadge then ns.UpdateBadge() end
    end)
    ns.CloseWithPadB(window, addonName .. "Window")

    -- Title bar: Options, then the Spec menu, left of the close button.
    optionsButton = L.Button(window.head, "Options", function()
        CloseMenu()
        if options:IsShown() then options:Hide() else options:Show() end
    end, nil, 84, 30)
    optionsButton:SetPoint("RIGHT", window.close, "LEFT", -8, 0)
    specButton = L.Button(window.head, "Spec", function()
        if menu:IsShown() then CloseMenu() else OpenMenu() end
    end, nil, 150, 30)
    specButton:SetPoint("RIGHT", optionsButton, "LEFT", -8, 0)
    menu = CreateFrame("Frame", addonName .. "SpecMenu", window)
    menu:SetWidth(220)
    menu:SetPoint("TOPRIGHT", specButton, "BOTTOMRIGHT", 0, -4)
    menu:SetFrameStrata("DIALOG")
    menu:EnableMouse(true)
    menu.padCover = true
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

    -- The controller's cursor arriving on a row (or its button) chooses it.
    local follow = window.SmartNavigationOnSelect
    window.SmartNavigationOnSelect = function(self, button)
        if follow then follow(self, button) end
        local row = button and button.lookRow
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
    window.foot.hint:SetText("Drag a row onto your bars, or press To bar.\nEvery macro casts your highest rank.")
    window.foot.hint:SetWidth(280)
    BuildOptions()
end

function ns.ToggleWindow()
    if not ns.char then return end
    if not window then CreateWindow() end
    if window:IsShown() then
        window:Hide()
    else
        Refresh()
        window:Show()
        if ns.UpdateBadge then ns.UpdateBadge() end
        -- Measured again once on screen, in case a font was not ready.
        C_Timer.After(0, function() if window:IsShown() then Refresh() end end)
    end
end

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
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    open:SetSize(220, 26)
    open:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -12)
    open:SetText("Open MacroKit")
    open:SetScript("OnClick", function()
        if SettingsPanel and SettingsPanel.IsShown and SettingsPanel:IsShown() and HideUIPanel then pcall(HideUIPanel, SettingsPanel) end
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
barWatcher:SetScript("OnEvent", function() ns.RefreshWindow() end)

-- Called whenever macros, spells, spec or combat change.
function ns.RefreshWindow()
    if ns.UpdateBadge then ns.UpdateBadge() end
    if window and window:IsShown() then Refresh() end
end

-- For the tests: the window's parts.
function ns.WindowParts()
    return { window = window, list = list, details = details, options = options, ticks = ticks,
        addAll = addAllButton, remove = removeButton, spec = specButton, optionsButton = optionsButton }
end
