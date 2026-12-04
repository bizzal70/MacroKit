local addonName, ns = ...

-- The MacroKit window. At the top, the character's class and a Spec menu
-- (Every spec, or one specialization, to look at its macros). Under that,
-- two tabs: "Ready to use" (macros whose spells are known: in the macro
-- list, or ready to add) and "Not learned yet" (macros waiting on a spell).
-- Ready macros can be added one at a time or all at once; macros already in
-- the list can be dragged, or clicked up, straight onto the action bars.
-- Drawn from plain colours and the game's own icons, so it ships no images.

local ACCENT_R, ACCENT_G, ACCENT_B = 0.85, 0.63, 0.40
local WIDTH = 440
local HEADER_HEIGHT = 38
local PADDING = 14
local ROW_HEIGHT = 36
local TAB_TOP = HEADER_HEIGHT + 40      -- the tabs sit under the class line
local TAB_HEIGHT = 26
local LIST_TOP = TAB_TOP + TAB_HEIGHT + 8
local FOOTER_HEIGHT = 120
local HOW_HEIGHT = 84                    -- the How it works panel under the list
-- Shown in the How it works panel while no macro is hovered: how to get
-- a macro onto an action bar, then how to read about one.
local HOW_HINT = "Ready to add? Click Add. Then click To bar to put it on the first empty button of your "
    .. "action bars (or drag the macro's line onto a button). Hover over a macro to see how it works."
local MENU_ROW = 22
local QUESTION_MARK = 134400

local window, classLine, specButton, menu, emptyText, specNote, addAllButton, removeButton, autoBox, buffBox, buffSpotButton
local howPanel, howTitle, howText
local staleBar, staleText, staleButton
local STALE_HEIGHT = 30
local tabs = {}
local rows = {}
local menuRows = {}

-- What the window is showing. The spec comes from ns.ActiveSpec(), or from
-- ns.char.view when a spec has been picked in the menu (kept per
-- character). tab: "ready" or "later".
local tab = "ready"
-- Remove asks for a second press within a few seconds.
local removeArmed = false
local function SavePoint()
    local point, _, relativePoint, x, y = window:GetPoint()
    if point then ns.db.windowPoint = { point, relativePoint, x, y } end
end

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Outline(frame, alpha)
    local function Edge(point1, point2, isVertical)
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, alpha)
        edge:SetPoint(point1)
        edge:SetPoint(point2)
        if isVertical then edge:SetWidth(1) else edge:SetHeight(1) end
    end
    Edge("TOPLEFT", "TOPRIGHT", false)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", false)
    Edge("TOPLEFT", "BOTTOMLEFT", true)
    Edge("TOPRIGHT", "BOTTOMRIGHT", true)
end

local function Label(parent, font, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    return label
end

-- A small framed button. SetActive greys it out when it cannot be used.
local function TextButton(parent, width, text, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, 22)
    Fill(button, 1, 1, 1, 0.07)
    Outline(button, 0.35)
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.12)
    local label = Label(button, "GameFontHighlightSmall", "CENTER")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.label = label
    button:SetScript("OnClick", function(self)
        if self.active ~= false then onClick(self) end
    end)
    function button.SetActive(self, active)
        self.active = active
        if active then label:SetTextColor(1, 1, 1) else label:SetTextColor(0.45, 0.45, 0.45) end
    end
    button.label = label
    return button
end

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
    return QUESTION_MARK
end

-- Puts a macro on the cursor, ready to drop onto an action bar.
local function PickUp(macro)
    if not macro or not ns.Exists(macro.name) then return end
    pcall(PickupMacro, macro.name)
end

-- The How it works panel shows the macro the mouse is over.
local function ShowHow(macro)
    if macro and macro.how then
        howTitle:SetText("How " .. macro.name .. " works")
        howText:SetText(macro.how)
    else
        howTitle:SetText("Putting a macro on your bar")
        howText:SetText(HOW_HINT)
    end
end

local function ShowTooltip(row)
    local macro = row.macro
    if not macro then return end
    ShowHow(macro)
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:AddLine(macro.name)
    if macro.how then
        GameTooltip:AddLine(macro.how, 1, 1, 1, true)
    elseif macro.desc then
        GameTooltip:AddLine(macro.desc, 1, 1, 1, true)
    end
    GameTooltip:AddLine(" ")
    for line in ((macro == ns.BUFF_MACRO and macro.body or ns.BodyFor(macro)) .. "\n"):gmatch("(.-)\n") do
        GameTooltip:AddLine(line, 0.6, 0.8, 1)
    end
    GameTooltip:AddLine(" ")
    local status, missing = ns.Status(macro)
    if status == "have" then
        GameTooltip:AddLine("Click To bar, or drag it onto an action button.", 0.25, 1, 0.25, true)
    elseif status == "ready" then
        GameTooltip:AddLine("Click Add to put it in your macros.", 1, 0.82, 0, true)
    else
        GameTooltip:AddLine("Learn " .. missing .. " to use this macro.", 0.6, 0.6, 0.6, true)
    end
    GameTooltip:Show()
