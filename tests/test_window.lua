-- The MacroKit window and minimap button, for a Forever paladin: first with
-- no talents (picking a spec in the menu), then with Retribution talents,
-- then a warrior.
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Has(name) return GetMacroIndexByName(name) > 0 end

SPEC = nil
Learn("Seal of Righteousness", "Seal of the Crusader", "Judgement", "Holy Strike", "Holy Light", "Blessing of Might")
SPELL_IDS["Flash of Light"] = 77     -- the client knows it; this character has not learned it
CreateMacro("Heal", 1, "/say my own", true)

Fire("ADDON_LOADED", "MacroKit")
SlashCmdList.MACROKIT("auto off")    -- so the window starts from a clean macro list
check(MacroKitDB and ns.db.minimapButton == true, "account-wide settings start with the minimap button on")
check(MacroKitMinimapButton and MacroKitMinimapButton.__shown, "the minimap button shows")

-- 0.30.0: what MacroKit offers, for SecondOpinion's macro check.
do
    local offers = MacroKit_Offers()
    local byName = {}
    for _, o in ipairs(offers or {}) do byName[o.name] = o end
    check(byName["Holy Strike"] and byName["Holy Strike"].status == "ready" and byName["Holy Strike"].body:find("/cast", 1, true),
        "MacroKit_Offers lists what it would add, with its status and body")
    check(byName["Holy Strike"].spells[1] ~= nil, "with the spells it needs")
end

