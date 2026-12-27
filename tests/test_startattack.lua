-- 0.8.0: attack macros also start auto-attack, so a press with no rage,
-- energy or mana still starts swinging. Crowd control that breaks on damage
-- is left alone; hunters' shots start Auto Shot; stealth openers only once
-- out of stealth. Macros already added are brought up to date unless the
-- player changed them.
EditMacro = function(index, name, icon, body)
    assert(not IN_COMBAT, "EditMacro in combat")
    MACROS[index].body = body
end

local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end

local function Find(class, name)
    local set = ns.SETS[class]
    for _, macro in ipairs(set.shared or {}) do if macro.name == name then return macro end end
    for _, list in pairs(set.specs or {}) do
        for _, macro in ipairs(list) do if macro.name == name then return macro end end
    end
end
local function Has(body, text) return body:find(text, 1, true) ~= nil end

-- What the macros say.
check(Has(Find("WARRIOR", "Strike").body, "/startattack [harm,nodead]"), "Heroic Strike starts auto-attack")
check(Has(Find("MAGE", "Fire Blast").body, "/startattack [harm,nodead]"), "a caster's attack starts auto-attack too")
check(Has(Find("HUNTER", "Arcane Shot").body, "/startattack [harm,nodead]") and not Has(Find("HUNTER", "Arcane Shot").body, "Auto Shot"),
    "a hunter's shot uses /startattack too (Forever, like the current game, starts Auto Shot with it)")
check(Has(Find("ROGUE", "Opener").body, "/startattack [nostealth,harm,nodead]"), "a stealth opener only starts attacking out of stealth")
for _, cc in ipairs({ { "ROGUE", "Sap" }, { "ROGUE", "Blind" }, { "MAGE", "Sheep" }, { "PALADIN", "Repent" },
        { "DRUID", "Hibernate" }, { "DRUID", "Roots" }, { "WARLOCK", "Fear" }, { "WARLOCK", "Banish" },
        { "ROGUE", "Gouge" }, { "HUNTER", "Scatter Shot" } }) do
    local body = Find(cc[1], cc[2]).body
    check(not Has(body, "/startattack") and not Has(body, "Auto Shot"), cc[2] .. " (breaks on damage) does not start attacking")
end
check(not Has(Find("PALADIN", "Heal").body, "/startattack"), "heals do not start attacking")
-- The rotation buttons: one press each time, the seal kept up.
local ret = Find("PALADIN", "Ret Rotation")
check(Has(ret.body, "reset=combat Seal of the Crusader, Judgement, Seal of Righteousness,")
    and ret.body:find("/targetenemy", 1, true) < ret.body:find("/castsequence", 1, true)
    and ret.body:find("/castsequence", 1, true) < ret.body:find("/cast [harm,nodead] Judgement", 1, true),
    "Ret Rotation targets first, starts over after each fight (not on a new target), and judges after the seal goes up")
check(ret.body:find("^#showtooltip Judgement\n") ~= nil, "Ret Rotation's button shows Judgement and its cooldown, not the next seal")
check(not Has(ns.BodyFor(ret), "Seal of Command"), "before level 56 it uses Seal of Righteousness")
Learn("Seal of Command")
ns.ForgetSpellbook()
check(Has(ns.BodyFor(ret), "Seal of the Crusader, Judgement, Seal of Command, Holy Strike") and not Has(ns.BodyFor(ret), "Righteousness"),
    "once Seal of Command is learned it takes Righteousness's place")
