-- 0.23.0: a button holding a MacroKit macro with nothing to cast (its
-- stand-in /run print text) is greyed out, and back when it has something.
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
MACROS[1] = { name = "Missing Buff", body = '/run print("MacroKit: no buffs missing")' }
MACROS[2] = { name = "Ret Rotation", body = "#showtooltip Judgement\n/cast Judgement" }
-- Like Forever: the action id is not the macro's index.
ACTIONS[1] = { kind = "macro", id = 7, text = "Missing Buff" }
ACTIONS[2] = { kind = "macro", id = 8, text = "Ret Rotation" }
ACTIONS[3] = { kind = "spell", id = 20271 }
for i = 1, 3 do
    local b = CreateFrame("CheckButton", "ActionButton" .. i)
    b.action = i
    b.icon = CreateFrame("Frame"):CreateTexture()
end
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")
RunAfters()
check(ActionButton1.icon.__desaturated == true, "Missing Buff with nothing missing is greyed out")
check(not ActionButton2.icon.__desaturated, "a macro with something to cast is left alone")
check(not ActionButton3.icon.__desaturated, "a plain spell is left alone")
MACROS[1].body = "#showtooltip\n/cast [@player] Blessing of Might"
Fire("UPDATE_MACROS"); RunAfters()
check(ActionButton1.icon.__desaturated == false, "it lights up again once a buff is missing")
MACROS[1].body = '/run print("MacroKit: no buffs missing")'
Fire("UPDATE_MACROS"); RunAfters()
SlashCmdList.MACROKIT("dim")
check(ActionButton1.icon.__desaturated == false and MacroKitDB.dimIdle == false, "/macrokit dim turns it off")
SlashCmdList.MACROKIT("dim")
check(ActionButton1.icon.__desaturated == true, "and on again")
