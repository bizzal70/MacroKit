-- 0.22.0: the seal check says whether Seal of the Crusader was judged in
-- each fight, and if not, why. Replays the patterns in the 0.20.4 test log.
local clock = 100
GetTime = function() return clock end
local NAMES = { [20162] = "Seal of the Crusader", [20287] = "Seal of Righteousness", [20271] = "Judgement", [678] = "Holy Strike" }
C_Spell.GetSpellName = function(id) return NAMES[id] end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")
local function Cast(id) Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id) end
local function Fail(id, text) Fire("UNIT_SPELLCAST_FAILED", "player", "x", id); Fire("UI_ERROR_MESSAGE", 1, text) end
local function Last() return MacroKitCharDB.seals[#MacroKitCharDB.seals] end

-- Good: Crusader and Judgement in the same press.
Fire("PLAYER_REGEN_DISABLED")
clock = 101; Cast(20162); Cast(20271)
clock = 102.5; Fail(20271, "Spell is not ready yet."); Cast(20287)
clock = 110; Fire("PLAYER_REGEN_ENABLED")
check(Last().ok == true, "Crusader judged in the same press counts as judged")

-- Same press, Judgement a moment too early, then Righteousness replaces it.
clock = 130; Fire("PLAYER_REGEN_DISABLED")
Fail(20271, "You can't do that yet"); clock = 130.13; Cast(20162)
clock = 132.5; Cast(20287); Cast(20271)
clock = 140; Fire("PLAYER_REGEN_ENABLED")
check(Last().ok == false and Last().fail == "early", "too-early Judgement is the reason: " .. tostring(Last().why))
check(Last().why:find("Seal of Righteousness replaced it", 1, true), "and it says Righteousness replaced it")

-- Chain pull: Judgement used at 132.5, next fight at 140.5 (cooldown 10s).
clock = 140.5; Fire("PLAYER_REGEN_DISABLED")
Fail(20271, "Spell is not ready yet."); Cast(20162)
clock = 142.2; Fail(20271, "Spell is not ready yet."); Cast(20287)
clock = 150; Fire("PLAYER_REGEN_ENABLED")
check(Last().fail == "cooling", "cooldown is the reason")
check(Last().why:find("8.0s before the Crusader went up, in the fight before", 1, true), "with the time since the last Judgement: " .. Last().why)
check(table.concat(PRINTED, " | "):find("Crusader not judged", 1, true), "a chat line says so after the fight")

-- No Crusader at all.
clock = 170; Fire("PLAYER_REGEN_DISABLED"); Cast(20287); clock = 175; Fire("PLAYER_REGEN_ENABLED")
check(Last().why:find("no Seal of the Crusader", 1, true), "a fight with no Crusader is noted")

-- A fight with no seals is not recorded.
local n = #MacroKitCharDB.seals
clock = 190; Fire("PLAYER_REGEN_DISABLED"); Cast(678); clock = 195; Fire("PLAYER_REGEN_ENABLED")
check(#MacroKitCharDB.seals == n, "a fight with no seals adds nothing")

for k in pairs(PRINTED) do PRINTED[k] = nil end
SlashCmdList.MACROKIT("seals")
local out = table.concat(PRINTED, " | ")
check(out:find("judged in 1 of the last 4 fights", 1, true), "/macrokit seals sums up: " .. out)
check(out:find("missed 1: Judgement still cooling down", 1, true), "and counts the reasons")
SlashCmdList.MACROKIT("seals chat")
check(MacroKitCharDB.sealChat == false, "/macrokit seals chat turns the chat line off")
