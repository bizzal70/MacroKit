-- 0.20.4/0.20.5: "Spell is not ready yet" is cleared: from every button
-- while the option is on (it starts on), else only from a rotation macro's
-- press. Other errors are left alone. The macro's name comes from the
-- button's text: in Forever a macro button's action id is not its index.
local CLEARS = 0
local ADDED = {}
UIErrorsFrame = { Clear = function() CLEARS = CLEARS + 1; ADDED = {} end,
    AddMessage = function(_, text) ADDED[#ADDED + 1] = text end }
local clock = 100
GetTime = function() return clock end
UseAction = function() end
ERR_SPELL_COOLDOWN = "Spell is not ready yet."
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

MACROS[1] = { name = "Heal", body = "" }
MACROS[2] = { name = "Ret Rotation", body = "" }
-- Like Forever: the id is not the macro's index.
ACTIONS[200] = { kind = "macro", id = 1, text = "Ret Rotation" }
ACTIONS[5] = { kind = "macro", id = 2, text = "Heal" }
ACTIONS[6] = { kind = "spell", id = 20271 }
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")

-- On from the start: from any button, at once.
check(ns.QuietAll(), "hiding not-ready messages starts on")
UseAction(6); Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet.")
check(CLEARS == 1, "a plain spell's 'not ready' text is cleared straight away")
RunAfters()
Fire("UI_ERROR_MESSAGE", 1, "Out of range.")
RunAfters()
check(CLEARS == 2, "other errors are left (only the follow-up clear ran): " .. CLEARS)
SlashCmdList.MACROKIT("quiet")
check(not ns.QuietAll(), "/macrokit quiet turns it off")
CLEARS = 0

-- Off: only the rotation buttons.

-- Error after the press.
UseAction(200)
Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet.")
RunAfters()
check(CLEARS == 1, "a rotation press's 'not ready' text is cleared")

-- Error before the press (the order the game used in the log).
clock = 110
Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet.")
UseAction(200)
RunAfters()
check(CLEARS == 2, "also when the error comes first")

-- Another macro, a plain spell, another error, or a late error: left alone.
clock = 120
UseAction(5); Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet."); RunAfters()
clock = 130
UseAction(6); Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet."); RunAfters()
clock = 140
UseAction(200); Fire("UI_ERROR_MESSAGE", 1, "Out of range."); RunAfters()
clock = 150
UseAction(200); clock = 152; Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet."); RunAfters()
check(CLEARS == 2, "other macros, plain spells, other errors and late errors keep their text")

-- 0.20.7: clearing puts back the other messages that were showing.
SlashCmdList.MACROKIT("quiet")
check(ns.QuietAll(), "turned back on")
clock = 200
UIErrorsFrame:AddMessage("Kobolds slain: 5/8", 1, 1, 0)
UIErrorsFrame:AddMessage("Out of range.", 1, 0.1, 0.1)
UIErrorsFrame:AddMessage("Spell is not ready yet.", 1, 0.1, 0.1)
Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet.")
RunAfters()
check(#ADDED == 2 and ADDED[1] == "Kobolds slain: 5/8" and ADDED[2] == "Out of range.",
    "quest progress and other errors are shown again, 'not ready' isn't: " .. table.concat(ADDED, ", "))
clock = 210
UIErrorsFrame:AddMessage("Spell is not ready yet.", 1, 0.1, 0.1)
Fire("UI_ERROR_MESSAGE", 1, "Spell is not ready yet.")
RunAfters()
check(#ADDED == 0, "messages from a while ago aren't brought back")
