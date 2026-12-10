-- 0.22.0: the seal check says whether Seal of the Crusader was judged in
-- each fight, and if not, why. Replays the patterns in the 0.20.4 test log.
-- 0.24.1: only fights with a Crusader are kept, the chat line is short and
-- only for the Ret Rotation macro, and a Crusader cast just before the pull
-- counts for the fight.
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
local function Count() return #MacroKitCharDB.seals end
local function ClearPrinted() for k in pairs(PRINTED) do PRINTED[k] = nil end end
local function Printed() return table.concat(PRINTED, " | ") end

-- Without the Ret Rotation macro (Prot, a plain Seal macro): a missed
-- Crusader is still kept, but no chat line.
MacroKitCharDB.made["Ret Rotation"] = nil
ClearPrinted()
clock = 50; Fire("PLAYER_REGEN_DISABLED"); Cast(20162); clock = 55; Fire("PLAYER_REGEN_ENABLED")
check(Count() == 1 and Last().ok == false, "a Crusader fight is kept without the Ret Rotation macro")
check(not Printed():find("Crusader not judged", 1, true), "but no chat line without the Ret Rotation macro: " .. Printed())
for i = #MacroKitCharDB.seals, 1, -1 do MacroKitCharDB.seals[i] = nil end

-- From here on, the paladin has MacroKit's Ret Rotation macro.
CreateMacro("Ret Rotation", 1, "/cast Seal of the Crusader", true)
MacroKitCharDB.made["Ret Rotation"] = true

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
ClearPrinted()
clock = 140.5; Fire("PLAYER_REGEN_DISABLED")
Fail(20271, "Spell is not ready yet."); Cast(20162)
clock = 142.2; Fail(20271, "Spell is not ready yet."); Cast(20287)
clock = 150; Fire("PLAYER_REGEN_ENABLED")
check(Last().fail == "cooling", "cooldown is the reason")
check(Last().why:find("8.0s before the Crusader went up, in the fight before", 1, true), "the history has the time since the last Judgement: " .. Last().why)
check(Printed():find("Crusader not judged:|r Judgement on cooldown (used 8.0s before). /macrokit seals for more", 1, true),
    "the chat line is short: " .. Printed())
check(not Printed():find("in the fight before", 1, true), "and leaves the detail to /macrokit seals")

-- No Crusader at all: not recorded, no chat line.
local n = Count()
ClearPrinted()
clock = 170; Fire("PLAYER_REGEN_DISABLED"); Cast(20287); clock = 175; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n, "a fight with no Crusader adds nothing")
check(Printed() == "", "and prints nothing")

-- A fight with no seals is not recorded.
clock = 190; Fire("PLAYER_REGEN_DISABLED"); Cast(678); clock = 195; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n, "a fight with no seals adds nothing")

-- Crusader put up out of combat, then the pull opens with Judgement.
clock = 300; Cast(20162)
clock = 310; Fire("PLAYER_REGEN_DISABLED"); clock = 310.5; Cast(20271); Cast(20287)
clock = 320; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n + 1 and Last().ok == true, "a Crusader cast just before the pull, judged in it, counts as judged")
check(Last().after == 10.5, "judged 10.5s after it went up: " .. tostring(Last().after))

-- Pulled with a Judgement out of combat (the cast lands before combat starts).
clock = 400; Cast(20162); clock = 405; Cast(20271)
clock = 405.1; Fire("PLAYER_REGEN_DISABLED"); clock = 406; Cast(20287); clock = 415; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n + 2 and Last().ok == true, "a Judgement that pulls counts for the Crusader before it")

-- Too long before the pull: not counted (and no Crusader in the fight).
clock = 500; Cast(20162)
clock = 540; Fire("PLAYER_REGEN_DISABLED"); Cast(20271); clock = 545; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n + 2, "a Crusader 40s before the pull is not counted")

-- Another seal cast after the Crusader, out of combat: not counted.
clock = 600; Cast(20162); clock = 602; Cast(20287)
clock = 605; Fire("PLAYER_REGEN_DISABLED"); Cast(20271); clock = 610; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n + 2, "a Crusader replaced before the pull is not counted")

-- Crusader before the pull, never judged: a miss.
clock = 700; Cast(20162)
clock = 705; Fire("PLAYER_REGEN_DISABLED"); clock = 707; Cast(20287); clock = 715; Fire("PLAYER_REGEN_ENABLED")
check(Count() == n + 3 and Last().ok == false and Last().why:find("Seal of Righteousness replaced it", 1, true),
    "a Crusader from before the pull that was never judged is a miss: " .. tostring(Last().why))

ClearPrinted()
SlashCmdList.MACROKIT("seals")
local out = Printed()
check(out:find("judged in 3 of the last 6 fights", 1, true), "/macrokit seals sums up: " .. out)
check(out:find("missed 1: Judgement still cooling down", 1, true), "and counts the reasons")
check(out:find("8.0s before the Crusader went up", 1, true), "and the full reason is in the history")
SlashCmdList.MACROKIT("seals chat")
check(MacroKitCharDB.sealChat == false, "/macrokit seals chat turns the chat line off")
