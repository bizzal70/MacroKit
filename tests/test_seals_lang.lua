-- The seal check on a non-English game client: casts are matched by spell
-- ID (every rank), a rank the lists don't know by the game's own (German)
-- name, and the red messages by the game's message name or its translated
-- strings, never by English words.
local clock = 100
GetTime = function() return clock end
local GERMAN = {
    [20271] = "Richturteil",
    [21082] = "Siegel des Kreuzfahrers", [20308] = "Siegel des Kreuzfahrers", [99001] = "Siegel des Kreuzfahrers",
    [21084] = "Siegel der Rechtschaffenheit", [20293] = "Siegel der Rechtschaffenheit",
    [20163] = "Siegel der Wut", [20164] = "Siegel der Gerechtigkeit", [20165] = "Siegel des Lichts",
    [20166] = "Siegel der Weisheit", [20375] = "Siegel des Befehls", [407798] = "Siegel des Martyriums",
    [678] = "Heiliger Stoß",
}
C_Spell.GetSpellName = function(id) return GERMAN[id] end
local SECRET = {}
issecretvalue = function(v) return v == SECRET end
ERR_SPELL_COOLDOWN = "Zauber ist noch nicht bereit."
ERR_OUT_OF_RANGE = "Außer Reichweite."
local MESSAGES = { [51] = "ERR_OUT_OF_MANA", [52] = "ERR_GENERIC_THROTTLE" }
GetGameMessageInfo = function(t) return MESSAGES[t] end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")
local function Cast(id) Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", id) end
local function Fail(id, messageType, text) Fire("UNIT_SPELLCAST_FAILED", "player", "x", id); Fire("UI_ERROR_MESSAGE", messageType, text) end
local function Last() return MacroKitCharDB.seals[#MacroKitCharDB.seals] end

check(ns.SealKind(20308) == "crusader" and ns.SealKind(20271) == "judgement" and ns.SealKind(20419) == "seal",
    "spell IDs say what a cast is, whatever the language")
check(ns.SealKind(99001, "Siegel des Kreuzfahrers") == "crusader", "a rank not in the list: the game's own name for the Crusader")
check(ns.SealKind(SECRET, "Richturteil") == "judgement", "a hidden spell ID: the game's name for it")
check(ns.SealKind(678, "Heiliger Stoß") == nil, "other spells are left out")

-- Rank 6 Crusader, judged: counts.
clock = 200; Fire("PLAYER_REGEN_DISABLED"); Cast(20308); clock = 201; Cast(20271); clock = 210; Fire("PLAYER_REGEN_ENABLED")
check(Last() and Last().ok == true, "a German Crusader judged counts as judged")

-- Judgement refused on cooldown (translated message), Righteousness replaces it.
clock = 214; Fire("PLAYER_REGEN_DISABLED")
Fail(20271, 1, "Zauber ist noch nicht bereit."); Cast(20308)
clock = 216; Cast(20293); clock = 220; Fire("PLAYER_REGEN_ENABLED")
check(Last().ok == false and Last().fail == "cooling", "the translated cooldown message is understood: " .. tostring(Last().why))
check(Last().why:find("Siegel der Rechtschaffenheit replaced it", 1, true), "and the seal that replaced it has the game's name")

-- Too early, known by the game's message name.
clock = 300; Fire("PLAYER_REGEN_DISABLED")
Fail(20271, 52, "Das könnt Ihr noch nicht tun."); clock = 300.1; Cast(21082)
clock = 303; Cast(20293); clock = 310; Fire("PLAYER_REGEN_ENABLED")
check(Last().fail == "early", "the game's message name says it was too early: " .. tostring(Last().fail))

-- Out of range by translated string, no mana by message name.
clock = 400; Fire("PLAYER_REGEN_DISABLED"); Cast(21082)
clock = 401; Fail(20271, 1, "Außer Reichweite."); clock = 405; Fire("PLAYER_REGEN_ENABLED")
check(Last().fail == "range", "out of range from the translated string")
clock = 500; Fire("PLAYER_REGEN_DISABLED"); Cast(21082)
clock = 501; Fail(20271, 51, "Nicht genug Mana"); clock = 505; Fire("PLAYER_REGEN_ENABLED")
check(Last().fail == "mana", "no mana from the game's message name")