-- Reading the window back.
local function AllTexts()
    local found = {}
    for _, r in ipairs(regions) do
        if r.__text and r.__shown ~= false and r.__parent.__shown ~= false then found[#found + 1] = r.__text end
    end
    return table.concat(found, " | ")
end
local function Rows()
    local list = {}
    for _, f in ipairs(Frames()) do
        if rawget(f, "macro") and rawget(f, "status") and f.__shown then list[#list + 1] = f end
    end
    return list
end
local function RowFor(name)
    for _, row in ipairs(Rows()) do if row.macro.name == name then return row end end
end
local function Button(pattern)
    for _, f in ipairs(Frames()) do
        if rawget(f, "label") and f.label.__text and f.label.__text:find(pattern) then return f end
    end
end
local function Click(f) f.__scripts.OnClick(f) end
local function MenuOptions()
    local list = {}
    for _, f in ipairs(Frames()) do
        if rawget(f, "key") ~= nil and f.__shown then list[#list + 1] = f end
    end
    return list
end
-- The badge's number, or "" while the badge is hidden.
local function Badge()
    if not MacroKitMinimapBadge.__shown then return "" end
    return MacroKitMinimapBadge.count.__text
end

-- The minimap button counts the macros ready to add.
Fire("PLAYER_ENTERING_WORLD")
RunAfters()
check(Badge() == "4", "the minimap button shows how many macros are ready to add: " .. tostring(Badge()))
check(MacroKitMinimapBadge.__shown, "on a red badge")

-- "How to use": first, once, for a new player (HowTo.lua).
do
    local page
    local function Heads() local all = {} for _, s in ipairs(page.steps) do local t = s.head:GetText() if t and t ~= "" then all[#all + 1] = t end end return table.concat(all, " / ") end
    local function Close() page:Hide(); page.__scripts.OnHide(page) end      -- the game says so when a window closes
    check(ns.db.howToDue == true, "how to use: due for a new install")
    Click(MacroKitMinimapButton)
    page = ns.howToPage
    check(page and page:IsShown() and not MacroKitWindow:IsShown() and not ns.db.howToDue, "how to use: first, before the window")
    check(Heads() == "Add your macros / Put them on your bars / Missing a buff? / Leveled up, or changed talents?", "how to use: no rotation yet without talents, so none is named: " .. Heads())
    do
        local wanted, status, state = ns.Wanted, ns.Status, "ready"
        ns.Wanted = function() return { { name = "Seal" }, { name = "Ret Rotation" } } end
        ns.Status = function() return state end
        check(#ns.HOWTO.steps() == 5 and ns.HOWTO.steps()[3].text:find("Ret Rotation", 1, true), "how to use: a rotation it can add is named")
        state = "needs"
        check(#ns.HOWTO.steps() == 4, "how to use: not one still to be learned")
        ns.Wanted, ns.Status = wanted, status
    end
    check(page.steps[1].text:GetText():find("Add all ready", 1, true), "how to use: adding by itself is off, so it says how to add")
    Close()
    check(MacroKitWindow:IsShown(), "how to use: Got it goes on to the window")
    ns.char.auto, ns.db.buffReminder, ns.char.fresh = true, false, { Seal = true }
    MacroKitWindow.how.__scripts.OnClick(MacroKitWindow.how)
    check(page:IsShown() and not MacroKitWindow:IsShown() and page.steps[1].text:GetText():find("by itself", 1, true) and Heads():find("^Your macros add themselves") and not Heads():find("buff", 1, true),
        "how to use: from its button, and it follows the settings")
    check(ns.char.fresh.Seal, "how to use: the New marks stay")
    ns.char.auto, ns.db.buffReminder, ns.char.fresh = false, true, {}
    Close()
    Click(MacroKitMinimapButton)
    check(not MacroKitWindow:IsShown() and not page:IsShown(), "how to use: closed, both")
    RunAfters()
end

-- Opening it, with no talents yet.
Click(MacroKitMinimapButton)
check(MacroKitWindow:IsShown(), "the minimap button opens the window")
check(AllTexts():find("Paladin", 1, true), "the window names the class")

-- The list: three headings. Known: Holy Strike, Seal, Heal (the player's own), Might.
local parts = ns.WindowParts()
local function Heads()
    local found = {}
    for _, head in ipairs(parts.list.heads) do if head.__shown then found[#found + 1] = head.text.__text end end
    return table.concat(found, ", ")
end
check(Heads() == "Every fight (3), Before a fight (2), Healing and helping (1), Not learned yet (8)", "the list goes by when you press each: " .. Heads())
check(#Rows() == 14 and RowFor("Judgement") and RowFor("Missing Buff") and RowFor("Quick Heal"), "every macro is listed, ready or not")
local strike, heal = RowFor("Holy Strike"), RowFor("Heal")
check(strike.add.__shown and strike.add.label.__text == "Add", "a macro that can be added has an Add button")
check(heal.status.__text:find("In your macros", 1, true) and heal.add.__shown and heal.add.label.__text == "To bar", "one already in the macro list says so, with a To bar button")
check(strike.icon.__texture == "Interface\\Icons\\INV_Sword_04" and strike.desc.__text:find("Starts attacking from level 1", 1, true),
    "each row shows an icon and what the macro does")
local quick = RowFor("Quick Heal")
check(quick.status.__text:find("Needs Flash of Light", 1, true) and not quick.add.__shown and quick.icon.__desaturated,
    "one not learned yet says which spell it needs, grayed, with no button")
check(AllTexts():find("ready to add", 1, true) and AllTexts():find("Character macros  1 / 18", 1, true), "the counts and the macro slots show: " .. AllTexts():sub(1, 0))

-- The details: the first row is chosen; hovering or choosing another shows it.
local details = parts.details
check(details.name.__text == ns.rows[1].macro.name and ns.rows[1].chosen.__shown, "the first macro is chosen and its details show: " .. tostring(details.name.__text))
strike.__scripts.OnEnter(strike)
check(details.name.__text == "Holy Strike" and details.how.__text:find("one press starts a fight", 1, true)
    and details.codeText.__text:find("/startattack [harm,nodead]\n/cast Holy Strike", 1, true), "hovering a row shows what it does and its text")
check(details.first.label.__text == "Add" and details.first.__shown and details.note.__text:find("highest rank", 1, true),
    "with an Add button, and a word on ranks")
strike.__scripts.OnLeave(strike)
local seal = RowFor("Seal")
seal.__scripts.OnClick(seal)
check(details.name.__text == "Seal" and seal.chosen.__shown and details.note.__text:find("Hold Shift", 1, true),
    "clicking a row chooses it, lights it, and says how to hold Shift for its second choice")

-- Adding one, picking it up.
Click(RowFor("Holy Strike").add)
check(Has("Holy Strike") and ns.char.made["Holy Strike"], "Add puts that macro in the character's list")
strike = RowFor("Holy Strike")
check(strike.status.__text:find("In your macros", 1, true) and strike.add.label.__text == "To bar", "and the row updates at once")
check(details.name.__text == "Holy Strike" and details.first.label.__text == "To bar" and details.second.label.__text == "Remove",
    "the details follow, with To bar and Remove")
-- Read all: there only when something was cut, with the whole text.
do
    check(not details.all.__shown, "nothing cut: no Read all button")
    local L, info = ns.Look, details.info
    local long = ("A long explanation that cannot fit. "):rep(60)
    L.ShowDetails(details, { name = "Long", how = long, body = "/cast Holy Strike", note = "A note." })
    check(details.all.__shown, "too much to fit: Read all shows")
    Click(details.all)
    check(details.page.__shown and details.page.text.__text:find(long, 1, true) and details.page.text.__text:find("/cast Holy Strike", 1, true)
        and details.page.text.__text:find("A note.", 1, true), "and opens a page with all of it")
    L.ShowDetails(details, info)
    check(not details.page.__shown, "another macro closes that page")
end
check(Badge() == "", "while the window is open the badge stays hidden: " .. tostring(Badge()))
PICKED = nil
strike.__scripts.OnDragStart(strike)
check(PICKED == "Holy Strike", "dragging a row picks the macro up, ready for the action bars")

-- Removing one from the details: two presses, and not added back by itself.
Click(details.second)
check(Has("Holy Strike") and details.second.label.__text == "Press again", "Remove in the details asks for a second press")
Click(details.second)
check(not Has("Holy Strike") and ns.char.skipped["Holy Strike"], "and then removes just that one")
check(Heads() == "Every fight (2), Before a fight (2), Healing and helping (1), You removed (1), Not learned yet (8)",
    "a removed macro is listed apart, not counted as ready to add: " .. Heads())
check(RowFor("Holy Strike").status.__text:find("Removed", 1, true) and RowFor("Holy Strike").add.label.__text == "Add",
    "its row says Removed and still has Add")
local readyBefore = parts.addAll.label.__text
check(not readyBefore:find("(6)", 1, true), "Add all doesn't count it: " .. readyBefore)
Click(RowFor("Holy Strike").add)
check(Has("Holy Strike") and not ns.char.skipped["Holy Strike"], "adding it again is fine")

-- Learning a spell (at a trainer): the window updates by itself.
Learn("Flash of Light")
local before = #PRINTED
Fire("TRAINER_CLOSED")
RunAfters()
quick = RowFor("Quick Heal")
check(quick.add.__shown and quick.add.label.__text == "Add", "a newly learned spell makes its macro ready while the window is open")
check(table.concat(PRINTED, " | ", before + 1):find("New macro ready: Quick Heal", 1, true), "and it is announced in chat")
check(Badge() == "" and quick.tag.__text:find("New", 1, true), "it is marked New in the open window")

-- Picking a spec in the menu before the talents show one.
local specButton = parts.spec
check(specButton.__shown and specButton.label.__text == "Spec: Every spec  v", "with no talents yet, the Spec menu starts on Every spec")
check(MacroKitWindowNotice.__shown and MacroKitWindowNotice.text.__text:find("Your spec shows once you learn a talent spell", 1, true),
    "and a notice explains how the spec is found")
Click(specButton)
check(MacroKitSpecMenu.__shown, "the Spec button opens its menu")
local labels = {}
for _, o in ipairs(MenuOptions()) do labels[#labels + 1] = o.label.__text end
check(table.concat(labels, ", ") == "Every spec, Holy, Protection, Retribution", "it offers Every spec and the three talent trees: " .. table.concat(labels, ", "))
check(MenuOptions()[1].mark.__shown, "the spec being shown is marked")
Learn("Seal of Fury", "Righteous Fury")
Click(MenuOptions()[3])
RunAfters()
check(not MacroKitSpecMenu.__shown and specButton.label.__text == "Spec: Protection  v" and ns.char.view == 66,
    "choosing Protection closes the menu, shows it, and remembers the choice for this character")
check(RowFor("Tank Up") and RowFor("Taunt") and not RowFor("Command"), "Protection's macros join the list")
check(not MacroKitWindowNotice.__shown, "and the notice goes")
check(AllTexts():find("Protection", 1, true), "the title bar names the spec")

-- Add all ready, combat, and Remove.
local addAll, remove = parts.addAll, parts.remove
check(addAll.label.__text == "Add all ready (6)", "Add all counts the macros it can add: " .. addAll.label.__text)
IN_COMBAT = true
Fire("PLAYER_REGEN_DISABLED")
check(addAll.active == false and RowFor("Quick Heal").add.active == false, "in combat the buttons are grayed out")
check(MacroKitWindowNotice.__shown and MacroKitWindowNotice.text.__text:find("In a fight", 1, true), "and a notice says why")
Click(RowFor("Quick Heal").add)
check(not Has("Quick Heal"), "and clicking them does nothing")
IN_COMBAT = false
Fire("PLAYER_REGEN_ENABLED")
RunAfters()
Click(addAll)
check(Has("Seal") and Has("Quick Heal") and Has("Tank Up") and Has("Taunt") and not Has("Exorcism"), "Add all adds every ready macro and only those")
check(addAll.label.__text == "Add all ready" and addAll.active == false and Badge() == "", "and then has nothing left to add")
Click(remove)
check(Has("Seal") and remove.label.__text == "Press again to remove them", "Remove asks for a second press first")
RunAfters()
check(remove.label.__text == "Remove MacroKit's macros" and Has("Seal"), "and forgets it after a few seconds")
Click(remove)
Click(remove)
check(Has("Heal") and not Has("Seal") and not Has("Tank Up") and not Has("Missing Buff"), "pressed twice, Remove deletes only what MacroKit added")

-- Options: the automatic-adding switch and the controller's Shift.
Click(parts.optionsButton)
check(parts.options.__shown, "Options opens over the list")
local auto = parts.ticks.auto
check(not auto.tick.__shown, "the tick box shows automatic adding is off")
Click(auto)
RunAfters()
check(ns.char.auto == true and auto.tick.__shown == true and Has("Seal") and Has("Tank Up"),
    "turning it on adds the ready macros at once")
Click(auto)
check(ns.char.auto == false and auto.tick.__shown == false, "and it turns off again")
-- Controller versions: Shift choices as macros of their own.
check(not Has("Crusader Seal") and not RowFor("Crusader Seal"), "controller versions are never added by themselves, and are hidden with no controller")
check(parts.ticks.pad.tick.__shown == false, "the controller versions tick starts off without a controller")
Click(parts.ticks.pad)
check(ns.db.padVersions == true and parts.ticks.pad.tick.__shown == true and RowFor("Crusader Seal") ~= nil, "ticking it lists Crusader Seal")
local seal2 = RowFor("Crusader Seal")
seal2.__scripts.OnClick(seal2)
check(details.name.__text == "Crusader Seal" and details.how.__text:find("Shift held", 1, true), "Crusader Seal's details say it is Seal's Shift choice")
Click(seal2.add)
local index = GetMacroIndexByName("Crusader Seal")
local _, _, body = GetMacroInfo(index)
check(index and index > 0 and body:find("Seal of the Crusader", 1, true) and not body:find("Seal of Righteousness", 1, true)
    and not body:find("mod:", 1, true), "its Add makes a macro that always casts the Shift choice: " .. tostring(body))
seal = RowFor("Seal")
seal.__scripts.OnClick(seal)
check(details.note.__text:find("On a controller, add Crusader Seal instead.", 1, true), "Seal's details point a controller player at Crusader Seal")
Click(parts.ticks.pad)
check(ns.db.padVersions == false and RowFor("Crusader Seal") ~= nil, "unticked, one already added still shows with your macros")
-- 0.25.0: the dim and seal chat switches, once slash commands only.
local dimTick, sealTick = parts.ticks.dim, parts.ticks.seals
check(dimTick.tick.__shown == true, "the gray-out tick starts on")
Click(dimTick)
check(ns.db.dimIdle == false and dimTick.tick.__shown == false, "unticking it turns the gray-out off at once")
Click(dimTick)
check(ns.db.dimIdle == true and dimTick.tick.__shown == true, "and on again")
check(sealTick.__shown == true and sealTick.tick.__shown == true, "a paladin sees the Crusader chat line tick, on")
Click(sealTick)
check(ns.char.sealChat == false and sealTick.tick.__shown == false, "unticking it turns the after-fight line off")
Click(sealTick)
check(ns.char.sealChat == true and sealTick.tick.__shown == true, "and on again")
Click(parts.options.done)
check(not parts.options.__shown, "Done closes Options")

-- Talents into Retribution: the window follows them.
Learn("Seal of Command")
Fire("CHARACTER_POINTS_CHANGED")
RunAfters()
check(specButton.label.__text == "Spec: Retribution  v" and ns.char.view == nil, "learning a Retribution talent spell switches the window to Retribution")
Click(specButton)
labels = {}
for _, o in ipairs(MenuOptions()) do labels[#labels + 1] = o.label.__text end
check(table.concat(labels, ", ") == "Every spec, Holy, Protection, Retribution (yours)", "and the menu marks it as yours: " .. table.concat(labels, ", "))
Click(MenuOptions()[2])
check(specButton.label.__text == "Spec: Holy  v" and RowFor("Holy Strike") and RowFor("Holy Shock"), "another spec can still be looked at")

-- A character who knows none of the spells and has no macros.
KNOWN = {}
for i = #MACROS, 1, -1 do DeleteMacro(i) end
ns.char.view = "shared"
Fire("SPELLS_CHANGED")
RunAfters()
check(Heads() == "Before a fight (1), Not learned yet (13)", "with no spells known, only Missing Buff (which needs none) is ready: " .. Heads())

-- A class with no macros yet.
CLASS = "MONK"
Fire("PLAYER_ENTERING_WORLD")
check(#Rows() == 0 and AllTexts():find("There are no macros for MONK yet", 1, true), "a class without macros is told there are none yet")
check(not specButton.__shown, "with no Spec menu")

-- Closing, the slash command and the minimap addon list entry.
SlashCmdList.MACROKIT("")
check(not MacroKitWindow:IsShown(), "/macrokit closes the window")
MacroKit_OnAddonCompartmentClick()
check(MacroKitWindow:IsShown(), "the minimap addon list entry opens it")

-- Hiding the minimap button, and dragging it round the rim.
SlashCmdList.MACROKIT("button")
check(not MacroKitMinimapButton.__shown and ns.db.minimapButton == false, "/macrokit button hides the minimap button")
SlashCmdList.MACROKIT("button")
check(MacroKitMinimapButton.__shown, "and shows it again")
MacroKitMinimapButton.__scripts.OnDragStart(MacroKitMinimapButton)
MacroKitMinimapButton.__scripts.OnUpdate(MacroKitMinimapButton)
check(math.abs(ns.db.minimapAngle - math.pi / 2) < 0.001, "dragging the button moves it round the minimap and remembers where")

-- /macrokit spells lists the spellbook.
CLASS = "PALADIN"
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 2 end,
    GetSpellBookSkillLineInfo = function(line)
        if line == 1 then return { itemIndexOffset = 0, numSpellBookItems = 2 } end
        return { itemIndexOffset = 2, numSpellBookItems = 1 }
    end,
    GetSpellBookItemName = function(index) return ({ "Holy Strike", "Judgement", "Holy Light" })[index] end,
}
before = #PRINTED
SlashCmdList.MACROKIT("spells")
local said = table.concat(PRINTED, " | ", before + 1)
check(said:find("spec none chosen", 1, true) and said:find("3 spells: Holy Strike, Judgement, Holy Light", 1, true),
    "/macrokit spells lists the spec and the spellbook: " .. said)
C_SpellBook = nil
before = #PRINTED
SlashCmdList.MACROKIT("spells")
check(table.concat(PRINTED, " | ", before + 1):find("Could not read the spellbook", 1, true), "without a spellbook API it says so instead of erroring")

-- Where the controller's cursor starts, at every opening.
do
    local w = MacroKitWindow
    if w:IsShown() then ns.ToggleWindow() end
    for turn = 1, 3 do
        ns.ToggleWindow()
        local first = w.padFirst()
        check(w:IsShown() and first and first.macro and first:IsShown(), "cursor: opening " .. turn .. " starts on a macro")
        ns.ToggleWindow()
    end
end
