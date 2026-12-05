-- 0.20.4: "Spell is not ready yet" from a rotation macro's press is cleared;
-- other errors, and that error from anything else, are left alone.
local CLEARS = 0
UIErrorsFrame = { Clear = function() CLEARS = CLEARS + 1 end }
local clock = 100
GetTime = function() return clock end
UseAction = function() end
ERR_SPELL_COOLDOWN = "Spell is not ready yet."
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

MACROS[1] = { name = "Ret Rotation", body = "" }
MACROS[2] = { name = "Heal", body = "" }
ACTIONS[200] = { kind = "macro", id = 1 }
ACTIONS[5] = { kind = "macro", id = 2 }
ACTIONS[6] = { kind = "spell", id = 20271 }
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")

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
