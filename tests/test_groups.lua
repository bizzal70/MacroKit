-- The rogue's list by when you press each macro, and its extras (0.40.0).
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    if name then MACROS[index].name = name end
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Has(name) return GetMacroIndexByName(name) > 0 end
CLASS, SPEC = "ROGUE", nil
CLASS_NAMES.ROGUE = "Rogue"
Learn("Sinister Strike", "Eviscerate", "Stealth", "Sap", "Pick Pocket", "Gouge", "Evasion", "Sprint", "Slice and Dice")
CreateMacro("My own", 1, "/dance", true)
Fire("ADDON_LOADED", "MacroKit")
SlashCmdList.MACROKIT("auto off")
ns.db.howToDue = nil
ns.db.padVersions = true

-- Every rogue macro has a place, and every name in the groups is a macro.
do
    local set, names, placed = ns.SETS.ROGUE, { ["Missing Buff"] = true }, {}
    for _, macro in ipairs(set.shared) do names[macro.name] = true end
    for _, list in pairs(set.specs) do for _, macro in ipairs(list) do names[macro.name] = true end end
    for _, group in ipairs(set.groups) do for _, name in ipairs(group) do
        check(names[name] and not placed[name], "grouped once, and a real macro: " .. name); placed[name] = true end end
    for name in pairs(set.extras) do check(names[name], "an extra is a real macro: " .. name); placed[name] = true end
    for name in pairs(names) do check(placed[name], "has a place: " .. name) end
end

-- Macros from 0.39.1: the numbered names become their own.
local function Make(name, body) CreateMacro(name, 1, body, true); ns.char.made[name], ns.char.written[name] = true, body end
Make("Finisher 2", "#showtooltip\n/startattack [harm,nodead]\n/cast Slice and Dice")
ns.UpgradeMacros()
check(Has("Slice and Dice") and not Has("Finisher 2") and ns.char.made["Slice and Dice"], "Finisher 2 is now Slice and Dice, on the same button")

-- Add all leaves the extras out.
ns.Install(true)
check(Has("Rogue Rotation") and Has("Gouge") and Has("Sap") and not Has("Opener") and not Has("Finisher") and not Has("Missing Buff"), "Add all: no extras")
for _, name in ipairs(ns.ReadyNames()) do check(not ns.ExtraWhy(name), "not counted as ready: " .. name) end

ns.ToggleWindow()
local parts = ns.WindowParts()
local function Heads()
    local found = {}
    for _, head in ipairs(parts.list.heads) do if head.__shown then found[#found + 1] = head.text.__text end end
    return table.concat(found, ", ")
end
local function Row(name) for _, f in ipairs(Frames()) do if rawget(f, "macro") and rawget(f, "status") and f.__shown and f.macro.name == name then return f end end end
local function Button(words) for _, f in ipairs(Frames()) do if rawget(f, "label") and f.label.__text and f.label.__text:find(words, 1, true) then return f end end end
check(Heads():find("^Every fight %(1%), Before a fight %(3%), When in trouble %(3%), Extras you can skip %(4%), Not learned yet"), "the headings say when: " .. Heads())
check(ns.rows[1].macro.name == "Rogue Rotation", "the rotation comes first")
check(Row("Opener").desc.__text == "Rogue Rotation already does this" and Row("Opener").add.label.__text == "Add", "an extra says why, and can still be added")
check(Row("Pick Pocket") and Row("Pick Pocket").add.label.__text == "Add", "the controller's Pick Pocket beside Sap")

-- Remove extras: says which, then a second press.
ns.AddOne(Row("Finisher").macro)
ns.AddOne(Row("Opener").macro)
MACROS[GetMacroIndexByName("Opener")].body = "/cast Sinister Strike\n/say mine"
ns.RefreshWindow()
local button = Button("Remove extras")
check(button.__shown and button.label.__text == "Remove extras (2)", "the button counts them, without the one you changed: " .. button.label.__text)
button.__scripts.OnClick(button)
check(Has("Finisher") and MacroKitWindowNotice.text.__text == "Press again to remove: Finisher, Slice and Dice." , "the first press only says which: " .. tostring(MacroKitWindowNotice.text.__text))
RunAfters()
check(button.label.__text == "Remove extras (2)" and Has("Finisher"), "and forgets it after a few seconds")
button.__scripts.OnClick(button); button.__scripts.OnClick(button)
check(not Has("Finisher") and not Has("Slice and Dice") and Has("Opener") and Has("My own") and Has("Rogue Rotation") and Has("Gouge"), "the second removes them, and nothing else")
check(not button.__shown and Row("Finisher") and not ns.char.skipped["Finisher"], "then the button goes, and they stay on offer")
ns.char.auto = true
ns.CheckSpells(true)
check(not Has("Finisher") and not Has("Slice and Dice"), "never back by themselves")

-- Ambush makes Opener worth having.
Learn("Ambush")
ns.RefreshWindow()
check(not ns.ExtraWhy("Opener") and Heads():find("Before a fight (4)", 1, true), "with Ambush, Opener moves up: " .. Heads())
IN_COMBAT = true
ns.RemoveExtras()
IN_COMBAT = false
CLASS = "PALADIN"
check(ns.ExtraWhy("Opener") == nil and ns.ExtraWhy("Missing Buff") == nil and #ns.ExtrasHere() == 0, "other classes have no extras")
