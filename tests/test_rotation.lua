-- 0.32.0: rotation macros built from a recipe, with only the spells the
-- character knows, for its spec, written again as it levels and trains.
MAX_ACCOUNT_MACROS = 0
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    if name then MACROS[index].name = name end
    if body then MACROS[index].body = body end
end
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function Find(class, name)
    local set = ns.SETS[class]
    for _, macro in ipairs(set.shared) do if macro.name == name then return macro end end
end
local function Knows(...)
    local set = {}
    for _, s in ipairs({ ... }) do set[s] = true end
    return function(name) return set[name] == true end
end
local function Has(body, text) return body:find(text, 1, true) ~= nil end

-- Every rotation, with everything learned in every spec, fits the game.
for class, set in pairs(ns.SETS) do
    for _, macro in ipairs(set.shared) do
        if macro.rotation then
            for _, spec in ipairs(set.order or {}) do
                local body = ns.RotationBody(macro.rotation, function() return true end, spec)
                check(#body <= 255, class .. " " .. macro.name .. " fits in spec " .. spec .. " (" .. #body .. ")")
                check(not body:find("%s$") and body:find("^#showtooltip[ \n]"), macro.name .. " is a clean macro")
            end
        end
    end
end

-- The priest, leveling.
local priest = Find("PRIEST", "Priest Rotation").rotation
local b = ns.RotationBody(priest, Knows("Smite"))
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/cast [harm] Smite", "level 1: just Smite (" .. b .. ")")
b = ns.RotationBody(priest, Knows("Smite", "Shadow Word: Pain"))
check(Has(b, "/castsequence [harm] reset=combat Shadow Word: Pain, Smite, Smite"), "with SW: Pain: Pain first, then Smite")
b = ns.RotationBody(priest, Knows("Smite", "Shadow Word: Pain", "Mind Blast", "Shoot"), nil, nil, true)
local _, shoots = b:gsub("!Shoot", "")
check(Has(b, "/castsequence [harm] reset=combat Shadow Word: Pain, Mind Blast, !Shoot, !Shoot") and shoots >= 10
    and not Has(b, "null") and not Has(b, "Smite"),
    "level 16 with a wand: Pain, Mind Blast, then the wand, which can start again many times, and no dead stop (" .. shoots .. ")")
local noWand = ns.RotationBody(priest, Knows("Smite", "Shadow Word: Pain", "Mind Blast", "Shoot"), nil, nil, false)
check(Has(noWand, "reset=combat Shadow Word: Pain, Mind Blast, Smite") and not Has(noWand, "Shoot"), "without a wand on: Smite")
check(not b:find("\n/cast%s") and not b:find("/cast [^\n]*Shoot"), "the wand is a step of the sequence, never a line that would cut a cast short")
check(#b <= 255, "and it fits (" .. #b .. ")")

-- The warlock: Immolate until Corruption is learned.
local lock = Find("WARLOCK", "Lock Rotation").rotation
b = ns.RotationBody(lock, Knows("Shadow Bolt", "Immolate"))
check(Has(b, "reset=combat Immolate, Shadow Bolt") and Has(b, "/petattack [harm,nodead]"), "low level: Immolate, then Shadow Bolt, pet sent in")
b = ns.RotationBody(lock, Knows("Shadow Bolt", "Immolate", "Corruption", "Bane of Agony", "Shoot"), nil, nil, true)
check(Has(b, "reset=combat Corruption, Bane of Agony, !Shoot, !Shoot") and not Has(b, "Immolate"), "Corruption takes Immolate's place, then Agony and the wand, which pressing on leaves be")

-- The shaman: Lightning Bolt only pulls, then instant spells and the weapon.
local shaman = Find("SHAMAN", "Shaman Rotation").rotation
local HEAD = "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm,nodead]\n"
local SEQ = HEAD .. "/castsequence reset=combat "
local ES = ", Earth Shock, Earth Shock"
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock"), nil)
check(b == ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock"), 263), "Enhancement the same")
check(b == SEQ .. "Lightning Bolt" .. ES .. ES .. ES, "level 5: a Bolt, then Earth Shock each time")
local level = 10
UnitLevel = function() return level end
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Lightning Shield", "Flame Shock"), 263)
check(b == SEQ .. "Lightning Bolt, Earth Shock, Lightning Shield" .. ES .. ES .. ", Earth Shock", "level 10: Earth Shock first, then the shield: " .. b)
level = 18
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Lightning Shield", "Flame Shock"), 263)
check(b == SEQ .. "Lightning Bolt, Flame Shock, Lightning Shield" .. ES .. ES .. ", Earth Shock", "level 18: Flame Shock first: " .. b)
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Lightning Shield"), 263)
check(Has(b, "Lightning Bolt, Earth Shock, Lightning Shield, Earth Shock"), "level 18 without Flame Shock: Earth Shock")
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Flame Shock", "Lightning Shield", "Stormstrike"), 263)
check(b == SEQ .. "Lightning Bolt, Flame Shock, Stormstrike, Lightning Shield" .. ES .. ", Stormstrike" .. ES .. ", Stormstrike, Earth Shock" and #b <= 255,
    "Stormstrike joins the round, " .. #b .. " letters")
for _, spec in ipairs({ 262, 264 }) do
    b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Flame Shock"), spec)
    check(b == SEQ .. "Flame Shock, Lightning Bolt, Lightning Bolt, Earth Shock, Lightning Bolt, Lightning Bolt", "a caster keeps casting between the shocks: " .. b)
end
b = ns.RotationBody(shaman, Knows("Lightning Bolt"), nil)
check(b == HEAD .. "/cast Lightning Bolt", "level 1: just Lightning Bolt (" .. b .. ")")

-- The warrior: Protection gets its own spells.
local warrior = Find("WARRIOR", "Warrior Rotation").rotation
local WARRIOR_19 = Knows("Heroic Strike", "Charge", "Rend", "Overpower", "Revenge", "Sunder Armor", "Battle Stance",
    "Defensive Stance", "Bloodrage", "Thunder Clap", "Shield Block", "Hamstring", "Slam")
b = ns.RotationBody(warrior, WARRIOR_19, 71)
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm]\n/cast [nocombat,nostance:1] Battle Stance; [nocombat] Charge\n"
    .. "/castsequence [harm] reset=combat Rend, Heroic Strike, Heroic Strike",
    "Arms at 19: Battle Stance only before a pull, then the sequence: " .. b)
b = ns.RotationBody(warrior, Knows("Heroic Strike", "Charge", "Rend", "Battle Stance", "Mortal Strike", "Overpower", "Victory Rush"), 71)
check(b:find("Heroic Strike\n/cast Mortal Strike$") ~= nil and not Has(b, "Overpower") and not Has(b, "Victory Rush"),
    "Arms at 40: Mortal Strike after the sequence, nothing after it that a failure would stop: " .. b)
b = ns.RotationBody(warrior, WARRIOR_19, 73)
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm]\n"
    .. "/cast [nocombat,nostance:1] Battle Stance; [nocombat] Charge; [nostance:2] Defensive Stance\n"
    .. "/castsequence [combat,harm] reset=combat Shield Block, Revenge, Sunder Armor\n/cast [combat] Bloodrage",
    "Protection at 19: one sequence, Shield Block, Revenge, Sunder Armor; Bloodrage after: " .. b)
