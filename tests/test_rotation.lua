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

-- The priest, as Shannin levels.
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

-- The shaman: pull, then melee spells; the sequence stops after the pull.
local shaman = Find("SHAMAN", "Shaman Rotation").rotation
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Flame Shock"), 263)
check(Has(b, "reset=combat Lightning Bolt, Flame Shock, null") and Has(b, "/cast [harm,nodead] Earth Shock")
    and not Has(b, "Stormstrike") and not b:find("Earth Shock\n/cast [harm,nodead] Lightning Bolt", 1, true),
    "level 10 Enhancement: Bolt, Flame Shock, then Earth Shock; no Stormstrike before the talent")
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Flame Shock", "Stormstrike"), 263)
check(Has(b, "/cast [harm,nodead] Stormstrike\n/cast [harm,nodead] Earth Shock"), "with the talent, Stormstrike comes first")
b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock", "Flame Shock"), 262)
check(b:find("/cast %[harm,nodead%] Lightning Bolt$") ~= nil, "Elemental casts Lightning Bolt between shocks")
b = ns.RotationBody(shaman, Knows("Lightning Bolt"), nil)
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm,nodead]\n/cast [harm,nodead] Lightning Bolt", "level 1: just Lightning Bolt (" .. b .. ")")

-- The warrior: Protection gets its own spells.
local warrior = Find("WARRIOR", "Warrior Rotation").rotation
local WARRIOR_19 = Knows("Heroic Strike", "Charge", "Rend", "Overpower", "Revenge", "Sunder Armor", "Battle Stance",
    "Defensive Stance", "Bloodrage", "Thunder Clap", "Shield Block", "Hamstring")
b = ns.RotationBody(warrior, WARRIOR_19, 71)
print(b)
check(Has(b, "/cast [nostance:1] Battle Stance; [nocombat] Charge") and Has(b, "/castsequence [harm] reset=combat Rend, Heroic Strike, Heroic Strike, Heroic Strike")
    and Has(b, "/cast Overpower") and not Has(b, "Revenge") and not Has(b, "Sunder") and not Has(b, "null") and not Has(b, "Defensive"),
    "Arms: Battle Stance, Charge, Overpower, Rend then Heroic Strikes, no stop")
check(b:find("Overpower\n/castsequence", 1, true) ~= nil, "Arms: the sequence comes after the ready-when-ready spells")
b = ns.RotationBody(warrior, WARRIOR_19, 73)
print(b)
check(b == "#showtooltip Revenge\n/targetenemy [noharm][dead]\n"
    .. "/cast [nocombat,nostance:1] Battle Stance; [nocombat] Charge; [nostance:2] Defensive Stance\n"
    .. "/cast [combat] Bloodrage\n/cast Revenge\n/cast Thunder Clap\n/cast [harm] Sunder Armor",
    "Protection at 19 (Bizzshan): Charge from Battle Stance, Defensive in the fight, Revenge, Thunder Clap, Sunder Armor")
check(not Has(b, "Rend") and not Has(b, "Heroic Strike") and not Has(b, "Overpower"), "Protection: no Rend, Heroic Strike or Overpower")
b = ns.RotationBody(warrior, Knows("Heroic Strike", "Charge", "Rend", "Overpower", "Revenge", "Sunder Armor", "Battle Stance",
    "Defensive Stance", "Bloodrage", "Thunder Clap", "Shield Slam", "Victory Rush"), 73)
check(#b <= 255 and Has(b, "/cast Revenge\n/cast Shield Slam\n/cast Thunder Clap"), "Protection with Shield Slam still fits: " .. #b)
b = ns.RotationBody(warrior, Knows("Revenge", "Sunder Armor", "Battle Stance", "Defensive Stance", "Charge", "Victory Rush"), 73)
check(Has(b, "/cast Victory Rush\n/cast Revenge"), "Victory Rush stays while there's room")
b = ns.RotationBody(warrior, Knows("Heroic Strike", "Battle Stance"), nil)
check(b == "#showtooltip\n/targetenemy [noharm][dead]\n/startattack [harm]\n/cast [nostance:1] Battle Stance\n/cast [harm] Heroic Strike", "level 1 warrior: " .. b)
b = ns.RotationBody(warrior, function() return true end, nil, true)
check(#b <= 255, "static warrior body fits: " .. #b)
b = ns.RotationBody(warrior, function() return true end, 73, true)
check(#b <= 255, "everything-known Protection body fits: " .. #b)

b = ns.RotationBody(shaman, Knows("Lightning Bolt", "Earth Shock"), 263)
check(Has(b, "/castsequence [harm,nodead] reset=combat Lightning Bolt, null\n/cast [harm,nodead] Earth Shock"), "one pull spell and a line after it: still stops after the pull")

-- The rogue: talents swap the builder.
local rogue = Find("ROGUE", "Rogue Rotation").rotation
b = ns.RotationBody(rogue, Knows("Sinister Strike", "Eviscerate"))
check(Has(b, "reset=combat Sinister Strike, Sinister Strike, Sinister Strike, Sinister Strike, Eviscerate") and not Has(b, "Cheap Shot"),
    "level 7: four Sinister Strikes, then Eviscerate; no Cheap Shot before it's learned")
b = ns.RotationBody(rogue, Knows("Sinister Strike", "Eviscerate", "Hemorrhage", "Cheap Shot"))
check(Has(b, "Hemorrhage, Hemorrhage") and not Has(b, "Sinister") and Has(b, "/cast [stealth,harm,nodead] Cheap Shot"), "Hemorrhage takes Sinister Strike's place")

-- A wand in the ranged slot, as the game says.
local WAND_ON = true
GetInventoryItemID = function(_, slot) return (slot == 18 and WAND_ON) and 5240 or nil end
C_Item = C_Item or {}
C_Item.GetItemInfoInstant = function(id) return id, "Weapon", "Wands", "INVTYPE_RANGEDRIGHT", 1, 2, 19 end
check(ns.WandEquipped(), "a wand in the ranged slot is seen")
WAND_ON = false
check(not ns.WandEquipped(), "and an empty slot isn't a wand")
WAND_ON = true

-- In the game: Shannin's macro is written again as she learns Mind Blast.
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
-- One the player changed is left alone.
MACROS[GetMacroIndexByName("Priest Rotation")].body = "/cast Smite\n/say mine"
Learn("Shoot")
ns.ForgetSpellbook()
ns.UpgradeMacros(true)
check(MACROS[GetMacroIndexByName("Priest Rotation")].body == "/cast Smite\n/say mine", "a rotation you changed yourself is left alone")
-- Taking the wand off rewrites it with Smite (once the game says the slot changed).
local w = ns.BodyFor(macro)
MACROS[GetMacroIndexByName("Priest Rotation")].body = w
ns.char.written["Priest Rotation"] = w
check(Has(w, "!Shoot"), "with the wand on: the wand")
WAND_ON = false
ns.UpgradeMacros()
check(Has(MACROS[GetMacroIndexByName("Priest Rotation")].body, "Mind Blast, Smite"), "wand off: Smite, written by itself")
