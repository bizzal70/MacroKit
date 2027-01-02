-- The list by when you press each macro, and the extras (0.40.0, 0.41.0).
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

-- Every macro of every class has a place, and every name in the groups
-- and extras is a macro of that class.
for class, set in pairs(ns.SETS) do
    local names, placed = { ["Missing Buff"] = true }, {}
    for _, macro in ipairs(set.shared) do names[macro.name] = true end
    for _, list in pairs(set.specs) do for _, macro in ipairs(list) do names[macro.name] = true
        assert(not macro.name:find(" %d$") or macro.name:find("^Totem Set") or macro.name == "Command 2", class .. ": a numbered name: " .. macro.name) end end
    for _, macro in ipairs(set.shared) do assert(not macro.name:find(" %d$") or macro.name:find("^Totem Set"), class .. ": a numbered name: " .. macro.name) end
    for _, group in ipairs(set.groups) do for _, name in ipairs(group) do
        assert(names[name] and not placed[name], class .. ": not a macro, or twice: " .. name); placed[name] = true end end
    for name in pairs(set.extras or {}) do assert(names[name], class .. ": no such extra: " .. name); placed[name] = true end
    for name in pairs(names) do assert(placed[name], class .. ": no place for " .. name) end
    check(true, class .. ": every macro has its place, under a name that says what it does")
end

-- An extra is only one while a rotation here really casts its spell.
do
    local function As(class, spec, ...) CLASS, SPEC = class, spec; KNOWN = {}; Learn(...) end
    local function Extras()
        local found = {}
        for name in pairs(ns.SETS[CLASS].extras or {}) do if ns.ExtraWhy(name) then found[#found + 1] = name end end
        table.sort(found)
        return table.concat(found, ", ")
    end
    local function Is(want, what) local got = Extras(); check(got == want, what .. ": " .. got) end
    As("WARRIOR", 71, "Heroic Strike", "Battle Stance", "Charge", "Rend")
    Is("Charge, Rend, Strike", "an Arms warrior at 10")
    As("WARRIOR", 73, "Heroic Strike", "Battle Stance", "Charge", "Rend", "Defensive Stance", "Shield Block", "Revenge", "Sunder Armor", "Bloodrage")
    check(ns.ExtraWhy("Shield Block") and ns.ExtraWhy("Tank Fill") and not ns.ExtraWhy("Strike") and not ns.ExtraWhy("Rend") and not ns.ExtraWhy("Sunder"),
        "a Protection warrior's rotation casts others: " .. Extras())
    As("PALADIN", nil, "Seal of Righteousness", "Seal of the Crusader", "Judgement", "Holy Strike")
    Is("Command 2", "a paladin with no spec has no rotation, so needs them all")
    As("PALADIN", 65, "Seal of Righteousness", "Seal of the Crusader", "Judgement", "Holy Strike")
    Is("Command 2", "nor does a Holy one")
    As("PALADIN", 70, "Seal of Righteousness", "Seal of the Crusader", "Judgement", "Holy Strike")
    Is("Command 2, Crusader Seal, Holy Strike, Judgement, Seal", "a Retribution paladin's rotation does them")
    ns.char.skipped["Ret Rotation"] = true
    Is("Command 2", "not when you removed the rotation")
    ns.char.skipped["Ret Rotation"] = nil
    As("HUNTER", nil, "Auto Shot", "Hunter's Mark", "Serpent Sting")
    Is("", "a hunter too young for the rotation")
    Learn("Arcane Shot")
    Is("Arcane Shot, Mark, Shoot, Sting", "and with it")
    As("PRIEST", nil, "Smite")
    Is("Smite", "a level 1 priest")
    As("WARLOCK", nil, "Shadow Bolt", "Corruption")
    Is("Corruption, Shadow Bolt", "a level 4 warlock: no Immolate yet")
    As("SHAMAN", nil, "Lightning Bolt", "Earth Shock", "Lightning Shield")
    Is("Lightning Bolt, Shield", "a level 8 shaman: Flame Shock isn't in it yet")
    for _, class in ipairs({ "MAGE", "DRUID" }) do CLASS = class; check(#ns.ExtrasHere() == 0 and not ns.ExtraWhy("Fireball"), class .. ": no extras") end
    As("ROGUE", nil, "Sinister Strike", "Eviscerate", "Stealth", "Sap", "Pick Pocket", "Gouge", "Evasion", "Sprint", "Slice and Dice")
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
