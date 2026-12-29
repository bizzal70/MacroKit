-- 0.31.0: MacroKit keeps its own macros in order by itself. Controller
-- versions get names of their own (Pet Back, not Pet Attack 2), and its old
-- macros it no longer offers are removed when they're on none of your bars.
MAX_ACCOUNT_MACROS = 0
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    if name then MACROS[index].name = name end
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Put(name, body) MACROS[#MACROS + 1] = { name = name, icon = 1, body = body, perCharacter = true }; return #MACROS end
local function Find(name)
    for _, macro in ipairs(ns.SETS.HUNTER.shared) do if macro.name == name then return macro end end
end

CLASS, SPEC = "HUNTER", nil
-- 0.29.0's Shot or Stab, folded into Melee in 0.30.0.
local OLD_STAB = "#showtooltip Auto Shot\n/targetenemy [noharm][dead]\n/petattack [harm,nodead]\n/startattack [harm,nodead]\n/cast [harm,nodead] Raptor Strike\n/cast [harm,nodead] Mongoose Bite"
Learn("Auto Shot", "Raptor Strike", "Hunter's Mark", "Serpent Sting", "Arcane Shot", "Call Pet", "Aspect of the Hawk", "Wing Clip")

-- The names.
check(Find("Pet Back") and Find("Pet Back").body == "#showtooltip\n/petfollow" and Find("Pet Back").oldName == "Pet Attack 2",
    "Pet Attack's controller version is Pet Back, and it only calls the pet back")
check(Find("Pet Stay") and Find("Wing Clip") and Find("Cheetah") and Find("Monkey"), "the hunter's other controller versions have plain names too")
check(not Find("Pet Attack 2") and not Find("Melee 2"), "no numbered names left for the hunter")

-- A hunter as seen in the game: Pet Attack 2 on a bar (made by MacroKit),
-- an old Shot or Stab on no bar, another old one still on a bar, and a
-- macro of the player's own with an old name.
local petBody = "#showtooltip\n/petfollow [][@pettarget,harm,nodead]\n/stopmacro [][@pettarget,harm,nodead]\n/cast [nopet] Call Pet\n/target [@mouseover,harm,nodead]\n/targetenemy [noharm][dead]\n/petattack"
Put("Pet Attack 2", petBody)
Put("Shot or Stab", OLD_STAB)
Put("Mine", "/say my own")
Fire("ADDON_LOADED", "MacroKit")
ns.char.made["Pet Attack 2"], ns.char.written["Pet Attack 2"] = true, petBody
ACTIONS[1] = { kind = "macro", id = GetMacroIndexByName("Pet Attack 2"), text = "Pet Attack 2" }
Fire("PLAYER_LOGIN")
ns.UpgradeMacros()
local names = MacroNames()
check(names:find("Pet Back", 1, true) and not names:find("Pet Attack 2", 1, true), "Pet Attack 2 is renamed Pet Back, in its place on the bar: " .. names)
check(MACROS[GetMacroIndexByName("Pet Back")].body == "#showtooltip\n/petfollow", "and only calls the pet back now")
check(ns.char.made["Pet Back"] and not ns.char.made["Pet Attack 2"], "and MacroKit remembers it under its new name")
check(not names:find("Shot or Stab", 1, true), "an old MacroKit macro on no bar is removed by itself")
check(table.concat(PRINTED, " | "):find("no longer part of it and on none of your bars: Shot or Stab", 1, true), "and it says so")
check(names:find("Mine", 1, true), "a macro of your own is never touched")

-- Still on a bar: left for you.
local index = Put("Shot or Stab", OLD_STAB)
ACTIONS[2] = { kind = "macro", id = index, text = "Shot or Stab" }
ns.UpgradeMacros()
check(MacroNames():find("Shot or Stab", 1, true) and ns.retiredOnBars and ns.retiredOnBars["Shot or Stab"], "one still on a bar is left there")
-- Your own text under an old name: left alone.
ACTIONS[2] = nil
MACROS[index].body = "/cast Raptor Strike\n/say mine"
ns.UpgradeMacros()
check(MacroNames():find("Shot or Stab", 1, true), "an old name with your own text is left alone")
IN_COMBAT = true
check(#ns.TidyRetired() == 0, "nothing is removed in combat")
IN_COMBAT = false
