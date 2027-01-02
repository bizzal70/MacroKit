-- Missing Buff's button: gray with nothing missing, glowing with something
-- missing, told from what is missing and not from the macro's text (0.41.1).
NOW = 1000
GetTime = function() return NOW end
local AURAS = {}
C_UnitAuras = { GetAuraDataBySpellName = function(_, name) return AURAS[name] end }
EditMacro = function(index, _, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    if icon then MACROS[index].icon = icon end
    if body then MACROS[index].body = body end
    return index
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
CLASS, SPEC = "WARRIOR", nil       -- Moment.lua looks at a warrior's buttons too
Learn("Battle Shout", "Overpower")
C_Spell.GetSpellName = C_Spell.GetSpellName or function(id) for name, known in pairs(SPELL_IDS) do if known == id then return name end end end
ACTIONS[1] = { kind = "macro", id = 7, text = "Missing Buff" }
ACTIONS[2] = { kind = "macro", id = 8, text = "Mine" }
for i = 1, 2 do
    local b = CreateFrame("CheckButton", "ActionButton" .. i)
    b.action = i
    b.icon = CreateFrame("Frame"):CreateTexture()
end
local lit = {}
Fire("ADDON_LOADED", "MacroKit")
SlashCmdList.MACROKIT("auto off")
ns.db.trackingReminder = false
local real = ns.Moment.Light
ns.Moment.Light = function(button, on) lit[button] = on and true or nil; real(button, on) end
Fire("PLAYER_LOGIN"); RunAfters()
ns.AddOne(ns.BUFF_MACRO)
local function Macro() return MACROS[GetMacroIndexByName("Missing Buff")] end
ns.RefreshBuffs()
check(lit[ActionButton1] and not ActionButton1.icon.__desaturated and Macro().icon == 134400, "a buff missing: the button glows and shows that buff")
check(not lit[ActionButton2], "no other button does")
AURAS["Battle Shout"] = { expirationTime = NOW + 110, duration = 120 }
ns.RefreshBuffs()
check(not lit[ActionButton1] and ActionButton1.icon.__desaturated == true and tostring(Macro().icon):find("WordFortitude"), "nothing missing: the gray placeholder, no glow")
check(Macro().body:find("Battle Shout", 1, true), "while it still casts the buff that runs out first")
NOW = NOW + 95
ns.RefreshBuffs()
check(lit[ActionButton1] and not ActionButton1.icon.__desaturated, "nearly run out: it glows again")
ns.Moment.Look()
check(lit[ActionButton1] == nil or ns.BuffGlows(ActionButton1), "the look for Overpower leaves it lit")
IN_COMBAT = true
ns.RefreshBuffs()
check(ns.BuffGlows(ActionButton1), "into a fight it stays lit")
Fire("UNIT_SPELLCAST_SUCCEEDED", "player", nil, SPELL_IDS["Overpower"])
check(ns.BuffGlows(ActionButton1), "another spell doesn't change it")
Fire("UNIT_SPELLCAST_SUCCEEDED", "player", nil, SPELL_IDS["Battle Shout"])
check(not ns.BuffGlows(ActionButton1) and ActionButton1.icon.__desaturated == true, "cast in the fight: gray")
IN_COMBAT = false
AURAS["Battle Shout"] = nil
ns.RefreshBuffs()
SlashCmdList.MACROKIT("dim")
check(not ns.BuffGlows(ActionButton1), "switched off in Options: no glow")
SlashCmdList.MACROKIT("dim")
check(ns.BuffGlows(ActionButton1), "and on again")
ACTIONS[1] = ACTIONS[2]
Fire("ACTIONBAR_SLOT_CHANGED"); RunAfters()
check(not ns.BuffGlows(ActionButton1), "another action on that button: no glow left behind")
ACTIONS[1] = { kind = "macro", id = 7, text = "Missing Buff" }
Fire("ACTIONBAR_SLOT_CHANGED"); RunAfters()
ns.RemoveOne("Missing Buff"); ACTIONS[1] = nil
ns.RefreshBuffs(); Fire("ACTIONBAR_SLOT_CHANGED"); RunAfters()
check(not ns.BuffGlows(ActionButton1) and not ActionButton1.icon.__desaturated, "removed: nothing left on the button")
