-- 0.20.3: a new rank of a spell (Seal of the Crusader rank 2) works in
-- MacroKit's macros straight away. The game keeps using what a macro meant
-- when it last read it until the macro is saved again, so after a spell or
-- rank is learned every MacroKit macro is saved again, even unchanged.
local SAVES = {}
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    SAVES[MACROS[index].name] = (SAVES[MACROS[index].name] or 0) + 1
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Has(name) return GetMacroIndexByName(name) > 0 end
local function Count() local n = 0; for _ in pairs(SAVES) do n = n + 1 end; return n end

SPEC = nil
Learn("Holy Strike", "Holy Light", "Seal of Righteousness", "Seal of the Crusader")
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_ENTERING_WORLD")
RunAfters()
check(Has("Seal") and Has("Heal"), "the known macros are added")
local sealBody = MACROS[GetMacroIndexByName("Seal")].body

-- Nothing learned: nothing is saved again.
SAVES = {}
Fire("SPELLS_CHANGED")
RunAfters()
check(Count() == 0, "a check with nothing learned saves no macro again")

-- Rank 2 of Seal of the Crusader at the trainer: same name, same text.
SAVES = {}
Fire("LEARNED_SPELL_IN_TAB", 20305, 1)
RunAfters()
check(SAVES["Seal"] == 1 and SAVES["Heal"] == 1, "a new rank saves each MacroKit macro again once")
check(MACROS[GetMacroIndexByName("Seal")].body == sealBody, "with the same text")

-- One the player changed is saved again exactly as they wrote it.
local index = GetMacroIndexByName("Heal")
MACROS[index].body = "/cast Holy Light\n/say healing"
SAVES = {}
Fire("TRAINER_CLOSED")
RunAfters()
check(SAVES["Heal"] == 1 and MACROS[index].body == "/cast Holy Light\n/say healing", "a macro you changed is saved again as you wrote it")

-- Learned in a fight: saved once the fight ends, never during it.
IN_COMBAT = true
SAVES = {}
Fire("LEARNED_SPELL_IN_TAB", 20306, 1)
RunAfters()
check(Count() == 0, "nothing is saved in a fight")
IN_COMBAT = false
Fire("PLAYER_REGEN_ENABLED")
RunAfters()
check(SAVES["Seal"] == 1, "and the macros are saved again when it ends")

-- And only once: the next quiet check saves nothing.
SAVES = {}
Fire("SPELLS_CHANGED")
RunAfters()
check(Count() == 0, "the next check after that saves nothing again")
