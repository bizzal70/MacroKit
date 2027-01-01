-- 0.32.9: the game put back an older copy of a rotation macro at login, and
-- MacroKit took it for the player's own change (a level 5 shaman, 27 Dec 2026).
MAX_ACCOUNT_MACROS = 0
EditMacro = function(index, name, icon, body)
    if name then MACROS[index].name = name end
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

CLASS, SPEC = "SHAMAN", nil
Learn("Lightning Bolt", "Healing Wave", "Rockbiter Weapon", "Earth Shock")
ns.ForgetSpellbook()
Fire("ADDON_LOADED", "MacroKit")
local NAME = "Shaman Rotation"
local HEAD = "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm,nodead]\n"
local OLD = HEAD .. "/cast [harm,nodead] Lightning Bolt\n"
local FULL = HEAD .. "/castsequence [harm,nodead] reset=combat Lightning Bolt, Lightning Bolt, Earth Shock, Lightning Bolt, Lightning Bolt"
MACROS[#MACROS + 1] = { name = NAME, icon = 1, body = OLD, perCharacter = true }
local at = #MACROS
local function Body() return MACROS[at].body end
local function Has(text) return Body():find(text, 1, true) ~= nil end
local function Said(text) return table.concat(PRINTED, " | "):find(text, 1, true) ~= nil end

-- The saved data exactly as it was that night, "changed yourself" and all.
ns.char.made[NAME], ns.char.written[NAME] = true, FULL
ns.char.editedNoted = { [NAME] = true }
ns.UpgradeMacros()
check(Has("Lightning Bolt, Earth Shock, Earth Shock"), "the stuck rotation gets Earth Shock back: " .. Body())
check(Has("/castsequence reset=combat "), "and an icon without a target: no conditions on the sequence")
check(not ns.char.editedNoted[NAME] and Said("Rewrote " .. NAME), "it's no longer called your change")

-- Put back again, to either older text: known from the kept ones.
for _, text in ipairs({ OLD, FULL }) do
    MACROS[at].body = text
    ns.UpgradeMacros()
    check(Has("Lightning Bolt, Earth Shock, Earth Shock"), "put back again: brought up to date again")
end

-- A spell the player takes out stays out, and so does any other change.
for i = #PRINTED, 1, -1 do PRINTED[i] = nil end
local mine = "#showtooltip Lightning Bolt\n/targetenemy [noharm][dead]\n/startattack [harm,nodead]\n/cast [harm,nodead] Earth Shock"
MACROS[at].body = mine
ns.UpgradeMacros()
ns.UpgradeMacros(true)
check(Body() == mine, "a spell you take out stays out: " .. Body())
check(Said("You changed " .. NAME .. " yourself"), "a change of your own is left alone, and said")

-- With no record at all, 0.37.0's text is still known.
ns.char.past, ns.char.pastLooked, ns.char.written[NAME] = nil, nil, nil
MACROS[at].body = FULL:gsub("^#showtooltip", "#showtooltip Lightning Bolt")
ns.UpgradeMacros()
check(Has("Lightning Bolt, Earth Shock, Earth Shock"), "the last version's text is brought up to date without a record: " .. Body())

-- 0.38.0's text at level 10, Flame Shock just learned, becomes 0.39.0's.
UnitLevel = function() return 10 end
Learn("Flame Shock", "Lightning Shield")
ns.ForgetSpellbook()
ns.char.past, ns.char.pastLooked, ns.char.written[NAME] = nil, nil, nil
MACROS[at].body = HEAD .. "/castsequence reset=combat Lightning Bolt, Flame Shock, Earth Shock, Earth Shock, Earth Shock, Earth Shock, Earth Shock, Earth Shock"
ns.UpgradeMacros()
check(Has("Lightning Bolt, Earth Shock, Lightning Shield, Earth Shock") and not Has("Flame Shock"), "0.38.0's text is brought up to date: " .. Body())

-- With no record at all: a line of your own is never taken for MacroKit's.
ns.char.past, ns.char.pastLooked = nil, nil
MACROS[at].body = OLD .. "/say mine"
ns.UpgradeMacros()
check(Has("/say mine"), "nor is an old text with a line you added")

-- Every rotation, at every step of learning its spells, is known as MacroKit's.
for class, set in pairs(ns.SETS) do
    CLASS = class
    for _, macro in ipairs(set.shared) do
        if macro.rotation then
            local spells, seen = {}, {}
            for _, spec in ipairs(set.order or {}) do
                ns.RotationBody(macro.rotation, function(s) if not seen[s] then seen[s] = true; spells[#spells + 1] = s end; return true end, spec, nil, true)
            end
            local known, tried, missed = {}, 0, {}
            for _, spell in ipairs(spells) do
                known[spell] = true
                for _, spec in ipairs(set.order or {}) do
                    local body = ns.RotationBody(macro.rotation, function(s) return known[s] == true end, spec)
                    tried = tried + 1
                    if not ns.IsEarlierRotation(macro, body) then missed[#missed + 1] = spell .. "/" .. spec .. ": " .. body end
                end
            end
            check(tried > 0 and #missed == 0, class .. " " .. macro.name .. ": " .. tried .. " earlier texts known" .. (missed[1] and (" NOT " .. #missed .. " " .. missed[1]) or ""))
        end
    end
end