local count = 0
for class, set in pairs(ns.SETS) do
    local function Each(list)
        for _, macro in ipairs(list or {}) do
            check(#macro.body <= ns.MAX_BODY, class .. " " .. macro.name .. " still fits the game's macro size")
            if not macro.extra and (Has(macro.body, "/startattack [") or macro.body:find("/startattack$") or Has(macro.body, "!Auto Shot")) then count = count + 1 end
        end
    end
    Each(set.shared)
    for _, list in pairs(set.specs or {}) do Each(list) end
end
check(count == 102, "102 attack macros start auto-attack (" .. count .. ")")
-- 0.30.0: Melee works at any distance and sends the pet in (it took in
-- 0.29.0's Shot or Stab, which only copied it).
local melee = Find("HUNTER", "Melee")
check(Find("HUNTER", "Shot or Stab") == nil and Has(melee.body, "/petattack [harm,nodead]")
    and melee.body:find("/petattack", 1, true) < melee.body:find("/startattack", 1, true)
    and melee.body:find("/startattack", 1, true) < melee.body:find("Raptor Strike", 1, true),
    "Melee sends the pet in and starts attacking (Auto Shot at range) before Raptor Strike; no Shot or Stab copy")

-- Every class has a first attack button from level 1: it needs only a
-- spell the class starts with, picks the nearest enemy when none is
-- targeted, and starts auto-attack (Auto Shot for a hunter).
for _, start in ipairs({ { "PALADIN", "Holy Strike", "Seal of Righteousness" }, { "WARRIOR", "Strike", "Heroic Strike" },
        { "ROGUE", "Opener", "Sinister Strike" }, { "HUNTER", "Shoot", "Auto Shot" }, { "HUNTER", "Melee", "Raptor Strike" },
        { "MAGE", "Fireball", "Fireball" }, { "PRIEST", "Smite", "Smite" }, { "SHAMAN", "Lightning Bolt", "Lightning Bolt" },
        { "DRUID", "Wrath", "Wrath" }, { "WARLOCK", "Shadow Bolt", "Shadow Bolt" } }) do
    local macro = Find(start[1], start[2])
    check(macro and #macro.spells == 1 and macro.spells[1] == start[3]
        and Has(macro.body, "/targetenemy [noharm][dead]") and Has(macro.body, "/startattack"),
        start[1] .. " " .. start[2] .. " works from level 1 with only " .. start[3])
end
check(Find("PRIEST", "Mind Blast") and Has(Find("PRIEST", "Mind Blast").body, "/startattack [harm,nodead]"), "every priest has Mind Blast, starting auto-attack")
for _, id in ipairs({ 256, 257 }) do
    local found
    for _, macro in ipairs(ns.SETS.PRIEST.specs[id]) do if macro.name == "Holy Fire" then found = macro end end
    check(found and Has(found.body, "[@mouseover,harm,nodead][] Holy Fire"), "spec " .. id .. " (Discipline, Holy) has Holy Fire")
end
for _, macro in ipairs(ns.SETS.PRIEST.specs[258]) do check(macro.name ~= "Holy Fire", "Shadow does not get Holy Fire (" .. macro.name .. ")") end
check(Find("PRIEST", "Smite") and Has(Find("PRIEST", "Smite").body, "/startattack [harm,nodead]") and Has(Find("PRIEST", "Smite").body, "[@mouseover,harm,nodead][] Smite"), "priests have a Smite macro, on mouseover or target, that starts auto-attack")
for _, id in ipairs(ns.SETS.PRIEST.order) do
    local n = 0
    for _, list in ipairs({ ns.SETS.PRIEST.shared, ns.SETS.PRIEST.specs[id] or {} }) do
        for _, macro in ipairs(list) do if not macro.extra and not macro.manual then n = n + 1 end end
    end
    check(n <= 18, "a priest's shared and spec macros still fit in 18 slots (spec " .. id .. ")")
end

-- Macros already in the list.
SPEC = nil
Learn("Hammer of Justice", "Holy Light", "Holy Strike")
local stun = Find("PALADIN", "Stun")
local oldStun = stun.body:gsub("/startattack %[harm,nodead%]\n", "")
CreateMacro("Stun", 1, oldStun, true)                       -- added by MacroKit 0.7
CreateMacro("Heal", 1, "/say my own heal", true)            -- the player's own
Fire("ADDON_LOADED", "MacroKit")
ns.char.made.Stun = true
local judge = Find("PALADIN", "Judgement")
check(judge and Has(judge.body, "/startattack [harm,nodead]") and Has(judge.body, "Judgement"), "the paladin's Judgement starts the auto-attack too")
local mine = Find("PALADIN", "Exorcism")
CreateMacro("Exorcism", 1, "#showtooltip\n/cast Exorcism\n/say changed by me", true)
ns.char.made.Exorcism = true
local updated = ns.UpgradeMacros()
local function BodyOf(name) return MACROS[GetMacroIndexByName(name)].body end
check(BodyOf("Stun") == stun.body, "a macro MacroKit added before is brought up to date")
check(BodyOf("Exorcism") == "#showtooltip\n/cast Exorcism\n/say changed by me", "one the player changed is left alone")
check(BodyOf("Heal") == "/say my own heal", "and one the player made is never touched")
check(#updated == 1 and updated[1] == "Stun", "only the untouched one is updated")
check(table.concat(PRINTED, " | "):find("up to date with this version: Stun", 1, true), "and it says so in chat")
check(ns.char.written.Stun == stun.body, "the text it gave the macro is remembered")
check(#ns.UpgradeMacros() == 0, "a second look changes nothing")
IN_COMBAT = true
check(#ns.UpgradeMacros() == 0, "nothing is changed in combat")
IN_COMBAT = false

-- A hunter's shot already updated by 0.8.0 (with !Auto Shot at the end)
-- is switched to /startattack.
CLASS = "HUNTER"
local arcane = Find("HUNTER", "Arcane Shot")
local shot080 = "#showtooltip Arcane Shot\n/cast [@mouseover,harm,nodead][] Arcane Shot\n/cast [harm,nodead] !Auto Shot"
CreateMacro("Arcane Shot", 1, shot080, true)
ns.char.made["Arcane Shot"] = true
ns.UpgradeMacros()
check(BodyOf("Arcane Shot") == arcane.body, "a hunter macro from 0.8.0 is switched from !Auto Shot to /startattack")
-- 0.31.0: MacroKit's own macros whose record was lost are known by their
-- text (today's or an earlier version's) and brought up to date; one the
-- player wrote under the same name is left alone.
CreateMacro("Melee", 1, "#showtooltip\n/startattack\n/cast [mod:shift] Wing Clip; Raptor Strike\n", true)
CreateMacro("Mark", 1, "/cast Hunter's Mark\n/say mine", true)
ns.char.made.Melee, ns.char.made.Mark, ns.char.written.Melee = nil, nil, nil
ns.UpgradeMacros()
check(BodyOf("Melee") == Find("HUNTER", "Melee").body and ns.char.made.Melee, "an old Melee with no record is known as MacroKit's and brought up to date")
check(BodyOf("Mark") == "/cast Hunter's Mark\n/say mine" and not ns.char.made.Mark, "a Mark the player wrote is left alone")
ns.char.renamed = { ["Call Pet"] = "Call Magnus" }
check(ns.IsOldBody("Pet", (Find("HUNTER", "Pet").body:gsub("Call Pet", "Call Magnus"))), "with Call Pet spelled as this character's Call Magnus, it is still known")
ns.char.renamed = {}
CLASS = "PALADIN"

-- 0.10.x shot the wand from caster macros; 0.10.2 took that out again (it
-- got in the way of the rotation). Macros from 0.10.x go back to plain
-- /startattack.
for _, macro in pairs({ Find("MAGE", "Fire Blast"), Find("PRIEST", "Mind Blast") }) do
    check(not Has(macro.body, "Shoot") and Has(macro.body, "/startattack [harm,nodead]"), macro.name .. " no longer touches the wand")
end
CLASS = "MAGE"
local fb = Find("MAGE", "Fire Blast")
CreateMacro("Fire Blast", 1, "#showtooltip Fire Blast\n/startattack [harm,nodead,noequipped:Wands]\n/cast [@mouseover,harm,nodead][] Fire Blast\n/cast [harm,nodead,equipped:Wands] !Shoot", true)
ns.char.made["Fire Blast"] = true
ns.UpgradeMacros()
check(BodyOf("Fire Blast") == fb.body, "a caster macro from 0.10.0 loses its wand lines")
CLASS = "PRIEST"
local mb = Find("PRIEST", "Mind Blast")
CreateMacro("Mind Blast", 1, "#showtooltip Mind Blast\n/startattack [harm,nodead,noequipped:Wands]\n/cast [@mouseover,harm,nodead][] Mind Blast", true)
ns.char.made["Mind Blast"] = true
ns.UpgradeMacros()
check(BodyOf("Mind Blast") == mb.body, "and one from 0.10.1 goes back to plain /startattack")
CLASS = "PALADIN"

-- Any later change reaches a macro still exactly as MacroKit last wrote it
-- (ns.char.written); one the player has changed since is left alone.
local seal = Find("PALADIN", "Seal")
CreateMacro("Seal", 1, "#showtooltip\n/cast Seal of Righteousness", true)   -- an older version's text
ns.char.made.Seal = true
ns.char.written.Seal = "#showtooltip\n/cast Seal of Righteousness"
local heal = Find("PALADIN", "Heal")
DeleteMacro(GetMacroIndexByName("Heal"))
CreateMacro("Heal", 1, "#showtooltip\n/cast Holy Light\n/say healing!", true)  -- the player edited it after MacroKit added it
ns.char.made.Heal = true
ns.char.written.Heal = "#showtooltip\n/cast Holy Light"
ns.UpgradeMacros()
check(BodyOf("Seal") == seal.body and ns.char.written.Seal == seal.body, "a macro still as MacroKit last wrote it gets this version's text")
check(BodyOf("Heal") == "#showtooltip\n/cast Holy Light\n/say healing!", "one the player edited since is left alone")
-- Adding a macro remembers its text.
ns.char.written.Exorcism = nil


-- 0.13.0: every class has a macro for its first attack from level 1, which
-- targets the nearest enemy when there is none.
for _, starter in ipairs({ { "SHAMAN", "Lightning Bolt" }, { "MAGE", "Fireball" }, { "MAGE", "Frostbolt" }, { "MAGE", "Missiles" },
        { "WARLOCK", "Shadow Bolt" }, { "DRUID", "Wrath" }, { "PRIEST", "Smite" }, { "HUNTER", "Shoot" } }) do
    local macro = Find(starter[1], starter[2])
    check(macro and Has(macro.body, "/targetenemy [noharm][dead]") and Has(macro.body, "/startattack [harm,nodead]"),
        starter[1] .. " " .. starter[2] .. ": picks the nearest enemy if there is none, and starts attacking")
end
check(Has(Find("WARLOCK", "Shadow Bolt").body, "/petattack") and Has(Find("HUNTER", "Shoot").body, "/petattack"), "warlocks and hunters send their pet in")
check(Find("PRIEST", "Big Heal").spells[1] == "Lesser Heal" and Has(Find("PRIEST", "Big Heal").body, "] Lesser Heal"), "a level 1 priest's heal macro uses Lesser Heal")

-- 0.21.2: the seal sequence only moves on in a fight.
check(Has(ret.body, "/castsequence [harm,nodead,combat] reset=combat Seal of the Crusader"), "Ret Rotation's seals wait for the fight, so running in never uses up the Crusader")

check(Has(ret.body, "Seal of the Crusader, Judgement, Seal of Righteousness"), "0.22.1: Judgement is the step after the Crusader, so Righteousness waits until the Crusader is judged")

-- 0.24.0: a Wand macro for the wand classes, its own button.
for _, class in ipairs({ "PRIEST", "MAGE", "WARLOCK" }) do
    local wand = Find(class, "Wand")
    check(wand and Has(wand.body, "#showtooltip Shoot") and Has(wand.body, "/targetenemy [noharm][dead]")
        and Has(wand.body, "/cast [harm,nodead] !Shoot"), class .. " gets the Wand macro")
end
check(Find("MAGE", "Wand").manual and Find("PRIEST", "Wand").manual and Find("WARLOCK", "Wand").manual,
    "offered from the window, not added by itself (Arcane, Discipline and Destruction have 18 already)")
check(Find("PALADIN", "Wand") == nil, "paladins don't")

-- 0.26.0: Charge Revenge, one step of the stance dance per press.
local dance = Find("WARRIOR", "Charge Revenge")
check(dance and dance.manual and #dance.name <= 16 and #dance.body <= 255, "Charge Revenge is offered, not added by itself")
local function Press(combat, stance)
    for clause in (dance.body:match("/cast ([^%c]+)%s*$") .. ";"):gmatch("%s*([^;]*);") do
        local when, spell = clause:match("^%[(.-)%]%s*(.+)$")
        local ok = true
        for word in (when or ""):gmatch("[^,]+") do
            if word == "combat" then ok = ok and combat
            elseif word:match("^nostance:%d$") then ok = ok and stance ~= tonumber(word:match("%d"))
            else error("unknown condition " .. word) end
        end
        if ok then return spell or clause end
    end
end
check(Press(false, 2) == "Battle Stance" and Press(false, 1) == "Charge", "before a fight: Battle Stance, then Charge")
check(Press(true, 1) == "Defensive Stance" and Press(true, 2) == "Revenge", "in it: Defensive Stance, then Revenge")
check(Press(true, 3) == "Defensive Stance" and Press(false, 3) == "Battle Stance", "from Berserker Stance too")
-- 0.27.0: Charge Rage, the same dance with Bloodrage in Defensive Stance.
local plain = dance.body:match("/cast ([^%c]+)%s*$")
dance = Find("WARRIOR", "Charge Rage")
check(dance and dance.manual and #dance.name <= 16 and #dance.body <= 255, "Charge Rage is offered, not added by itself")
check(dance.body:match("/cast ([^%c]+)%s*$") == plain, "the same stance dance as Charge Revenge")
check(dance.body:find("/cast [combat,stance:2] Bloodrage\n", 1, true), "Bloodrage only in a fight, in Defensive Stance")
-- 0.28.2: both Charge buttons show Revenge in a fight (a bare #showtooltip showed Bloodrage).
for _, name in ipairs({ "Charge Revenge", "Charge Rage" }) do
    local m = Find("WARRIOR", name)
    check(m.body:match("^#showtooltip %[combat%] Revenge; %[nostance:1%] Battle Stance; Charge\n") and #m.body <= 255, name .. " shows Revenge in a fight, Charge before it")
end
-- 0.28.1: Tank Fill is Sunder Armor for the gaps (an unlit Revenge uses up the press in Forever).
local fill = Find("WARRIOR", "Tank Fill")
check(fill and fill.manual and #fill.name <= 16 and #fill.body <= 255, "Tank Fill is offered, not added by itself")
check(Has(fill.body, "/startattack [harm,nodead]") and Has(fill.body, "/cast [nostance:2] Defensive Stance; Sunder Armor")
    and not Has(fill.body, "Revenge"), "Tank Fill: Sunder Armor in Defensive Stance, no Revenge line to block it")

-- OldBodies.lua knows every body this version gives, so the next version
-- can still tell them from the player's own (run tools/old_bodies.py after
-- changing a macro).
do
    local missing = {}
    for _, set in pairs(ns.SETS) do
        local lists = { set.shared or {} }
        for _, list in pairs(set.specs or {}) do lists[#lists + 1] = list end
        for _, list in ipairs(lists) do
            for _, macro in ipairs(list) do
                if not macro.extra and not macro.rotation and type(macro.body) == "string" and not ns.IsOldBody(macro.name, macro.body) then
                    missing[#missing + 1] = macro.name
                end
            end
        end
    end
    check(#missing == 0, "OldBodies.lua knows every macro body (run python tools/old_bodies.py): " .. table.concat(missing, ", "))
end
