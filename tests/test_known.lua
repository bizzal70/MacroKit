-- Knowing a spell when the client's ID for its name isn't the spellbook's:
-- Ghost Wolf and Rage of the Farseer on an Enhancement shaman (CurseForge
-- report, 2026-11-30).
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

CLASS, SPEC = "SHAMAN", 263
CLASS_NAMES.SHAMAN = "Shaman"
SPEC_NAMES[263] = "Enhancement"
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")

-- The client knows the names, but by IDs IsPlayerSpell says no to.
SPELL_IDS["Ghost Wolf"], SPELL_IDS["Rage of the Farseer"], SPELL_IDS["Stormstrike"] = 2645, 900001, 17364
SPELL_IDS["Chain Lightning"] = 421
Learn("Stormstrike")

-- Without a spellbook to read, that's a no, as before.
check(not ns.Knows("Ghost Wolf"), "with no spellbook to read, an ID the client says no to is not known")

-- The spellbook lists them: learned. The greyed-out one still to come and
-- another spec's spell don't count.
local BOOK = {
    { name = "Ghost Wolf" }, { name = "Rage of the Farseer" }, { name = "Stormstrike" },
    { name = "Chain Lightning", itemType = 4 }, { name = "Lava Burst", isOffSpec = true },
}
Enum = Enum or {}
Enum.SpellBookItemType = { Spell = 1, FutureSpell = 4 }
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #BOOK } end,
    GetSpellBookItemName = function(index) return BOOK[index] and BOOK[index].name end,
    GetSpellBookItemInfo = function(index) return BOOK[index] end,
}
ns.ForgetSpellbook()
check(ns.Knows("Ghost Wolf") and ns.Knows("Rage of the Farseer"), "Ghost Wolf and Rage of the Farseer in the spellbook are known")
check(ns.Learned("Ghost Wolf"), "and count as learned, for working out the spec")
check(not ns.Knows("Chain Lightning"), "a spell still to come (greyed out in the spellbook) is not known")
check(not ns.Knows("Lava Burst"), "nor is a spell the client has no ID for and the spellbook lists only for another spec")

-- The macros that use them are offered.
local found = {}
local list, _, spec = ns.Wanted()
for _, macro in ipairs(list or {}) do found[macro.name] = ns.Status(macro) end
check(spec == 263 and found["Ghost Wolf"] == "ready" and found["Farseer"] == "ready",
    "the Ghost Wolf and Farseer macros are offered: " .. tostring(spec) .. " " .. tostring(found["Ghost Wolf"]) .. ", " .. tostring(found["Farseer"]))

-- Another way the client can say yes: IsSpellKnownOrOverridesKnown.
C_SpellBook = nil
ns.ForgetSpellbook()
IsSpellKnownOrOverridesKnown = function(id) return id == 2645 end
check(ns.Knows("Ghost Wolf") and not ns.Knows("Rage of the Farseer"), "an override the client knows counts as known")
IsSpellKnownOrOverridesKnown = nil

-- Learning a spell: the spellbook is read again (it isn't kept stale).
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #BOOK } end,
    GetSpellBookItemName = function(index) return BOOK[index] and BOOK[index].name end,
    GetSpellBookItemInfo = function(index) return BOOK[index] end,
}
BOOK[4].itemType = 1
Fire("SPELLS_CHANGED")
check(ns.Knows("Chain Lightning"), "once learned, a spell is known after the spellbook changes")