-- 0.32.2's mistake: a /cast that can fail (Revenge, Overpower, Bloodrage)
-- in front of the sequence stops it in Forever.
local seqAt = b:find("/castsequence", 1, true)
check(not b:sub(1, seqAt):find("Revenge", 1, true) and not b:sub(1, seqAt):find("Bloodrage", 1, true), "nothing that can fail comes before the sequence")
check(not Has(b, "Thunder Clap") and not Has(b, "null"), "Thunder Clap on its own button; no stop")
b = ns.RotationBody(warrior, Knows("Charge", "Revenge", "Sunder Armor", "Battle Stance", "Defensive Stance", "Bloodrage",
    "Shield Block", "Shield Slam"), 73)
check(#b <= 255 and Has(b, "Shield Block, Revenge, Shield Slam, Sunder Armor"), "Protection at 40 adds Shield Slam and fits: " .. #b)
b = ns.RotationBody(warrior, Knows("Charge", "Sunder Armor", "Battle Stance", "Defensive Stance"), 73)
check(Has(b, "/cast [combat,harm] Sunder Armor"), "before Revenge and Shield Block: just Sunder Armor")
-- 0.32.8: Protection is back on 0.32.4's loop, the one that played best.
-- Tank Group (0.32.7): one sequence, so the Shout doesn't go off on every press.
local tankGroup
for _, m in ipairs(ns.SETS.WARRIOR.specs[73]) do if m.name == "Tank Group" then tankGroup = m end end
check(tankGroup and #tankGroup.body <= 255 and select(2, tankGroup.body:gsub("Thunder Clap", "")) == 6
    and select(2, tankGroup.body:gsub("Demoralizing Shout", "")) == 1 and not tankGroup.body:find("\n/cast ", 1, true),
    "Tank Group: Thunder Clap, the Shout once, five more Thunder Claps, all in one sequence")
b = ns.RotationBody(warrior, Knows("Heroic Strike", "Battle Stance"), nil)
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm]\n/cast [nocombat,nostance:1] Battle Stance\n/cast [harm] Heroic Strike", "level 1 warrior: " .. b)
b = ns.RotationBody(warrior, function() return true end, nil, true)
check(#b <= 255, "static warrior body fits: " .. #b)
b = ns.RotationBody(warrior, function() return true end, 73, true)
check(#b <= 255, "everything-known Protection body fits: " .. #b)

-- No rotation keeps a "null" stop (a red question mark, and dead after it).
for class, set in pairs(ns.SETS) do
    for _, macro in ipairs(set.shared) do
        if macro.rotation then
            for _, spec in ipairs(set.order or {}) do
                check(not ns.RotationBody(macro.rotation, function() return true end, spec):find("null"), class .. " " .. spec .. ": no null stop")
            end
        end
    end
end

-- The rogue: talents swap the builder.
local rogue = Find("ROGUE", "Rogue Rotation").rotation
b = ns.RotationBody(rogue, Knows("Sinister Strike", "Eviscerate"))
check(Has(b, "reset=target/combat Sinister Strike, Sinister Strike, Sinister Strike, Eviscerate") and not Has(b, "Cheap Shot"),
    "level 7: three Sinister Strikes, then Eviscerate; no Cheap Shot before it's learned")
check(b:sub(-#"\n/targetenemy [noharm][dead]") == "\n/targetenemy [noharm][dead]" and select(2, b:gsub("/targetenemy", "")) == 1,
    "and the line that picks an enemy comes last, once: " .. b)
b = ns.RotationBody(rogue, Knows("Sinister Strike", "Eviscerate", "Hemorrhage", "Cheap Shot"))
check(Has(b, "Hemorrhage, Hemorrhage") and not Has(b, "Sinister") and Has(b, "/cast [stealth] Cheap Shot"), "Hemorrhage takes Sinister Strike's place")

check(Has(b, "/castsequence [nostealth] reset=target/combat Hemorrhage") and #b <= 255, "with Cheap Shot, the sequence waits for Stealth to end")
-- A level 3 rogue in Stealth (31 Dec 2026): both macros did nothing there.
b = ns.RotationBody(rogue, Knows("Sinister Strike", "Eviscerate", "Stealth"))
check(Has(b, "/castsequence reset=target/combat Sinister Strike"), "before Cheap Shot, the rotation works from Stealth too: " .. b)
do
    local opener = Find("ROGUE", "Opener")
    CLASS, SPEC = "ROGUE", nil
    Learn("Sinister Strike", "Eviscerate", "Stealth")
    ns.ForgetSpellbook()
    b = ns.BodyFor(opener)
    check(Has(b, "\n/cast Sinister Strike") and not Has(b, "Ambush") and Has(b, "/targetenemy [noharm][dead]"), "before Ambush, Opener is Sinister Strike in Stealth or out: " .. b)
    Learn("Ambush")
    ns.ForgetSpellbook()
    check(Has(ns.BodyFor(opener), "/cast [stealth] Ambush; Sinister Strike"), "with Ambush, it opens with it")
end

-- A wand in the ranged slot, as the game says.
local WAND_ON = true
GetInventoryItemID = function(_, slot) return (slot == 18 and WAND_ON) and 5240 or nil end
C_Item = C_Item or {}
C_Item.GetItemInfoInstant = function(id) return id, "Weapon", "Wands", "INVTYPE_RANGEDRIGHT", 1, 2, 19 end
check(ns.WandEquipped(), "a wand in the ranged slot is seen")
WAND_ON = false
check(not ns.WandEquipped(), "and an empty slot isn't a wand")
WAND_ON = true

-- In the game: the priest's macro is written again as she learns Mind Blast.
CLASS, SPEC = "PRIEST", nil
Learn("Smite", "Shadow Word: Pain")
ns.ForgetSpellbook()
Fire("ADDON_LOADED", "MacroKit")
local macro = Find("PRIEST", "Priest Rotation")
local first = ns.BodyFor(macro)
MACROS[#MACROS + 1] = { name = "Priest Rotation", icon = 1, body = first, perCharacter = true }
ns.char.made["Priest Rotation"], ns.char.written["Priest Rotation"] = true, first
Fire("PLAYER_LOGIN")
Learn("Mind Blast")
ns.ForgetSpellbook()
ns.UpgradeMacros(true)
local now = MACROS[GetMacroIndexByName("Priest Rotation")].body
check(Has(now, "Shadow Word: Pain, Mind Blast"), "learning Mind Blast writes it into the rotation: " .. now)
local said = table.concat(PRINTED, " | ")
check(said:find("Rewrote Priest Rotation for the spells you know now.", 1, true) and not said:find("up to date with this version", 1, true), "it says which rotation was rewritten, not 'brought up to date'")
-- The Opener an earlier version made is put right, and gets Ambush later.
do
    local class, spec = CLASS, SPEC
    CLASS, SPEC = "ROGUE", nil
    local opener = Find("ROGUE", "Opener")
    MACROS[#MACROS + 1] = { name = "Opener", icon = 1, body = opener.body, perCharacter = true }
    ns.char.made["Opener"], ns.char.written["Opener"] = true, opener.body
    local learned = ns.Learned
    ns.Learned = function(name) return name == "Sinister Strike" or name == "Stealth" end
    ns.UpgradeMacros(true)
    check(not Has(MACROS[GetMacroIndexByName("Opener")].body, "Ambush"), "an Opener already on the bar is put right: " .. MACROS[GetMacroIndexByName("Opener")].body)
    ns.Learned = function(name) return name == "Sinister Strike" or name == "Stealth" or name == "Ambush" end
    ns.UpgradeMacros(true)
    check(Has(MACROS[GetMacroIndexByName("Opener")].body, "[stealth] Ambush; Sinister Strike"), "and learning Ambush puts it in")
    ns.Learned = learned
    CLASS, SPEC = class, spec
end
-- One the player changed is left alone.
MACROS[GetMacroIndexByName("Priest Rotation")].body = "/cast Smite\n/say mine"
Learn("Shoot")
ns.ForgetSpellbook()
ns.UpgradeMacros(true)
check(MACROS[GetMacroIndexByName("Priest Rotation")].body == "/cast Smite\n/say mine", "a rotation you changed yourself is left alone")
said = table.concat(PRINTED, " | ")
local _, told = said:gsub("You changed Priest Rotation yourself", "")
check(told == 1, "and you're told once that it no longer follows your level")
ns.UpgradeMacros(true)
_, told = table.concat(PRINTED, " | "):gsub("You changed Priest Rotation yourself", "")
check(told == 1, "only once")
-- Taking the wand off rewrites it with Smite (once the game says the slot changed).
local w = ns.BodyFor(macro)
MACROS[GetMacroIndexByName("Priest Rotation")].body = w
ns.char.written["Priest Rotation"] = w
check(Has(w, "!Shoot"), "with the wand on: the wand")
WAND_ON = false
ns.UpgradeMacros()
check(Has(MACROS[GetMacroIndexByName("Priest Rotation")].body, "Mind Blast, Smite"), "wand off: Smite, written by itself")

-- Forever's rule (26 Dec 2026): a /cast that fails with an error stops the
-- rest of the macro. So in every rotation, every spec, only pull and stance
-- lines (which don't fail mid-fight) may come before the sequence.
local BEFORE_OK = { ["Battle Stance"] = true, ["Defensive Stance"] = true, ["Charge"] = true, ["Cheap Shot"] = true }
for class, set in pairs(ns.SETS) do
    for _, macro in ipairs(set.shared) do
        if macro.rotation then
            for _, spec in ipairs(set.order or { 0 }) do
                local body = ns.RotationBody(macro.rotation, function() return true end, spec)
                local before = body:match("^(.-)/castsequence") or ""
                for line in before:gmatch("[^\n]+") do
                    local rest = line:match("^/cast%s+(.+)$")
                    if rest then
                        for clause in (rest .. ";"):gmatch("([^;]*);") do
                            local spell = clause:gsub("%b[]", ""):match("^%s*!?(.-)%s*$")
                            check(BEFORE_OK[spell], class .. " " .. macro.name .. " (" .. spec .. "): " .. spell .. " may fail, so it can't come before the sequence")
                        end
                    end
                end
            end
        end
    end
end