end

local function CreateRow(index)
    local row = CreateFrame("Button", nil, window)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", PADDING, -(LIST_TOP + (index - 1) * ROW_HEIGHT))
    row:SetPoint("TOPRIGHT", -PADDING, -(LIST_TOP + (index - 1) * ROW_HEIGHT))
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.06)
    if index % 2 == 0 then Fill(row, 1, 1, 1, 0.025) end

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(28, 28)
    row.icon:SetPoint("LEFT", 2, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = Label(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -1)
    row.desc = Label(row, "GameFontDisableSmall")
    row.desc:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.desc:SetWidth(WIDTH - PADDING * 2 - 40 - 70)
    -- The status sits on the name's line, at the right, so it never runs
    -- into the description below.
    row.status = Label(row, "GameFontHighlightSmall", "RIGHT")
    row.status:SetPoint("TOPRIGHT", -70, -4)
    row.name:SetPoint("RIGHT", row.status, "LEFT", -8, 0)
    -- Add (not in the macro list yet) or To bar (in it, not on a bar yet).
    row.add = TextButton(row, 56, "Add", function()
        if row.toBar then ns.ToBar(row.macro.name) else ns.AddOne(row.macro) end
    end)
    row.add:SetPoint("RIGHT", -4, 0)

    row:RegisterForDrag("LeftButton")
    row:SetScript("OnDragStart", function() PickUp(row.macro) end)
    row:SetScript("OnClick", function() PickUp(row.macro) end)
    row:SetScript("OnEnter", ShowTooltip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    rows[index] = row
    return row
end

---------------------------------------------------------------------------
-- The Spec menu: a button that opens a short list of choices.
---------------------------------------------------------------------------

local function CloseMenu()
    if menu then menu:Hide() end
end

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
            hover:SetColorTexture(1, 1, 1, 0.12)
            option.mark = option:CreateTexture(nil, "ARTWORK")
            option.mark:SetSize(4, MENU_ROW - 8)
            option.mark:SetPoint("LEFT", 4, 0)
            option.mark:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
            option.label = Label(option, "GameFontHighlightSmall")
            option.label:SetPoint("LEFT", 14, 0)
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

local function SetTab(button, selected)
    button.selected = selected
    button.underline:SetShown(selected)
    if selected then
        button.label:SetTextColor(1, 0.9, 0.75)
    else
        button.label:SetTextColor(0.6, 0.6, 0.6)
    end
end

local function Refresh()
    local _, spec = ns.ClassAndSpec()
    local list, class, shown = ns.WindowList(ns.char.view or ns.ActiveSpec())
    local className = ns.ClassAndSpecNames()
    local r, g, b = ClassColour(class)
    classLine:SetText(className or "Your class")
    classLine:SetTextColor(r, g, b)

    -- The Spec menu's button shows what is being looked at.
    local hasSpecs = ns.SpecChoices() ~= nil
    if list and hasSpecs then
        local label = shown == "shared" and "Every spec" or ns.SpecName(class, shown)
        specButton.label:SetText("Spec: " .. label .. "  v")
        specButton:Show()
    else
        specButton:Hide()
        CloseMenu()
    end

    -- Sort the macros into the two tabs.
    local ready, later = {}, {}
    for _, macro in ipairs(list or {}) do
        if ns.Status(macro) == "needs" then later[#later + 1] = macro else ready[#ready + 1] = macro end
    end
    tabs.ready.label:SetText("Ready to use (" .. #ready .. ")")
    tabs.later.label:SetText("Not learned yet (" .. #later .. ")")
    SetTab(tabs.ready, tab == "ready")
    SetTab(tabs.later, tab == "later")
    for _, button in pairs(tabs) do button:SetShown(list ~= nil) end

    local inCombat = InCombatLockdown()
    local onBars = ns.MacrosOnBars and ns.MacrosOnBars() or {}
    local shownList = tab == "ready" and ready or later
    local count, addable = 0, 0
    for index, macro in ipairs(shownList) do
        count = index
        local row = rows[index] or CreateRow(index)
        row.macro = macro
        row.icon:SetTexture(Icon(macro))
        row.name:SetText(macro.name)
        row.desc:SetText(macro.desc or "")
        local status, missing = ns.Status(macro)
        local isNew = ns.char.fresh[macro.name] and "|cffff4040New|r  " or ""
        row.toBar = false
        if status == "have" then
            row.icon:SetDesaturated(false)
            if onBars[macro.name] then
                row.status:SetText(isNew .. "|cff40ff40On your bars|r")
                row.add:Hide()
            else
                row.status:SetText(isNew .. "|cff40ff40In your macros|r")
                row.toBar = true
                row.add.label:SetText("To bar")
                row.add:Show()
                row.add:SetActive(not inCombat)
            end
        elseif status == "ready" then
            row.status:SetText(isNew .. "|cffffd100Ready to add|r")
            row.icon:SetDesaturated(false)
            row.add.label:SetText("Add")
            row.add:Show()
            row.add:SetActive(not inCombat)
        else
            row.status:SetText("|cff808080Needs " .. missing .. "|r")
            row.icon:SetDesaturated(true)
            row.add:Hide()
        end
        row:Show()
    end
    for index = count + 1, #rows do rows[index]:Hide() end
    for _, macro in ipairs(ready) do
        if ns.Status(macro) == "ready" then addable = addable + 1 end
    end

    -- What to say when there is nothing to list.
    local message
    if not list then
        message = ("There are no macros for %s yet."):format(className or "your class")
    elseif count == 0 and tab == "ready" then
        message = "Nothing ready yet: the spells these macros need are not learned. See Not learned yet (" .. #later .. ")."
    elseif count == 0 then
        message = "You know every spell these macros need."
    end
    emptyText:SetText(message or "")
    emptyText:SetShown(message ~= nil)

    -- Before a spec is chosen, a word on where its macros will come from.
    local noteHeight = 0
    if list and hasSpecs and spec == nil and shown == "shared" then
        specNote:SetText("Your spec shows once you learn a talent spell. Until then, pick yours in the Spec menu.")
        specNote:ClearAllPoints()
        specNote:SetPoint("TOPLEFT", PADDING, -(LIST_TOP + math.max(count, message and 1 or 0) * ROW_HEIGHT + 6))
        specNote:Show()
        noteHeight = 26
    else
        specNote:Hide()
    end

    local listHeight = math.max(count, 1) * ROW_HEIGHT + noteHeight
    if not list then listHeight = 40 end
    -- How it works sits between the list and the buttons, while there are
    -- macros to explain.
    local howHeight = 0
    if list and count > 0 then
        howPanel:ClearAllPoints()
        howPanel:SetPoint("TOPLEFT", PADDING, -(LIST_TOP + listHeight + 6))
        howPanel:SetPoint("TOPRIGHT", -PADDING, -(LIST_TOP + listHeight + 6))
        howPanel:Show()
        howHeight = HOW_HEIGHT + 6
    else
        howPanel:Hide()
    end
    -- After a respec: the old spec's macros, with a button to clear them.
    local stale = list and ns.StaleMacros() or {}
    local staleHeight = 0
    if #stale > 0 then
        staleText:SetText(#stale .. " macro" .. (#stale > 1 and "s" or "") .. " from your old spec no longer fit.")
        staleButton.label:SetText("Clear them")
        staleButton:SetActive(not inCombat)
        staleBar:Show()
        staleHeight = STALE_HEIGHT
    else
        staleBar:Hide()
    end
    local height = LIST_TOP + listHeight + howHeight + staleHeight + FOOTER_HEIGHT
    window:SetHeight(height)
    -- Taller or wider than the screen (a handheld, a big interface scale):
    -- the whole window is scaled down to fit.
    local okSize, screenWidth, screenHeight = pcall(function() return UIParent:GetWidth(), UIParent:GetHeight() end)
    local scale = 1
    if okSize and type(screenWidth) == "number" and screenWidth > 0 and type(screenHeight) == "number" and screenHeight > 0 then
        scale = math.min(1, screenWidth * 0.95 / WIDTH, screenHeight * 0.92 / height)
    end
    window:SetScale(scale)
    ns.windowScale = scale

    addAllButton.label:SetText(addable > 0 and ("Add all missing (" .. addable .. ")") or "Add all missing")
    addAllButton:SetActive(addable > 0 and not inCombat)
    removeButton:SetActive(next(ns.char.made) ~= nil and not inCombat)
    removeButton.label:SetText(removeArmed and "Press again to remove them" or "Remove MacroKit's macros")
    autoBox.tick:SetShown(ns.char.auto and true or false)
    buffBox.tick:SetShown(ns.db.buffReminder ~= false)
    buffSpotButton.label:SetText("Position: " .. (ns.BuffSpotLabel and ns.BuffSpotLabel() or "?"))
    buffSpotButton:SetActive(ns.db.buffReminder ~= false and not inCombat)
end

local function CreateTab(key, x, width)
    local button = CreateFrame("Button", nil, window)
    button:SetSize(width, TAB_HEIGHT)
    button:SetPoint("TOPLEFT", x, -TAB_TOP)
    Fill(button, 1, 1, 1, 0.04)
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.08)
    button.label = Label(button, "GameFontNormal", "CENTER")
    button.label:SetPoint("CENTER")
    button.underline = button:CreateTexture(nil, "ARTWORK")
    button.underline:SetPoint("BOTTOMLEFT")
    button.underline:SetPoint("BOTTOMRIGHT")
    button.underline:SetHeight(2)
    button.underline:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
    button:SetScript("OnClick", function()
        tab = key
        CloseMenu()
        Refresh()
    end)
    tabs[key] = button
    return button
end

local function CreateWindow()
    window = CreateFrame("Frame", addonName .. "Window", UIParent)
    window:SetWidth(WIDTH)
    -- Where it was last dragged to, or the middle.
    local saved = ns.db.windowPoint
    if type(saved) == "table" and saved[1] then
        window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        window:SetPoint("CENTER")
    end
    window:SetFrameStrata("HIGH")
    window:SetToplevel(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:Hide()
    -- Closing the window counts as having seen what was new.
    window:SetScript("OnHide", function()
        CloseMenu()
        ns.char.fresh = {}
        if ns.UpdateBadge then ns.UpdateBadge() end
    end)
    Fill(window, 0.05, 0.05, 0.06, 0.97)
    Outline(window, 0.55)
    -- Lets Escape close the window.
    tinsert(UISpecialFrames, addonName .. "Window")

    ns.CloseWithPadB(_G[addonName .. "Window"], addonName .. "Window")
    local header = CreateFrame("Frame", nil, window)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(HEADER_HEIGHT)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() window:StartMoving() end)
    header:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        SavePoint()
    end)
    Fill(header, 0.16, 0.12, 0.08, 1)
    local title = Label(header, "GameFontNormalLarge")
    title:SetPoint("LEFT", PADDING, 0)
    title:SetText("MacroKit")
    title:SetTextColor(1, 0.9, 0.75)

    local close = CreateFrame("Button", nil, header)
    close:SetSize(HEADER_HEIGHT, HEADER_HEIGHT)
    close:SetPoint("RIGHT")
    local closeHover = close:CreateTexture(nil, "HIGHLIGHT")
    closeHover:SetAllPoints()
    closeHover:SetColorTexture(0.9, 0.2, 0.2, 0.45)
    -- The cross is two drawn strokes, so it needs no font glyph or texture.
    for _, direction in ipairs({ 1, -1 }) do
        local stroke = close:CreateLine(nil, "ARTWORK")
        stroke:SetThickness(2)
        stroke:SetColorTexture(0.9, 0.9, 0.9, 1)
        stroke:SetStartPoint("CENTER", close, -6, 6 * direction)
        stroke:SetEndPoint("CENTER", close, 6, -6 * direction)
    end
    close:SetScript("OnClick", function() window:Hide() end)

    -- The class, in its colour, and the Spec menu beside it.
    classLine = Label(window, "GameFontNormalLarge")
    classLine:SetPoint("TOPLEFT", PADDING, -(HEADER_HEIGHT + 12))
    specButton = TextButton(window, 200, "Spec", function()
        if menu:IsShown() then CloseMenu() else OpenMenu() end
    end)
    specButton:SetPoint("TOPRIGHT", -PADDING, -(HEADER_HEIGHT + 8))
    menu = CreateFrame("Frame", addonName .. "SpecMenu", window)
    menu:SetWidth(200)
    menu:SetPoint("TOPRIGHT", specButton, "BOTTOMRIGHT", 0, -2)
    menu:SetFrameStrata("DIALOG")
    menu:EnableMouse(true)
    Fill(menu, 0.08, 0.08, 0.1, 0.98)
    Outline(menu, 0.6)
    menu:Hide()

    -- The two tabs, side by side across the window.
    local tabWidth = (WIDTH - PADDING * 2 - 6) / 2
    CreateTab("ready", PADDING, tabWidth)
    CreateTab("later", PADDING + tabWidth + 6, tabWidth)

    emptyText = Label(window, "GameFontHighlight")
    emptyText:SetPoint("TOPLEFT", PADDING, -(LIST_TOP + 10))
    emptyText:SetWidth(WIDTH - PADDING * 2)
    emptyText:SetWordWrap(true)

    specNote = Label(window, "GameFontDisableSmall")
    specNote:SetWidth(WIDTH - PADDING * 2)
    specNote:SetWordWrap(true)

    -- How it works: a framed panel whose text follows the hovered macro.
    howPanel = CreateFrame("Frame", addonName .. "HowPanel", window)
    howPanel:SetHeight(HOW_HEIGHT)
    Fill(howPanel, 1, 1, 1, 0.04)
    Outline(howPanel, 0.3)
    howTitle = Label(howPanel, "GameFontNormal")
    howTitle:SetPoint("TOPLEFT", 10, -8)
    howText = Label(howPanel, "GameFontHighlightSmall")
    howText:SetPoint("TOPLEFT", howTitle, "BOTTOMLEFT", 0, -5)
    howText:SetWidth(WIDTH - PADDING * 2 - 20)
    howText:SetWordWrap(true)
    howText:SetJustifyV("TOP")
    ShowHow(nil)

    -- Footer: add everything, take back what MacroKit added, and the
    -- automatic adding switch.
    staleBar = CreateFrame("Frame", addonName .. "StaleBar", window)
    staleBar:SetHeight(STALE_HEIGHT - 6)
    staleBar:SetPoint("BOTTOMLEFT", PADDING, FOOTER_HEIGHT)
    staleBar:SetPoint("BOTTOMRIGHT", -PADDING, FOOTER_HEIGHT)
    Fill(staleBar, 0.9, 0.5, 0.1, 0.15)
    Outline(staleBar, 0.5)
    staleText = Label(staleBar, "GameFontHighlightSmall")
    staleText:SetPoint("LEFT", 8, 0)
    staleButton = TextButton(staleBar, 90, "Clear them", function() ns.ClearStale() end)
    staleButton:SetPoint("RIGHT", -4, 0)
    staleBar:Hide()

    addAllButton = TextButton(window, 170, "Add all missing", function() ns.Install(false) end)
    addAllButton:SetPoint("BOTTOMLEFT", PADDING, 86)
    if ns.DPad then ns.DPad.Go(addAllButton) end
    -- Deleting asks for a second press, within 4 seconds.
    removeButton = TextButton(window, 200, "Remove MacroKit's macros", function()
        if removeArmed then
            removeArmed = false
            ns.Remove()
            return
        end
        removeArmed = true
        Refresh()
        C_Timer.After(4, function()
            if removeArmed then
                removeArmed = false
                ns.RefreshWindow()
            end
        end)
    end)
    removeButton:SetPoint("BOTTOMRIGHT", -PADDING, 86)

    -- A tick box row: label, where, and what a click does.
    local function TickBox(text, y, onClick)
        local row = CreateFrame("Button", nil, window)
        row:SetSize(WIDTH - PADDING * 2, 20)
        row:SetPoint("BOTTOMLEFT", PADDING, y)
        local box = CreateFrame("Frame", nil, row)
        box:SetSize(14, 14)
        box:SetPoint("LEFT", 2, 0)
        Fill(box, 0, 0, 0, 0.5)
        Outline(box, 0.7)
        row.tick = box:CreateTexture(nil, "ARTWORK")
        row.tick:SetPoint("TOPLEFT", 3, -3)
        row.tick:SetPoint("BOTTOMRIGHT", -3, 3)
        row.tick:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
        local label = Label(row, "GameFontHighlightSmall")
        label:SetPoint("LEFT", box, "RIGHT", 8, 0)
        label:SetText(text)
        row:SetScript("OnClick", onClick)
        return row
    end
    autoBox = TickBox("Add new macros by themselves as I learn their spells", 58, function()
        SlashCmdList.MACROKIT(ns.char.auto and "auto off" or "auto on")
    end)
    buffBox = TickBox("Show my missing buffs and tracking", 36, function()
        SlashCmdList.MACROKIT("buffs")
    end)
    -- Steps the buff row through set spots on screen: works with a gamepad.
    -- On its own line under its tick box, so a long label never runs into it.
    buffSpotButton = TextButton(window, 220, "Position", function()
        ns.NextBuffSpot()
        ns.RefreshWindow()
    end)
    buffSpotButton:SetPoint("BOTTOMLEFT", PADDING + 24, 10)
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
barWatcher:SetScript("OnEvent", function() ns.RefreshWindow() end)

-- Called whenever macros, spells, spec or combat change.
function ns.RefreshWindow()
    if ns.UpdateBadge then ns.UpdateBadge() end
    if window and window:IsShown() then
        Refresh()
    end
end
