-- 0.25.3: macros left from a deleted character of another class with the
-- same name (a level 1 warrior starting with paladin macros).
MAX_ACCOUNT_MACROS = 0
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Put(name, body) MACROS[#MACROS + 1] = { name = name, icon = 1, body = body, perCharacter = true } end
CLASS, SPEC = "WARRIOR", nil
Learn("Heroic Strike", "Battle Stance", "Battle Shout")
Put("Taunt", "#showtooltip Judgement\n/cast [@mouseover,harm,nodead][] Judgement")
Put("Heal", "#showtooltip\n/cast [@mouseover,help,nodead][@player] Holy Light")
Put("Strike", "#showtooltip\n/startattack\n/cast [mod:shift] Cleave; Heroic Strike")
Put("Mine", "/cast Holy Light")
Put("Rez", "/say hello")
Fire("ADDON_LOADED", "MacroKit"); Fire("PLAYER_LOGIN")
local names = {}
for _, macro in ipairs(ns.LeftoverMacros()) do names[#names + 1] = macro.name end
check(table.concat(names, ",") == "Taunt,Heal", "only another class's kit macros: " .. table.concat(names, ","))
ns.ClearLeftovers()
local left = MacroNames()
check(not left:find("Taunt", 1, true) and not left:find("Heal", 1, true) and left:find("Strike", 1, true) and left:find("Mine", 1, true) and left:find("Rez", 1, true),
    "cleared; your own, and the warrior's, stay: " .. left)
check(#ns.LeftoverMacros() == 0, "nothing left to clear")
IN_COMBAT = true
ns.ClearLeftovers()
IN_COMBAT = false
check(PRINTED[#PRINTED]:find("combat", 1, true), "not in combat")
-- No class's own kit is ever taken for another's.
for class, set in pairs(ns.SETS) do
    CLASS = class
    for i = #MACROS, 1, -1 do table.remove(MACROS, i) end
    local function All(list) for _, macro in ipairs(list or {}) do Put(macro.name, macro.body) end end
    All(set.shared); for _, list in pairs(set.specs or {}) do All(list) end
    check(#ns.LeftoverMacros() == 0, class .. "'s own macros are its own")
end
