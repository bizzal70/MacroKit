-- Spell names corrected in the background: a spell the spellbook has under
-- another name is offered, and its macro is written with the spellbook's name.
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

CLASS, SPEC = "SHAMAN", 262
CLASS_NAMES.SHAMAN = "Shaman"
SPEC_NAMES[262] = "Elemental"
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")

-- The spellbook: what this character has, by the names the game uses.
local BOOK = {}
Enum = Enum or {}
Enum.SpellBookItemType = { Spell = 1, FutureSpell = 4 }
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #BOOK } end,
    GetSpellBookItemName = function(index) return BOOK[index] and BOOK[index].name end,
    GetSpellBookItemInfo = function(index) return BOOK[index] end,
}
local function Book(list) BOOK = list; ns.ForgetSpellbook() end

-- 1. Renamed: the client knows "Lightning Mastery" by an ID the spellbook
-- lists as Elemental Mastery, and IsPlayerSpell says no to it.
SPELL_IDS["Lightning Mastery"] = 16166
Learn("Lightning Bolt")
KNOWN[16166] = nil
Book({ { name = "Elemental Mastery", spellID = 16166 }, { name = "Lightning Bolt", spellID = SPELL_IDS["Lightning Bolt"] } })
check(ns.GameName("Lightning Mastery") == "Elemental Mastery", "a spell renamed in the spellbook is found by its ID: " .. tostring(ns.GameName("Lightning Mastery")))
local list = ns.Wanted()
local bolt
for _, macro in ipairs(list) do if macro.name == "Mastery Bolt" then bolt = macro end end
check(bolt and ns.Status(bolt) == "ready", "its macro is offered")
local body = ns.BodyFor(bolt)
check(body:find("/cast Elemental Mastery", 1, true) and body:find("#showtooltip Elemental Mastery", 1, true)
    and not body:find("Lightning Mastery", 1, true) and body:find("Lightning Bolt", 1, true),
    "and written with the spellbook's name, leaving the other spells as they are: " .. body)

-- 2. Same name but for capitals, punctuation or a rank.
SPELL_IDS["Rage of the Farseer"] = nil
Book({ { name = "Rage of the Far-Seer (Rank 1)", spellID = 777 } })
check(ns.GameName("Rage of the Farseer") == "Rage of the Far-Seer", "a rank, a hyphen or capitals don't hide a spell, and the rank isn't written into the macro: " .. tostring(ns.GameName("Rage of the Farseer")))
check(ns.Knows("Rage of the Farseer"), "and it counts as known")

-- 3. A near spelling, for a name the game has never heard of.
Book({ { name = "Call of the Element", spellID = 66842 } })
check(ns.GameName("Call of the Elements") == "Call of the Element", "a name one letter off is matched when nothing else is that close")
-- ... but not when two spells are that close,
Book({ { name = "Call of the Element", spellID = 1 }, { name = "Call of the Elemants", spellID = 2 } })
check(ns.GameName("Call of the Elements") == nil, "two spells that close: no guess")
-- ... nor to another spell MacroKit already names (Earth Shock is its own spell),
Book({ { name = "Earth Shock", spellID = 8042 } })
check(ns.GameName("Earth Shocks") == nil, "a near spelling is never taken for another spell MacroKit uses")
-- ... nor for a name the game knows (it's a different spell, just not learned).
SPELL_IDS["Frost Shock"] = 8056
Book({ { name = "Frost Shocks", spellID = 9999 } })
check(ns.GameName("Frost Shock") == nil and not ns.Knows("Frost Shock"), "a name the game knows is never matched by spelling alone")

-- 4. Added and kept up to date without a word.
Book({ { name = "Elemental Mastery", spellID = 16166 }, { name = "Lightning Bolt", spellID = SPELL_IDS["Lightning Bolt"] } })
ns.AddOne(bolt)
local index = GetMacroIndexByName("Mastery Bolt")
check(index > 0 and MACROS[index].body:find("/cast Elemental Mastery", 1, true), "an added macro casts the spellbook's name")
-- A macro written before this version, with the old name: corrected quietly.
MACROS[index].body = bolt.body
ns.char.written["Mastery Bolt"] = bolt.body
local before = #PRINTED
ns.UpgradeMacros()
check(MACROS[index].body:find("/cast Elemental Mastery", 1, true), "an existing macro with the old name is corrected")
check(#PRINTED == before, "without anything said in chat")
-- One the player changed is left alone.
MACROS[index].body = bolt.body .. "\n/say hi"
ns.UpgradeMacros()
check(MACROS[index].body:find("/say hi", 1, true) and MACROS[index].body:find("Lightning Mastery", 1, true), "a macro the player changed is left alone")

-- 5. /macrokit spells lists what was matched, for a bug report.
before = #PRINTED
SlashCmdList.MACROKIT("spells")
local said = table.concat(PRINTED, " | ", before + 1)
check(said:find("Lightning Mastery = Elemental Mastery", 1, true), "/macrokit spells lists the names matched: " .. said)
