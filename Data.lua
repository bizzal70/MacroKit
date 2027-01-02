local addonName, ns = ...

-- The macros MacroKit offers, by class (the game's class file name).
--
-- Each macro has:
--   name    up to 16 characters, the most the game allows
--   desc    one short line saying what it does, shown on its row
--   how     a few sentences on how it works, for the window's How it works
--           panel and the tooltip
--   spells  the spells it needs; it is only added once the character knows
--           all of them, which also catches a spell this client names
--           differently
--   body    the macro itself, at most 255 characters
--
-- A class has:
--   shared      macros for every spec
--   specs       macros for one spec only, by spec ID
--   order       the spec IDs in menu order
--   names       each spec's name
--   treeSpells  spells only one talent tree gives: knowing any of them
--               tells MacroKit which spec the character is. World of
--               Warcraft: Forever has classic-style talent trees (points from
--               level 10) and does not report a chosen specialization.
-- Shared plus any one spec stay within the 18 macros a character can hold.
--
-- Spell names are Forever's. The paladin's low-level ones were read from a
-- level 6 paladin's spellbook on 2026-11-07 (note "Judgement" with an e).
-- Everything else comes from Forever spellbook and talent sites built from
-- the live client, build 70862 (foreverchanges.pro, wowforevertalents.com,
-- talentsforever.com), checked against each other on 2026-11-07. Spec IDs
-- are MacroKit's own keys (borrowed from the main game); the talent trees'
-- order in `order` is the order the game lists them.

ns.SETS = {}

-- A macro: name, one-line description, how it works, spells, body.
local function M(name, desc, how, spells, body, icon)
    return { name = name, desc = desc, how = how, spells = spells, body = body, icon = icon }
end

-- A rotation macro built from a recipe (Core.lua, ns.RotationBody): written
-- with only the spells this character knows, for its spec, and written
-- again as it levels, trains or respecs (0.32.0).
local function Rot(name, desc, how, spells, recipe)
    return { name = name, desc = desc, how = how, spells = spells, rotation = recipe }
end

-- A macro only added when asked, from the window (never by itself).
local function Manual(macro)
    macro.manual = true
    return macro
end

-- Written without the spells not learned yet, and again as they're learned.
local function LearnedOnly(macro)
    macro.learnedOnly = true
    return macro
end

-- Its controller versions' own names (and text), instead of "<name> 2"
-- for the Shift choice and "<name> 3" for Ctrl.
local function Pad(macro, pad)
    macro.pad = pad
    return macro
end

-- A macro whose spells only say when it's offered (it casts none of them).
local function Gate(macro)
    macro.gate = true
    return macro
end

-- In Forever, Judgement does not use up the seal, so no macro re-seals.
ns.SETS.PALADIN = {
    shared = {
        -- Offered from level 1 (Seal of Righteousness only says when): until
        -- Holy Strike comes at level 6 it just picks a target and swings.
        { name = "Holy Strike", desc = "Starts attacking from level 1; Holy Strike too from level 6",
          how = "Your first attack button, from level 1. With no enemy targeted it targets the nearest one, then turns on your auto-attack, so one press starts a fight (handy on a controller). From level 6 it also uses Holy Strike in the same press (it needs a melee weapon and has a 10 second cooldown).",
          spells = { "Seal of Righteousness" }, gate = true, icon = "INV_Sword_04", body = [[
#showtooltip
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast Holy Strike]] },

        { name = "Judgement", desc = "Starts attacking and judges your mouseover or target",
          how = "Turns on your auto-attack and casts Judgement on the enemy under your mouse, else your target, in the same press, so you keep swinging while you judge. In Forever, Judgement doesn't use up your seal.",
          spells = { "Judgement" }, body = [[
#showtooltip Judgement
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Judgement]] },

        { name = "Seal", desc = "Seal of Righteousness; Shift for the Crusader",
          how = "Puts up Seal of Righteousness, which adds Holy damage to your swings. Hold Shift to put up Seal of the Crusader instead, for faster attacks. In Forever, Judgement no longer removes your seal, so you only recast it when it runs out.",
          spells = { "Seal of Righteousness", "Seal of the Crusader" }, body = [[
#showtooltip
/cast [mod:shift] Seal of the Crusader; Seal of Righteousness]] },

        { name = "Heal", desc = "Holy Light on a mouseover friend, target or you",
          how = "Casts Holy Light on the friend under your mouse. With no friend under the mouse it heals your target if it is friendly, otherwise you, so you never need to change target to heal.",
          spells = { "Holy Light" }, body = [[
#showtooltip Holy Light
/cast [@mouseover,help,nodead][help,nodead][@player] Holy Light]] },

        { name = "Quick Heal", desc = "Flash of Light on a mouseover friend, target or you",
          how = "Casts Flash of Light, the faster, smaller heal, on the friend under your mouse, else your friendly target, else you.",
          spells = { "Flash of Light" }, body = [[
#showtooltip Flash of Light
/cast [@mouseover,help,nodead][help,nodead][@player] Flash of Light]] },

        { name = "Might", desc = "Blessing of Might on a mouseover friend, target or you",
          how = "Casts Blessing of Might (more attack power, for 1 hour in Forever) on the friend under your mouse, else your friendly target, else you.",
          spells = { "Blessing of Might" }, body = [[
#showtooltip Blessing of Might
/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Might]] },

        { name = "Stun", desc = "Hammer of Justice on mouseover or target",
          how = "Casts Hammer of Justice on the enemy under your mouse, else your target. Handy for stunning a second enemy, or a caster, without losing your target.",
          spells = { "Hammer of Justice" }, body = [[
#showtooltip Hammer of Justice
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Hammer of Justice]] },

        { name = "Protect Ally", desc = "Blessing of Protection on a mouseover friend, target or you",
          how = "Casts Blessing of Protection on the friend under your mouse, else your friendly target, else you. It stops physical damage but gives Forbearance, so the same person cannot be protected again for a minute.",
          spells = { "Blessing of Protection" }, body = [[
#showtooltip Blessing of Protection
/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Protection]] },

        { name = "Freedom", desc = "Blessing of Freedom on a mouseover friend, target or you",
          how = "Casts Blessing of Freedom on the friend under your mouse, else your friendly target, else you, freeing them from slows and roots for 10 seconds.",
          spells = { "Blessing of Freedom" }, body = [[
#showtooltip Blessing of Freedom
/cast [@mouseover,help,nodead][help,nodead][@player] Blessing of Freedom]] },

        { name = "Lay on Hands", desc = "On a mouseover friend, target or you",
          how = "Heals the friend under your mouse, else your friendly target, else you, for your full health. It uses up all your mana; the cooldown is 20 minutes in Forever.",
          spells = { "Lay on Hands" }, body = [[
#showtooltip Lay on Hands
/cast [@mouseover,help,nodead][help,nodead][@player] Lay on Hands]] },

        -- Divine Shield once learned (level 34); Divine Protection until then.
        -- Both apply Forbearance, so only one ever goes off.
        { name = "Bubble", desc = "Divine Shield, or Divine Protection before you have it",
          how = "Uses Divine Shield if you have it; until you learn it at level 34, the first line does nothing and Divine Protection goes off instead. Both put Forbearance on you, so only one can ever fire.",
          spells = { "Divine Protection" }, body = [[
#showtooltip
/cast Divine Shield
/cast Divine Protection]] },

        -- Cleanse once learned (level 42); Purify until then.
        { name = "Dispel", desc = "Cleanse (or Purify) a mouseover friend, target or you",
          how = "Cleanses the friend under your mouse, else your friendly target, else you. Until you learn Cleanse at level 42, the first line does nothing and Purify is used instead (poison and disease only).",
          spells = { "Purify" }, body = [[
#showtooltip
/cast [@mouseover,help,nodead][help,nodead][@player] Cleanse
/cast [@mouseover,help,nodead][help,nodead][@player] Purify]] },

        { name = "Rez", desc = "Redemption on a dead mouseover friend or target",
          how = "Casts Redemption on a dead friend under your mouse, else on your target. It only works out of combat.",
          spells = { "Redemption" }, body = [[
#showtooltip Redemption
/cast [@mouseover,help,dead][] Redemption]] },

    },

    order = { 65, 66, 70 },
    names = { [65] = "Holy", [66] = "Protection", [70] = "Retribution" },

    -- Talent spells: active abilities only one tree grants.
    treeSpells = {
        [65] = { "Holy Shock", "Divine Favor", "Oath of Light", "Light's Vigil" },
        [66] = { "Templar's Bulwark", "Swift Judgement", "Holy Shield" },
        [70] = { "Seal of Command", "Repentance" },
    },

    specs = {
        -- Holy
        [65] = {
            { name = "Holy Shock", desc = "Heals a friend or hits a foe under the mouse",
          how = "Casts Holy Shock on whoever is under your mouse, friend or foe: it heals a friend or damages an enemy. With nothing under the mouse it uses your target.",
          spells = { "Holy Shock" }, body = [[
#showtooltip Holy Shock
/startattack [harm,nodead]
/cast [@mouseover,exists,nodead][] Holy Shock]] },

            { name = "Big Heal", desc = "Divine Favor, then a sure critical Holy Light",
          how = "Uses Divine Favor (no global cooldown) so your next heal is a sure critical, then casts Holy Light on the friend under your mouse, else your friendly target, else you. Save it for emergencies: Divine Favor has a 2 minute cooldown.",
          spells = { "Divine Favor", "Holy Light" }, body = [[
#showtooltip Divine Favor
/cast Divine Favor
/cast [@mouseover,help,nodead][help,nodead][@player] Holy Light]] },

            { name = "Oath", desc = "Oath of Light on a mouseover friend, target or you",
          how = "Casts Oath of Light on the friend under your mouse, else your friendly target, else you. It makes your heals on them stronger for an hour; only one person can be under your Oath at a time.",
          spells = { "Oath of Light" }, body = [[
#showtooltip Oath of Light
/cast [@mouseover,help,nodead][help,nodead][@player] Oath of Light]] },

            { name = "Vigil", desc = "Light's Vigil on a mouseover friend, target or you",
          how = "Casts Light's Vigil on the friend under your mouse, else your friendly target, else you. Your next Holy Shock on them then has no cooldown and also heals their party.",
          spells = { "Light's Vigil" }, body = [[
#showtooltip Light's Vigil
/cast [@mouseover,help,nodead][help,nodead][@player] Light's Vigil]] },
        { name = "Exorcism", desc = "Exorcism on mouseover or target (undead, demons)",
              how = "Casts Exorcism on the enemy under your mouse, else your target. It only works on undead and demons.",
              spells = { "Exorcism" }, body = [[
#showtooltip Exorcism
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Exorcism]] },
        },

        -- Protection
        [66] = {
            { name = "Tank Up", desc = "Seal of Fury; Shift for Righteous Fury",
          how = "Puts up Seal of Fury, the tanking seal: your hits do Holy damage and give you an absorb shield while you hold a shield. Hold Shift to cast Righteous Fury instead, which greatly raises your threat for 30 minutes.",
          spells = { "Seal of Fury", "Righteous Fury" }, body = [[
#showtooltip
/cast [mod:shift] Righteous Fury; Seal of Fury]] },

            -- With Seal of Fury up, Judgement taunts.
            { name = "Taunt", desc = "Judgement on mouseover or target; taunts with Seal of Fury",
          how = "Uses Judgement on the enemy under your mouse, else your target. While Seal of Fury is up, this Judgement also taunts the enemy to attack you for 3 seconds, so it doubles as your taunt.",
          spells = { "Judgement" }, body = [[
#showtooltip Judgement
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Judgement]] },

            -- The whole tanking rotation on one button (Method, ConquestCapped
            -- and Warcraft Tavern's Forever guides, 2026-12): keep Seal of
            -- Fury up, Holy Shield and Judgement on cooldown (Judgement is off
            -- the global cooldown and taunts with Fury), Holy Strike and
            -- Consecration between. The sequence goes round in about 20 to 25
            -- seconds, so the seal (30 seconds in Forever) is put up again
            -- before it runs out. A spell on cooldown holds the sequence there
            -- until it is ready; the other lines still go. Not reset=target:
            -- the press that picks a target would start the sequence again
            -- after its first step, so the seal went up twice (the author's
            -- Ret test, 2026-12-05).
            { name = "Prot Rotation", desc = "Your whole tanking rotation: keep pressing it",
          how = "Press it again and again through the fight. It targets the nearest enemy if you have none, starts attacking, uses Holy Shield and Judgement whenever they are ready (Judgement with Seal of Fury also taunts), and goes round Seal of Fury, Holy Strike and Consecration, putting the seal up again before its 30 seconds run out. It starts over after each fight, and only moves on once the fight has begun. Holy Shield joins in once you have it (a talent from level 30). Holy Shield and Seal of Fury's absorb need a shield.",
          spells = { "Seal of Fury", "Holy Strike", "Consecration", "Judgement" }, body = [[
#showtooltip
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/castsequence [harm,nodead,combat] reset=combat Seal of Fury, Holy Strike, Consecration, Holy Strike, Consecration
/cast [harm,nodead] Judgement
/cast [harm,nodead] Holy Shield]] },

            { name = "Bulwark", desc = "Templar's Bulwark: a big absorb shield on you",
          how = "Uses Templar's Bulwark: a shield on you that absorbs damage equal to your maximum health for 8 seconds. It gives Forbearance, like Divine Shield.",
          spells = { "Templar's Bulwark" }, body = [[
#showtooltip Templar's Bulwark
/cast Templar's Bulwark]] },
        { name = "Consecration", desc = "Consecration around you",
          how = "Uses Consecration (level 20): holy fire on the ground around you that burns every enemy in it, so you hold several at once. In Forever it does its full damage to about 4 enemies.",
          spells = { "Consecration" }, body = [[
#showtooltip Consecration
/startattack [harm,nodead]
/cast Consecration]] },
        },

        -- Retribution
        [70] = {
            -- The whole rotation on one button (wowforever.be and ConquestCapped's
            -- Forever guides, 2026-12): Seal of the Crusader, judged at once for
            -- Judgement of the Crusader, then the damage seal kept up, with
            -- Judgement and Holy Strike on cooldown. Judgement no longer uses up
            -- the seal in Forever. Three Holy Strikes (10 second cooldown) take
            -- the sequence round in about 25 seconds, so the seals go up again
            -- before their 30 seconds run out. Seal of Command (a Retribution
            -- talent from level 20) takes Righteousness's place once learned. Not reset=target:
            -- on a controller Forever picks the target in the same moment as
            -- the press (and again when an enemy dies), so the sequence went
            -- back to the start just after casting its first step and the
            -- Crusader went up twice (the author's rotation log, 2026-12-05).
            -- The button shows Judgement (and its cooldown): with a bare
            -- #showtooltip it showed whichever seal came next, which flipped
            -- about and never said when Judgement was ready (the author, 2026-12-05).
            -- The sequence only moves on in a fight ([combat]): presses while
            -- running in used up the Crusader before the fight began, and the
            -- fight then opened on Righteousness or Holy Strike, with no
            -- Crusader at all (the author's fights, 8 Dec 2026). reset=combat
            -- only resets as a fight ends, too late for those presses.
            -- Judgement is the sequence's second step (0.22.1): the Judgement
            -- line in the Crusader's own press reaches the game a moment before
            -- the seal is on you and is refused ("You can't do that yet"), so
            -- the next press used to put up Righteousness and judge that. The
            -- seal check found the Crusader unjudged in 5 of 5 fights (8 Dec
            -- 2026). As a step, the sequence waits on Judgement (cooldown
            -- included) before Righteousness, so the Crusader is always judged.
            { name = "Ret Rotation", desc = "Your whole Retribution rotation: keep pressing it",
          how = "Press it again and again through the fight. It targets the nearest enemy if you have none and starts attacking. First press: Seal of the Crusader; second press: Judgement on it, so the enemy takes more Holy damage (if Judgement is still cooling down from the last fight, it waits for it, so the Crusader is never skipped). Then it puts up Seal of Righteousness (Seal of Command once you learn it) and uses Holy Strike and Judgement whenever they are ready, putting both seals up again before their 30 seconds run out. It starts over after each fight, and only moves on once the fight has begun, so pressing it while you run in never uses up the Crusader early. The button shows Judgement, with its cooldown, so you can see when it is ready again. On several enemies at once it carries on round: the Crusader comes back, and is judged, every 25 seconds or so.",
          spells = { "Seal of the Crusader", "Seal of Righteousness", "Holy Strike", "Judgement" },
          upgrade = { { learned = "Seal of Command", from = "Seal of Righteousness", to = "Seal of Command" } },
          body = [[
#showtooltip Judgement
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/castsequence [harm,nodead,combat] reset=combat Seal of the Crusader, Judgement, Seal of Righteousness, Holy Strike, Holy Strike, Holy Strike
/cast [harm,nodead] Judgement]] },

            { name = "Command", desc = "Seal of Command; Shift for the Crusader",
          how = "Puts up Seal of Command, whose hits can deal extra Holy damage; its Judgement hits twice as hard on stunned enemies. Hold Shift for Seal of the Crusader instead.",
          spells = { "Seal of Command" }, body = [[
#showtooltip
/cast [mod:shift] Seal of the Crusader; Seal of Command]] },

            { name = "Repent", desc = "Repentance on a mouseover humanoid or target",
          how = "Casts Repentance on the enemy under your mouse, else your target, taking a humanoid out of the fight for up to 6 seconds. Any damage breaks it.",
          spells = { "Repentance" }, body = [[
#showtooltip Repentance
/cast [@mouseover,harm,nodead][] Repentance]] },

            { name = "Execute", desc = "Hammer of Wrath on mouseover or target, under 20%",
          how = "Casts Hammer of Wrath on the enemy under your mouse, else your target. It only works on enemies at 20% health or less, so use it to finish them off.",
          spells = { "Hammer of Wrath" }, body = [[
#showtooltip Hammer of Wrath
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Hammer of Wrath]] },
        { name = "Exorcism", desc = "Exorcism on mouseover or target (undead, demons)",
              how = "Casts Exorcism on the enemy under your mouse, else your target. It only works on undead and demons.",
              spells = { "Exorcism" }, body = [[
#showtooltip Exorcism
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Exorcism]] },
        },
    },
}

-- Priest: trees Discipline, Holy, Shadow (talent tabs in that order).
ns.SETS.PRIEST = {
    shared = {
        -- 0.32.0: the pull a priest's plan settled on (SecondOpinion, 26 Dec
        -- 2026: 15 of 15 fights SW: Pain, Mind Blast, then the wand, 0
        -- deaths). Smite stands in for the wand when none is equipped.
        Rot("Priest Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. It targets the nearest enemy if you have none. Then: Shadow Word: Pain, Mind Blast, and your wand to finish the enemy off, which saves mana (with no wand equipped, Smite instead). Pressing it while the wand shoots doesn't stop the wand; after a dozen presses it goes round again from Shadow Word: Pain. It starts over after each fight, and only uses the spells you've learned: MacroKit writes it again as you level, train or respec.",
          { "Smite" }, {
            head = { "/targetenemy [noharm][dead]" },
            opener = { "Shadow Word: Pain", "Mind Blast" },
            filler = "Smite", wand = true, cond = "harm",
          }),
        M("Shield", "Power Word: Shield on a mouseover friend, target or you",
          "Casts Power Word: Shield on the friend under your mouse, else your friendly target, else you. The target then gets Weakened Soul for 15 seconds, and in Forever the shield has a 4 second cooldown.",
          { "Power Word: Shield" }, [[
#showtooltip Power Word: Shield
/cast [@mouseover,help,nodead][help,nodead][@player] Power Word: Shield]]),
        M("Renew", "Renew on a mouseover friend, target or you",
          "Casts Renew, a heal over time, on the friend under your mouse, else your friendly target, else you.",
          { "Renew" }, [[
#showtooltip Renew
/cast [@mouseover,help,nodead][help,nodead][@player] Renew]]),
        M("Flash Heal", "Flash Heal on a mouseover friend, target or you",
          "Casts Flash Heal, the fast heal, on the friend under your mouse, else your friendly target, else you.",
          { "Flash Heal" }, [[
#showtooltip Flash Heal
/cast [@mouseover,help,nodead][help,nodead][@player] Flash Heal]]),
        M("Big Heal", "Your biggest heal: Greater Heal, Heal or Lesser Heal",
          "Casts your biggest heal on the friend under your mouse, else your friendly target, else you: Greater Heal once you learn it (level 40), Heal before that (level 16), and Lesser Heal from level 1. Lines for heals you do not have yet do nothing.",
          { "Lesser Heal" }, [[
#showtooltip
/cast [@mouseover,help,nodead][help,nodead][@player] Greater Heal
/cast [@mouseover,help,nodead][help,nodead][@player] Heal
/cast [@mouseover,help,nodead][help,nodead][@player] Lesser Heal]]),
        M("Fortitude", "Power Word: Fortitude; Shift for the group version",
          "Casts Power Word: Fortitude on the friend under your mouse, else your friendly target, else you; it lasts an hour in Forever. Hold Shift for Prayer of Fortitude on the whole group once you have it (level 48).",
          { "Power Word: Fortitude" }, [[
#showtooltip
/cast [mod:shift] Prayer of Fortitude; [@mouseover,help,nodead][help,nodead][@player] Power Word: Fortitude]]),
        M("Dispel", "Dispel Magic on whoever is under the mouse, else target, else you",
          "Casts Dispel Magic on whoever is under your mouse: it removes a harmful spell from a friend, or a helpful one from an enemy. With nothing under the mouse it uses your target, else you.",
          { "Dispel Magic" }, [[
#showtooltip Dispel Magic
/cast [@mouseover,exists,nodead][exists,nodead][@player] Dispel Magic]]),
        M("Cure", "Abolish Disease, or Cure Disease before you have it",
          "Removes disease from the friend under your mouse, else your friendly target, else you. Uses Abolish Disease once you have it (level 32), Cure Disease until then.",
          { "Cure Disease" }, [[
#showtooltip
/cast [@mouseover,help,nodead][help,nodead][@player] Abolish Disease
/cast [@mouseover,help,nodead][help,nodead][@player] Cure Disease]]),
        M("Smite", "Smite on mouseover or target",
          "Casts Smite, the priest's first damage spell, on the enemy under your mouse, else your target. It also starts your auto-attack. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Smite" }, [[
#showtooltip Smite
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Smite]]),
        Manual(M("Mind Blast", "Mind Blast on mouseover or target",
          "Casts Mind Blast, the priest's hardest-hitting shadow spell, on the enemy under your mouse, else your target. It has an 8 second cooldown. It also starts your auto-attack.",
          { "Mind Blast" }, [[
#showtooltip Mind Blast
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Mind Blast]])),
        -- SW: Pain and Mind Blast: offered, not added by itself since 0.32.0
        -- (Priest Rotation casts both, and Discipline has 18 already).
        Manual(M("SW: Pain", "Shadow Word: Pain on mouseover or target",
          "Casts Shadow Word: Pain on the enemy under your mouse, else your target, so you can put it on several enemies without changing target.",
          { "Shadow Word: Pain" }, [[
#showtooltip Shadow Word: Pain
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Shadow Word: Pain]])),
        M("SW: Death", "Shadow Word: Death on mouseover or target",
          "Casts Shadow Word: Death, new in Forever, on the enemy under your mouse, else your target. If the target survives you take damage equal to 30% of your health, so save it to finish enemies off.",
          { "Shadow Word: Death" }, [[
#showtooltip Shadow Word: Death
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Shadow Word: Death]]),
        M("Fear Ward", "Fear Ward on a mouseover friend, target or you",
          "Casts Fear Ward on the friend under your mouse, else your friendly target, else you. In Forever it is a racial priest spell: Dwarf, Human, Night Elf, Troll and Undead priests have it.",
          { "Fear Ward" }, [[
#showtooltip Fear Ward
/cast [@mouseover,help,nodead][help,nodead][@player] Fear Ward]]),
        M("Plague", "Devouring Plague on mouseover or target",
          "Casts Devouring Plague (level 20) on the enemy under your mouse, else your target: shadow damage over time that heals you, with a 24 second cooldown. In Forever Dwarf, Human, Night Elf, Troll and Undead priests have it.",
          { "Devouring Plague" }, [[
#showtooltip Devouring Plague
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Devouring Plague]]),
        M("Rez", "Resurrection on a dead mouseover friend or target",
          "Casts Resurrection on a dead friend under your mouse, else on your target. It only works out of combat.",
          { "Resurrection" }, [[
#showtooltip Resurrection
/cast [@mouseover,help,dead][] Resurrection]]),
        -- Your wand on its own button (0.24.0): the attack macros don't
        -- start it (0.10.2: starting Shoot cuts short a spell being cast).
        -- !Shoot so a second press doesn't stop it.
        -- Priests: offered, not added by itself (Discipline already has 18).
        Manual(M("Wand", "Shoot your wand at your target",
          "Starts shooting your wand at your target, and keeps shooting until you cast something else. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller). Pressing it again doesn't stop the wand. Use it to finish off enemies and to save mana between spells.",
          { "Shoot" }, [=[
#showtooltip Shoot
/targetenemy [noharm][dead]
/cast [harm,nodead] !Shoot]=])),
    },
    order = { 256, 257, 258 },
    names = { [256] = "Discipline", [257] = "Holy", [258] = "Shadow" },
    treeSpells = {
        [256] = { "Penance", "Power Infusion" },
        [257] = { "Prayer of Mending" },
        [258] = { "Shadowform", "Silence", "Vampiric Embrace" },
    },
    specs = {
        [256] = {
            M("Penance", "Penance on whoever is under the mouse",
              "Channels Penance, new in Forever, on whoever is under your mouse: it heals a friend or damages an enemy, at once and then every second for 2 seconds. With nothing under the mouse it uses your target.",
              { "Penance" }, [[
#showtooltip Penance
/startattack [harm,nodead]
/cast [@mouseover,exists,nodead][] Penance]]),
            M("Power Infusion", "Power Infusion on a mouseover friend, target or you",
              "Casts Power Infusion on the friend under your mouse, else your friendly target, else you: 20% more spell damage and healing for 15 seconds.",
              { "Power Infusion" }, [[
#showtooltip Power Infusion
/cast [@mouseover,help,nodead][help,nodead][@player] Power Infusion]]),
            M("Focus Heal", "Inner Focus, then a free Flash Heal",
              "Uses Inner Focus, which makes your next spell free and more likely to be critical, then casts Flash Heal on the friend under your mouse, else your friendly target, else you. Inner Focus has a 3 minute cooldown.",
              { "Inner Focus", "Flash Heal" }, [[
#showtooltip Inner Focus
/cast Inner Focus
/cast [@mouseover,help,nodead][help,nodead][@player] Flash Heal]]),
            M("Holy Fire", "Holy Fire on mouseover or target",
              "Casts Holy Fire on the enemy under your mouse, else your target: a big holy hit that also burns over time. It also starts your auto-attack.",
              { "Holy Fire" }, [[
#showtooltip Holy Fire
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Holy Fire]]),
        },
        [257] = {
            M("Mending", "Prayer of Mending on a mouseover friend, target or you",
              "Casts Prayer of Mending, new in Forever (a Holy talent from level 40), on the friend under your mouse, else your friendly target, else you. It heals them the next time they take damage, then jumps to another party member within 20 yards, up to 5 times.",
              { "Prayer of Mending" }, [[
#showtooltip Prayer of Mending
/cast [@mouseover,help,nodead][help,nodead][@player] Prayer of Mending]]),
            M("Group Heal", "Prayer of Healing on a mouseover friend's party",
              "Casts Prayer of Healing on the friend under your mouse, else your friendly target, else you. In Forever it heals that person's party (within 40 yards of them), so you can heal another group in a raid.",
              { "Prayer of Healing" }, [[
#showtooltip Prayer of Healing
/cast [@mouseover,help,nodead][help,nodead][@player] Prayer of Healing]]),
            M("Holy Fire", "Holy Fire on mouseover or target",
              "Casts Holy Fire on the enemy under your mouse, else your target: a big holy hit that also burns over time. It also starts your auto-attack.",
              { "Holy Fire" }, [[
#showtooltip Holy Fire
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Holy Fire]]),
        },
        [258] = {
            M("Shadowform", "Shadowform, without turning it off",
              "Enters Shadowform. The ! stops a second press from leaving it, so you can press it freely. In Shadowform you cannot cast healing spells.",
              { "Shadowform" }, [[
#showtooltip Shadowform
/cast !Shadowform]]),
            M("Silence", "Silence on mouseover or target",
              "Casts Silence on the enemy under your mouse, else your target, to stop a caster. 45 second cooldown.",
              { "Silence" }, [[
#showtooltip Silence
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Silence]]),
            M("Vamp Embrace", "Vampiric Embrace on mouseover or target",
              "Casts Vampiric Embrace on the enemy under your mouse, else your target; your Shadow damage to it heals your party.",
              { "Vampiric Embrace" }, [[
#showtooltip Vampiric Embrace
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Vampiric Embrace]]),
            M("Mind Flay", "Mind Flay on mouseover or target",
              "Channels Mind Flay on the enemy under your mouse, else your target. It also slows them.",
              { "Mind Flay" }, [[
#showtooltip Mind Flay
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Mind Flay]]),
        },
    },
}

-- Shaman: trees Elemental, Enhancement, Restoration.
-- What Shaman Rotation was from 0.32.4 to 0.37.0, to know its text again.
local SHAMAN_BEFORE = {
    head = { "/targetenemy [noharm][dead]", "/startattack [harm,nodead]" },
    opener = { "Flame Shock", "Stormstrike" }, tooltip = { "Lightning Bolt" },
    filler = "Lightning Bolt", repeats = 2, finish = "Earth Shock", tail = 2,
}
-- The same for 0.38.0.
local SHAMAN_038 = {
    head = { "/targetenemy [noharm][dead]", "/startattack [harm,nodead]" },
    opener = { "Lightning Bolt", "Flame Shock", "Stormstrike", "Earth Shock", "Earth Shock",
        "Stormstrike", "Earth Shock", "Earth Shock", "Stormstrike", "Earth Shock", "Earth Shock" },
    cond = false,
}
local SHAMAN_CASTER = {
    head = { "/targetenemy [noharm][dead]", "/startattack [harm,nodead]" },
    opener = { "Flame Shock" }, cond = false,
    filler = "Lightning Bolt", repeats = 2, finish = "Earth Shock", tail = 2,
}
ns.SETS.SHAMAN = {
    shared = {
        Rot("Shaman Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. It targets the nearest enemy if you have none and starts attacking. One Lightning Bolt pulls the enemy to you. Then you fight with your weapon and the button uses Earth Shock every time it's ready, and puts up Lightning Shield while you wait for the second one. Stormstrike joins in once you know it, and Flame Shock goes first from level 18: before that, Earth Shock does more in a normal fight. The button shows the spell that comes next, with its cooldown. All of those are instant, so you can move, nothing interrupts them, and your weapon never stops swinging. Elemental and Restoration keep casting Lightning Bolt between the shocks. It starts over after each fight, and only uses the spells you've learned: MacroKit writes it again as you level, train or respec.",
          { "Lightning Bolt" }, {
            -- 0.38.0: Lightning Bolt only pulls; then the weapon and the
            -- shocks. Before, four Bolts stood between two Earth Shocks. In
            -- a shaman's 97 saved fights (levels 5 to 10, to 30 Dec 2026)
            -- Earth Shock, the hardest hitter, then came every 13 to 16
            -- seconds instead of 6, the weapon did nothing while a Bolt was
            -- cast (0 damage in the fight with the most casting), each Bolt
            -- took up to 4 seconds with an enemy hitting, and moving failed
            -- the cast. A step that is cooling down just waits: pressing on
            -- does no harm, and nothing stands after the sequence.
            head = { "/targetenemy [noharm][dead]", "/startattack [harm,nodead]" },
            -- One Bolt: the second ended 3 to 4 seconds into the fight, with
            -- the enemy already hitting (31 Dec 2026).
            -- 0.39.0: Flame Shock only from level 18. Rank 1 does 25 and 28
            -- more over 12 seconds; Earth Shock did 36 to 41 at once, they
            -- share a cooldown, and a fight ended about 7 seconds after the
            -- first shock (52 saved fights, 31 Dec 2026), so it gained
            -- nothing, and loses from 14 on (Earth Shock rank 3: 65 to 69).
            -- Rank 2, at 18: 51 and 48 more.
            -- Lightning Shield goes in the wait after the first shock: in 22
            -- of 57 fights it did nothing, and those did 14.1 damage a
            -- second against 15.6 with a hit or two of it.
            opener = { "Lightning Bolt", { "Flame Shock", "Earth Shock", level = 18 }, "Stormstrike", "Lightning Shield",
                "Earth Shock", "Earth Shock", "Stormstrike", "Earth Shock", "Earth Shock", "Stormstrike", "Earth Shock" },
            -- The button shows the next spell and its cooldown. That needs a
            -- sequence without conditions: with [harm,nodead] it was a red
            -- question mark whenever there was no target, so 0.32.9 pinned
            -- Lightning Bolt's icon, which then never showed when Earth Shock
            -- was ready. Without an enemy near, a press only says so.
            cond = false,
            -- Casters by talent: one round with the shocks two Bolts apart
            -- (they share a cooldown).
            was = { SHAMAN_BEFORE, SHAMAN_038 },
            bySpec = { [262] = SHAMAN_CASTER, [264] = SHAMAN_CASTER },
          }),
        M("Lightning Bolt", "Lightning Bolt on mouseover or target",
          "Casts Lightning Bolt, the shaman's first attack spell, on the enemy under your mouse, else your target. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Lightning Bolt" }, [[
#showtooltip Lightning Bolt
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Lightning Bolt]]),
        M("Heal", "Healing Wave on a mouseover friend, target or you",
          "Casts Healing Wave on the friend under your mouse, else your friendly target, else you.",
          { "Healing Wave" }, [[
#showtooltip Healing Wave
/cast [@mouseover,help,nodead][help,nodead][@player] Healing Wave]]),
        M("Quick Heal", "Lesser Healing Wave on a mouseover friend, target or you",
          "Casts Lesser Healing Wave, the fast heal, on the friend under your mouse, else your friendly target, else you.",
          { "Lesser Healing Wave" }, [[
#showtooltip Lesser Healing Wave
/cast [@mouseover,help,nodead][help,nodead][@player] Lesser Healing Wave]]),
        M("Chain Heal", "Chain Heal on a mouseover friend, target or you",
          "Casts Chain Heal on the friend under your mouse, else your friendly target, else you; it jumps to injured people nearby.",
          { "Chain Heal" }, [[
#showtooltip Chain Heal
/cast [@mouseover,help,nodead][help,nodead][@player] Chain Heal]]),
        M("Interrupt", "Earth Shock on mouseover or target",
          "Casts Earth Shock on the enemy under your mouse, else your target. It interrupts spellcasting, so it is your interrupt.",
          { "Earth Shock" }, [[
#showtooltip Earth Shock
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Earth Shock]]),
        -- Offered, not added by itself since 0.32.0 (Shaman Rotation casts
        -- it, and Elemental has 18 already).
        Manual(M("Flame Shock", "Flame Shock on mouseover or target",
          "Casts Flame Shock on the enemy under your mouse, else your target, so you can put it on several enemies.",
          { "Flame Shock" }, [[
#showtooltip Flame Shock
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Flame Shock]])),
        M("Frost Shock", "Frost Shock on mouseover or target",
          "Casts Frost Shock on the enemy under your mouse, else your target, slowing them.",
          { "Frost Shock" }, [[
#showtooltip Frost Shock
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Frost Shock]]),
        M("Purge", "Purge on mouseover or target",
          "Casts Purge on the enemy under your mouse, else your target, removing helpful magic from them.",
          { "Purge" }, [[
#showtooltip Purge
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Purge]]),
        M("Cure", "Cure Poison; Shift for Cure Disease",
          "Cures poison on the friend under your mouse, else your friendly target, else you. Hold Shift to cure disease instead.",
          { "Cure Poison" }, [[
#showtooltip
/cast [mod:shift,@mouseover,help,nodead][mod:shift,help,nodead][mod:shift,@player] Cure Disease; [@mouseover,help,nodead][help,nodead][@player] Cure Poison]]),
        M("Totems", "Drop your totem set; Shift and Ctrl for sets 2 and 3",
          "Uses Call of the Elements, new in Forever, to drop the totems you set on the Totem Bar. Hold Shift for Call of the Ancestors (your second set, level 30) or Ctrl for Call of the Spirits (third set, level 40).",
          { "Call of the Elements" }, [[
#showtooltip
/cast [mod:ctrl] Call of the Spirits; [mod:shift] Call of the Ancestors; Call of the Elements]]),
        M("Recall", "Totemic Recall; Shift to bring totems to you",
          "Uses Totemic Recall to remove your totems and get some of their mana back. Hold Shift for Totemic Call instead, which moves your totems to where you stand.",
          { "Totemic Recall" }, [[
#showtooltip
/cast [mod:shift] Totemic Call; Totemic Recall]]),
        M("Shield", "Lightning Shield; Shift for Water Shield",
          "Puts up Lightning Shield. Hold Shift for Water Shield instead, if you have it (a Restoration talent). Only one shield can be up at a time.",
          { "Lightning Shield" }, [[
#showtooltip
/cast [mod:shift] Water Shield; Lightning Shield]]),
        M("Ghost Wolf", "Ghost Wolf, without turning it off",
          "Turns you into a Ghost Wolf. The ! stops a second press from turning you back, so you can press it freely.",
          { "Ghost Wolf" }, [[
#showtooltip Ghost Wolf
/cast !Ghost Wolf]]),
        M("Rez", "Ancestral Spirit on a dead mouseover friend or target",
          "Casts Ancestral Spirit on a dead friend under your mouse, else on your target. It only works out of combat.",
          { "Ancestral Spirit" }, [[
#showtooltip Ancestral Spirit
/cast [@mouseover,help,dead][] Ancestral Spirit]]),
        M("Fire Nova", "Fire Nova",
          "Uses Fire Nova (level 12): your Fire totem bursts, hitting every enemy near it. Drop a Fire totem first.",
          { "Fire Nova" }, [[
#showtooltip Fire Nova
/cast Fire Nova]]),
    },
    order = { 262, 263, 264 },
    names = { [262] = "Elemental", [263] = "Enhancement", [264] = "Restoration" },
    treeSpells = {
        [262] = { "Lightning Mastery" },
        [263] = { "Stormstrike", "Rage of the Farseer" },
        [264] = { "Riptide", "Nature's Swiftness", "Mana Tide Totem", "Water Shield" },
    },
    specs = {
        [262] = {
            M("Mastery Bolt", "Lightning Mastery, then Lightning Bolt",
              "Uses Lightning Mastery (a Forever talent that takes Elemental Mastery's place: faster Lightning Bolts and no Chain Lightning cooldown for 15 seconds), then casts Lightning Bolt on the enemy under your mouse, else your target. 2 minute cooldown.",
              { "Lightning Mastery", "Lightning Bolt" }, [[
#showtooltip Lightning Mastery
/startattack [harm,nodead]
/cast Lightning Mastery
/cast [@mouseover,harm,nodead][] Lightning Bolt]]),
            M("Chain Lightning", "Chain Lightning on mouseover or target",
              "Casts Chain Lightning on the enemy under your mouse, else your target; it jumps to two more enemies.",
              { "Chain Lightning" }, [[
#showtooltip Chain Lightning
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Chain Lightning]]),
            M("Earthbind", "Earthbind Totem",
          "Drops Earthbind Totem: enemies near it are slowed, and with the Earthbound talent they are held in place for a moment.",
          { "Earthbind Totem" }, [[
#showtooltip Earthbind Totem
/cast Earthbind Totem]]),
        },
        [263] = {
            M("Stormstrike", "Starts attacking and uses Stormstrike",
              "Turns on your auto-attack and uses Stormstrike, which also makes your next Lightning Bolt, Chain Lightning or Earth Shock on the target hit harder. Short cooldown.",
              { "Stormstrike" }, [[
#showtooltip Stormstrike
/startattack
/cast Stormstrike]]),
            M("Farseer", "Rage of the Farseer and attack",
              "Uses Rage of the Farseer, new in Forever: 30% faster attacks for 25 seconds, 3 minute cooldown. It also starts your auto-attack.",
              { "Rage of the Farseer" }, [[
#showtooltip Rage of the Farseer
/cast Rage of the Farseer
/startattack]]),
        },
        [264] = {
            M("Riptide", "Riptide on a mouseover friend, target or you",
              "Casts Riptide, new in Forever, on the friend under your mouse, else your friendly target, else you: an instant-cast heal over time for 15 seconds (8 second cooldown), and your Chain Heals on them heal 50% more while it lasts.",
              { "Riptide" }, [[
#showtooltip Riptide
/cast [@mouseover,help,nodead][help,nodead][@player] Riptide]]),
            M("Swift Heal", "Nature's Swiftness, then an instant Healing Wave",
              "Uses Nature's Swiftness so your next nature spell is instant, then casts Healing Wave on the friend under your mouse, else your friendly target, else you. Your emergency heal; 3 minute cooldown.",
              { "Nature's Swiftness", "Healing Wave" }, [[
#showtooltip Nature's Swiftness
/cast Nature's Swiftness
/cast [@mouseover,help,nodead][help,nodead][@player] Healing Wave]]),
            M("Mana Tide", "Mana Tide Totem",
          "Drops Mana Tide Totem: you and your party get mana back while it stands. Use it in a long fight when mana runs low.",
          { "Mana Tide Totem" }, [[
#showtooltip Mana Tide Totem
/cast Mana Tide Totem]]),
        },
    },
}

-- Druid: trees Balance, Feral Combat, Restoration.
ns.SETS.DRUID = {
    shared = {
        M("Wrath", "Wrath on mouseover or target",
          "Casts Wrath, the druid's first attack spell, on the enemy under your mouse, else your target. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Wrath" }, [[
#showtooltip Wrath
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Wrath]]),
        M("Heal", "Healing Touch on a mouseover friend, target or you",
          "Casts Healing Touch on the friend under your mouse, else your friendly target, else you.",
          { "Healing Touch" }, [[
#showtooltip Healing Touch
/cast [@mouseover,help,nodead][help,nodead][@player] Healing Touch]]),
        M("Rejuv", "Rejuvenation on a mouseover friend, target or you",
          "Casts Rejuvenation, a heal over time, on the friend under your mouse, else your friendly target, else you.",
          { "Rejuvenation" }, [[
#showtooltip Rejuvenation
/cast [@mouseover,help,nodead][help,nodead][@player] Rejuvenation]]),
        M("Regrowth", "Regrowth on a mouseover friend, target or you",
          "Casts Regrowth on the friend under your mouse, else your friendly target, else you.",
          { "Regrowth" }, [[
#showtooltip Regrowth
/cast [@mouseover,help,nodead][help,nodead][@player] Regrowth]]),
        M("Mark", "Mark of the Wild; Shift for Gift of the Wild",
          "Casts Mark of the Wild on the friend under your mouse, else your friendly target, else you; it lasts an hour in Forever. Hold Shift for Gift of the Wild on the whole group once you have it (level 50).",
          { "Mark of the Wild" }, [[
#showtooltip
/cast [mod:shift] Gift of the Wild; [@mouseover,help,nodead][help,nodead][@player] Mark of the Wild]]),
        M("Thorns", "Thorns on a mouseover friend, target or you",
          "Casts Thorns on the friend under your mouse, else your friendly target, else you.",
          { "Thorns" }, [[
#showtooltip Thorns
/cast [@mouseover,help,nodead][help,nodead][@player] Thorns]]),
        M("Decurse", "Remove Curse on a mouseover friend, target or you",
          "Casts Remove Curse on the friend under your mouse, else your friendly target, else you.",
          { "Remove Curse" }, [[
#showtooltip Remove Curse
/cast [@mouseover,help,nodead][help,nodead][@player] Remove Curse]]),
        M("Cure Poison", "Abolish Poison, or Cure Poison before you have it",
          "Removes poison from the friend under your mouse, else your friendly target, else you. Uses Abolish Poison once you have it (level 26), Cure Poison until then.",
          { "Cure Poison" }, [[
#showtooltip
/cast [@mouseover,help,nodead][help,nodead][@player] Abolish Poison
/cast [@mouseover,help,nodead][help,nodead][@player] Cure Poison]]),
        M("Innervate", "Innervate on a mouseover friend, target or you",
          "Casts Innervate on the friend under your mouse, else your friendly target, else you, restoring mana quickly. 6 minute cooldown.",
          { "Innervate" }, [[
#showtooltip Innervate
/cast [@mouseover,help,nodead][help,nodead][@player] Innervate]]),
        M("Battle Rez", "Rebirth on a dead mouseover friend or target",
          "Casts Rebirth on a dead friend under your mouse, else on your target. It works in combat, needs a seed reagent, and casting it takes you out of your form.",
          { "Rebirth" }, [[
#showtooltip Rebirth
/cast [@mouseover,help,dead][] Rebirth]]),
        M("Rez", "Revive on a dead mouseover friend or target",
          "Casts Revive, new in Forever, on a dead friend under your mouse, else on your target. Out of combat only, but it needs no reagent.",
          { "Revive" }, [[
#showtooltip Revive
/cast [@mouseover,help,dead][] Revive]]),
        M("Roots", "Entangling Roots on mouseover or target",
          "Casts Entangling Roots on the enemy under your mouse, else your target, holding them in place.",
          { "Entangling Roots" }, [[
#showtooltip Entangling Roots
/cast [@mouseover,harm,nodead][] Entangling Roots]]),
        M("Hibernate", "Hibernate on mouseover or target",
          "Casts Hibernate on the beast or dragonkin under your mouse, else your target.",
          { "Hibernate" }, [[
#showtooltip Hibernate
/cast [@mouseover,harm,nodead][] Hibernate]]),
        M("Faerie Fire", "Faerie Fire on mouseover or target, in any form",
          "Casts Faerie Fire on the enemy under your mouse, else your target. In Forever it also works in Cat and Bear form; the old Faerie Fire (Feral) is gone.",
          { "Faerie Fire" }, [[
#showtooltip Faerie Fire
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Faerie Fire]]),
        M("Moonfire", "Moonfire on mouseover or target",
          "Casts Moonfire on the enemy under your mouse, else your target, so you can put it on several enemies.",
          { "Moonfire" }, [[
#showtooltip Moonfire
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Moonfire]]),
    },
    order = { 102, 103, 105 },
    names = { [102] = "Balance", [103] = "Feral Combat", [105] = "Restoration" },
    treeSpells = {
        [102] = { "Moonkin Form", "Insect Swarm" },
        [103] = { "Primal Bite", "Shifting Power", "Lacerate", "Feral Charge" },
        [105] = { "Wild Growth", "Swiftmend", "Nature's Swiftness" },
    },
    specs = {
        [102] = {
            M("Moonkin", "Moonkin Form, without leaving it",
              "Enters Moonkin Form. The ! stops a second press from leaving it. You can cast your non-healing spells in Moonkin Form.",
              { "Moonkin Form" }, [[
#showtooltip Moonkin Form
/cast !Moonkin Form]]),
            M("Insect Swarm", "Insect Swarm on mouseover or target",
              "Casts Insect Swarm (a Balance talent in Forever) on the enemy under your mouse, else your target.",
              { "Insect Swarm" }, [[
#showtooltip Insect Swarm
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Insect Swarm]]),
            M("Hurricane", "Hurricane where you aim",
          "Casts Hurricane (level 40) on the spot you aim at, hitting and slowing every enemy there while you channel. In Forever it has no cooldown.",
          { "Hurricane" }, [[
#showtooltip Hurricane
/cast [@cursor] Hurricane]]),
        },
        [103] = {
            M("Feral Charge", "Feral Charge on mouseover or target",
              "Uses Feral Charge on the enemy under your mouse, else your target. Bear form only: it charges them, roots them and interrupts their spell for 4 seconds.",
              { "Feral Charge" }, [[
#showtooltip Feral Charge
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Feral Charge]]),
            M("Lacerate", "Starts attacking and uses Lacerate",
              "Turns on your auto-attack and uses Lacerate, new in Forever: a stacking bleed with high threat, for bear form.",
              { "Lacerate" }, [[
#showtooltip Lacerate
/startattack
/cast Lacerate]]),
            M("Primal Bite", "Starts attacking and uses Primal Bite",
              "Turns on your auto-attack and uses Primal Bite, new in Forever (level 40, takes Mangle's place): a high-threat bite in bear form with a 6 second cooldown.",
              { "Primal Bite" }, [[
#showtooltip Primal Bite
/startattack
/cast Primal Bite]]),
        },
        [105] = {
            M("Swiftmend", "Swiftmend on a mouseover friend, target or you",
              "Casts Swiftmend on the friend under your mouse, else your friendly target, else you. It needs your Rejuvenation or Regrowth on them, which it uses up.",
              { "Swiftmend" }, [[
#showtooltip Swiftmend
/cast [@mouseover,help,nodead][help,nodead][@player] Swiftmend]]),
            M("Wild Growth", "Wild Growth on a mouseover friend, target or you",
              "Casts Wild Growth, new in Forever, on the friend under your mouse, else your friendly target, else you: a heal over time on their party. 6 second cooldown.",
              { "Wild Growth" }, [[
#showtooltip Wild Growth
/cast [@mouseover,help,nodead][help,nodead][@player] Wild Growth]]),
            M("Swift Heal", "Nature's Swiftness, then an instant Healing Touch",
              "Uses Nature's Swiftness so your next nature spell is instant, then casts Healing Touch on the friend under your mouse, else your friendly target, else you. Your emergency heal; 3 minute cooldown.",
              { "Nature's Swiftness", "Healing Touch" }, [[
#showtooltip Nature's Swiftness
/cast Nature's Swiftness
/cast [@mouseover,help,nodead][help,nodead][@player] Healing Touch]]),
        },
    },
}

-- Warrior: trees Arms, Fury, Protection. Stances: 1 Battle, 2 Defensive, 3 Berserker.
ns.SETS.WARRIOR = {
    shared = {
        Rot("Warrior Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. Before a pull it takes Battle Stance and Charges the nearest enemy. Then it goes round Rend and two Heroic Strikes, one spell a press, with Mortal Strike or Bloodthirst whenever it's ready (Overpower and Victory Rush stay on their own buttons: they only light up now and then). Protection: once the fight starts it takes Defensive Stance and goes round Shield Block, Revenge (the block lights it up; you need a shield) and Sunder Armor, with Shield Slam from level 40 and Bloodrage while there's room. The button shows the spell it will use next. It only uses the spells you've learned: MacroKit writes it again as you level, train or respec.",
          { "Heroic Strike" }, {
            -- 0.32.3: in Forever a /cast that fails with an error (Revenge
            -- cooling down or not lit up, Overpower without a dodge) stops
            -- the rest of the macro: a warrior's 0.32.2 macro, with Bloodrage
            -- and Revenge in front, never cast Sunder Armor or Thunder Clap
            -- (26 Dec 2026). So each press tries one spell of a sequence,
            -- like Ret Rotation, and the others come after it.
            -- Battle Stance only before a pull, so a Fury warrior isn't
            -- pulled out of Berserker Stance mid-fight.
            head = { "/targetenemy [noharm][dead]", "/startattack [harm]",
                "/cast [nocombat,nostance:1] Battle Stance; [nocombat] Charge" },
            -- Rend, then Heroic Strike on the next swings (off the global
            -- cooldown, so the lines after it still get their turn).
            opener = { "Rend" }, filler = "Heroic Strike", repeats = 2, cond = "harm",
            -- Only one line after the sequence: it runs when a Heroic Strike
            -- (off the global cooldown) was queued, and a line that fails
            -- stops the ones after it, so Overpower and Victory Rush there
            -- would almost never go off (review, 26 Dec 2026).
            after = { "/cast Mortal Strike; Bloodthirst" },
            bySpec = { [73] = {
                -- Battle Stance and Charge to pull, Defensive Stance once in
                -- the fight (stances are off the global cooldown in Forever),
                -- then Shield Block so a block lights up Revenge, Revenge,
                -- Shield Slam (40) and Sunder Armor. Thunder Clap stays on
                -- its own button for groups.
                head = { "/targetenemy [noharm][dead]", "/startattack [harm]",
                    "/cast [nocombat,nostance:1] Battle Stance; [nocombat] Charge; [nostance:2] Defensive Stance" },
                opener = { "Shield Block", "Revenge", "Shield Slam" }, filler = "Sunder Armor", repeats = 1,
                cond = "combat,harm",
                after = { "/cast [combat] Bloodrage" },
            } },
          }),
        M("Charge", "Charge; Intercept in Berserker Stance",
          "Charges your target in Battle Stance, or uses Intercept in Berserker Stance (level 30). In any other stance it switches you to Battle Stance first, so a second press charges. Charge cannot be used once you are in combat.",
          { "Charge", "Battle Stance" }, [[
#showtooltip
/startattack [harm,nodead]
/cast [stance:1] Charge; [stance:3] Intercept; Battle Stance]]),
        -- Rend: offered, not added by itself since 0.32.0 (Warrior Rotation
        -- uses it). Victory Rush added by itself again since 0.32.4: the
        -- rotation no longer has room for it.
        M("Victory Rush", "Victory Rush after a kill",
          "Uses Victory Rush, new in Forever: after you kill an enemy worth experience you have 20 seconds to use it for damage and a 10% heal. It needs no stance and no Rage.",
          { "Victory Rush" }, [[
#showtooltip Victory Rush
/startattack [harm,nodead]
/cast Victory Rush]]),
        M("Strike", "Heroic Strike; Shift for Cleave",
          "Your first attack button, from level 1: with no enemy targeted it targets the nearest one, starts your auto-attack and queues Heroic Strike on your next swing. Hold Shift for Cleave instead (level 20), which hits two enemies.",
          { "Heroic Strike" }, [[
#showtooltip
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [mod:shift] Cleave; Heroic Strike]]),
        Manual(M("Rend", "Rend on mouseover or target",
          "Uses Rend, a bleed, on the enemy under your mouse, else your target. Battle or Defensive Stance.",
          { "Rend" }, [[
#showtooltip Rend
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Rend]])),
        M("Hamstring", "Hamstring on mouseover or target",
          "Uses Hamstring on the enemy under your mouse, else your target, slowing them. Battle or Berserker Stance.",
          { "Hamstring" }, [[
#showtooltip Hamstring
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Hamstring]]),
        M("Interrupt", "Pummel in Berserker Stance, else Shield Bash",
          "Interrupts the enemy under your mouse, else your target: Pummel in Berserker Stance (level 38), Shield Bash in Battle or Defensive Stance (needs a shield).",
          { "Shield Bash" }, [[
#showtooltip
/startattack [harm,nodead]
/cast [stance:3,@mouseover,harm,nodead][stance:3] Pummel; [@mouseover,harm,nodead][] Shield Bash]]),
        M("Overpower", "Overpower, switching to Battle Stance if needed",
          "Uses Overpower after your target dodges. Outside Battle Stance it switches you to Battle Stance first (Tactical Mastery keeps some Rage); press again to strike.",
          { "Overpower", "Battle Stance" }, [[
#showtooltip Overpower
/startattack [harm,nodead]
/cast [nostance:1] Battle Stance; Overpower]]),
        M("Execute", "Execute on a target under 20% health",
          "Uses Execute, which only works on enemies at 20% health or less, in Battle or Berserker Stance.",
          { "Execute" }, [[
#showtooltip Execute
/startattack [harm,nodead]
/cast Execute]]),
        M("Taunt", "Taunt, switching to Defensive Stance if needed",
          "Taunts the enemy under your mouse, else your target. Outside Defensive Stance it switches you to Defensive Stance first; press again to taunt.",
          { "Taunt", "Defensive Stance" }, [[
#showtooltip Taunt
/startattack [harm,nodead]
/cast [nostance:2] Defensive Stance; [@mouseover,harm,nodead][] Taunt]]),
        M("Shout", "Battle Shout; Shift for Demoralizing Shout",
          "Uses Battle Shout on your party. Hold Shift for Demoralizing Shout instead (level 14), which weakens nearby enemies.",
          { "Battle Shout" }, [[
#showtooltip
/cast [mod:shift] Demoralizing Shout; Battle Shout]]),
        M("Berserker Rage", "Berserker Rage",
          "Uses Berserker Rage (level 30, Berserker Stance): you can't be feared for a while and gain rage. Press it when a fear is coming or to get rage fast.",
          { "Berserker Rage" }, [[
#showtooltip Berserker Rage
/cast Berserker Rage]]),
        M("Bloodrage", "Bloodrage for Rage, then Charge if you can",
          "Uses Bloodrage (level 10) for Rage, paid with a little health. It costs no global cooldown, so in Battle Stance the same press also Charges your target if the fight hasn't started.",
          { "Bloodrage" }, [[
#showtooltip Bloodrage
/cast Bloodrage
/cast [stance:1,harm,nodead] Charge]]),
    },
    order = { 71, 72, 73 },
    names = { [71] = "Arms", [72] = "Fury", [73] = "Protection" },
    treeSpells = {
        [71] = { "Mortal Strike", "Sweeping Strikes", "Spearing Strike" },
        [72] = { "Bloodthirst", "Death Wish", "Reckless Swings", "Piercing Howl" },
        [73] = { "Shield Slam", "Concussion Blow", "Last Stand" },
    },
    specs = {
        [71] = {
            M("Mortal Strike", "Starts attacking and uses Mortal Strike",
              "Turns on your auto-attack and uses Mortal Strike, which also cuts healing on the target by 50%.",
              { "Mortal Strike" }, [[
#showtooltip Mortal Strike
/startattack
/cast Mortal Strike]]),
            M("Sweeping", "Sweeping Strikes",
              "Uses Sweeping Strikes: your next 5 melee attacks also hit a nearby enemy. It needs Battle Stance: the first press switches you there if you are not in it.",
              { "Sweeping Strikes" }, [[
#showtooltip Sweeping Strikes
/cast [nostance:1] Battle Stance; Sweeping Strikes]]),
            M("Spearing", "Spearing Strike on mouseover or target",
              "Uses Spearing Strike, new in Forever, on the enemy under your mouse, else your target. It hits harder against giants, dragonkin and riders, and knocks riders off their mounts. It gives you 15 Rage (15 second cooldown). It needs Battle Stance: the first press switches you there if you are not in it.",
              { "Spearing Strike" }, [[
#showtooltip Spearing Strike
/startattack [harm,nodead]
/cast [nostance:1] Battle Stance; [@mouseover,harm,nodead][] Spearing Strike]]),
            M("Slam", "Slam, starting the attack",
          "Starts your auto-attack and uses Slam, a heavy strike. In Forever, Improved Slam no longer resets your swing, so it fits between swings.",
          { "Slam" }, [[
#showtooltip Slam
/startattack [harm,nodead]
/cast Slam]]),
        },
        [72] = {
            M("Bloodthirst", "Starts attacking and uses Bloodthirst",
              "Turns on your auto-attack and uses Bloodthirst. In Forever it no longer heals; it gives you 10% move speed for 10 seconds.",
              { "Bloodthirst" }, [[
#showtooltip Bloodthirst
/startattack
/cast Bloodthirst]]),
            M("Death Wish", "Death Wish",
              "Uses Death Wish: more physical damage and immunity to fear for 30 seconds, but you take a little more damage.",
              { "Death Wish" }, [[
#showtooltip Death Wish
/cast Death Wish]]),
            M("Whirlwind", "Whirlwind, switching to Berserker Stance if needed",
              "Uses Whirlwind, which in Forever swings both weapons at up to 4 enemies. Outside Berserker Stance it switches you to Berserker Stance first; press again to spin.",
              { "Whirlwind", "Berserker Stance" }, [[
#showtooltip Whirlwind
/startattack [harm,nodead]
/cast [nostance:3] Berserker Stance; Whirlwind]]),
            M("Recklessness", "Recklessness and attack",
          "Uses Recklessness (level 50) for big hits for a short time, and starts your auto-attack. It needs Berserker Stance: the first press switches you there if you are not in it, the next uses it.",
          { "Recklessness" }, [[
#showtooltip Recklessness
/startattack [harm,nodead]
/cast [nostance:3] Berserker Stance; Recklessness]]),
        },
        [73] = {
            M("Shield Slam", "Starts attacking and uses Shield Slam",
              "Turns on your auto-attack and uses Shield Slam (needs a shield), which can also strip a magic effect from the target.",
              { "Shield Slam" }, [[
#showtooltip Shield Slam
/startattack
/cast Shield Slam]]),
            M("Revenge", "Revenge, switching to Defensive Stance if needed",
              "Uses Revenge after you block, dodge or parry. Outside Defensive Stance it switches you to Defensive Stance first.",
              { "Revenge", "Defensive Stance" }, [[
#showtooltip Revenge
/startattack [harm,nodead]
/cast [nostance:2] Defensive Stance; Revenge]]),
            -- Only when asked: it does the work of Charge and Revenge, which
            -- many will want apart.
            Manual(M("Charge Revenge", "Charge in, then Defensive Stance and Revenge",
              "One button for the whole stance dance; each press does the next step. Before a fight: Battle Stance, then Charge. In the fight: Defensive Stance, then Revenge after you block, dodge or parry. Switch as soon as you arrive: you keep only 10 Rage when you change stance. It never charges or leaves Defensive Stance during a fight. Use it in place of the Charge macro.",
              { "Charge", "Revenge", "Battle Stance", "Defensive Stance" }, [[
#showtooltip [combat] Revenge; [nostance:1] Battle Stance; Charge
/startattack [harm,nodead]
/cast [combat,nostance:2] Defensive Stance; [combat] Revenge; [nostance:1] Battle Stance; Charge]])),
            -- Bloodrage only once in Defensive Stance: a change of stance
            -- would throw the Rage away. The icon names its spells: a bare
            -- #showtooltip showed Bloodrage all fight, never Revenge.
            Manual(M("Charge Rage", "Charge Revenge, with Bloodrage for Rage",
              "The Charge Revenge button with Bloodrage added. Before a fight: Battle Stance, then Charge. In the fight: Defensive Stance, then Revenge after you block, dodge or parry, with Bloodrage each time it's ready. Bloodrage costs a little health, so stop pressing when you're low. Use it in place of Charge Revenge.",
              { "Charge", "Revenge", "Bloodrage", "Battle Stance", "Defensive Stance" }, [[
#showtooltip [combat] Revenge; [nostance:1] Battle Stance; Charge
/startattack [harm,nodead]
/cast [combat,stance:2] Bloodrage
/cast [combat,nostance:2] Defensive Stance; [combat] Revenge; [nostance:1] Battle Stance; Charge]])),
            -- The filler for the gaps between Revenges. In Forever an unlit
            -- Revenge uses up the press ("You can't do that yet"), so a
            -- macro can't fall through from Revenge to Sunder Armor
            -- (0.28.0 tried; Sunder never went off). Two buttons instead.
            Manual(M("Tank Fill", "Sunder Armor for the gaps, in Defensive Stance",
              "The button for the gaps in a fight: it keeps your auto-attack on and uses Sunder Armor, which builds threat and lowers the enemy's armor. Outside Defensive Stance it switches you there first. Press Revenge (or Charge Rage) when it lights up after you block, dodge or parry, and Tank Fill the rest of the time.",
              { "Sunder Armor", "Defensive Stance" }, [[
#showtooltip Sunder Armor
/startattack [harm,nodead]
/cast [nostance:2] Defensive Stance; Sunder Armor]])),
            M("Shield Block", "Shield Block, switching to Defensive Stance if needed",
              "Uses Shield Block: in Forever it blocks your next 2 hits within 7 seconds. Outside Defensive Stance it switches you to Defensive Stance first.",
              { "Shield Block", "Defensive Stance" }, [[
#showtooltip Shield Block
/cast [nostance:2] Defensive Stance; Shield Block]]),
            M("Last Stand", "Last Stand",
              "Uses Last Stand: 30% more maximum health for 20 seconds. In Forever its cooldown is 3 minutes.",
              { "Last Stand" }, [[
#showtooltip Last Stand
/cast Last Stand]]),
            -- Offered only since 0.32.7: Tank Group does all it does.
            Manual(M("Thunder Clap", "Thunder Clap",
          "Uses Thunder Clap: hits and slows every enemy near you, so they all stay on you. In Forever it works in Defensive Stance too.",
          { "Thunder Clap" }, [[
#showtooltip Thunder Clap
/startattack [harm,nodead]
/cast Thunder Clap]])),
            -- 0.32.7: for two or more enemies, next to Warrior Rotation.
            -- Forever (Wowhead, 26 Dec 2026): Thunder Clap 20 rage, 6 s
            -- cooldown, up to 4 enemies, slows their attacks 20% for 10 s;
            -- Demoralizing Shout 10 rage, no cooldown, -49 attack power for
            -- 45 s. One sequence: the Thunder Clap steps wait out its
            -- cooldown, so the Shout comes back about every 36 s, before
            -- it wears off, not on every press.
            M("Tank Group", "Thunder Clap and Demoralizing Shout for groups",
              "For two or more enemies: press it a few times at the start of a pull, then go back to Warrior Rotation. It uses Thunder Clap (hits up to 4 enemies near you and slows their attacks), then Demoralizing Shout (they all hit softer for 45 seconds), then Thunder Clap each time it's ready, and the Shout again before it wears off. It starts over after each fight.",
              { "Thunder Clap", "Demoralizing Shout" }, [[
#showtooltip
/startattack [harm,nodead]
/castsequence reset=combat Thunder Clap, Demoralizing Shout, Thunder Clap, Thunder Clap, Thunder Clap, Thunder Clap, Thunder Clap]]),
            M("Sunder", "Sunder Armor on mouseover or target",
              "Starts attacking and uses Sunder Armor (level 10) on the enemy under your mouse, else your target: it lowers their armor and builds a lot of threat, so it is a tank's main button for holding an enemy.",
              { "Sunder Armor" }, [[
#showtooltip Sunder Armor
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Sunder Armor]]),
        },
    },
}

-- Rogue Rotation before 0.39.1, to know one the game puts back.
local ROGUE_039 = {
    head = { "/targetenemy [noharm][dead]", "/startattack [nostealth,harm,nodead]", "/cast [stealth,harm,nodead] Cheap Shot" },
    filler = { "Hemorrhage", "Sinister Strike" }, repeats = 4, finish = "Eviscerate",
    cond = "nostealth,harm,nodead",
}

-- Rogue: trees Assassination, Combat, Subtlety.
ns.SETS.ROGUE = {
    shared = {
        Rot("Rogue Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. With no enemy targeted, the first press picks the nearest one. From Stealth it opens with Cheap Shot (Sinister Strike until you learn it); then three Sinister Strikes (Hemorrhage instead once your talents give it) build combo points and Eviscerate spends them. It starts over on each new enemy, and only uses the spells you've learned: MacroKit writes it again as you level, train or respec.",
          { "Sinister Strike" }, {
            -- /targetenemy goes last (after): in front, the press that picks
            -- an enemy also strikes, and the new target then starts the
            -- sequence over before that strike is counted (Forever's
            -- CastSequenceManager.lua). 8 of 14 Eviscerates came after four
            -- strikes instead of three that way (21 fights, 1 Jan 2027).
            head = { "/startattack [nostealth,harm,nodead]", "/cast [stealth] Cheap Shot" },
            after = { "/targetenemy [noharm][dead]" },
            -- Not Ghostly Strike (a long cooldown: the round would wait on
            -- it) or Mutilate (two daggers, two combo points a press).
            -- Three, not four (60 saved fights at levels 1 to 6, 31 Dec 2026):
            -- a fight lasted 11 seconds, 7 of 60 got to a fourth, and
            -- Eviscerate did 26 after three against 11 for one more strike.
            filler = { "Hemorrhage", "Sinister Strike" }, repeats = 3, finish = "Eviscerate",
            -- No harm here: without a target the button was a red question
            -- mark.
            cond = "nostealth",
            -- Before Cheap Shot (and so nothing for Stealth) the sequence
            -- itself opens: with nostealth it did nothing there.
            condBefore = { "Cheap Shot", false },
            -- Forever keeps combo points on the enemy they were built on
            -- (Blizzard_UnitFrame/Camelot/TargetBoundComboPointBar.lua). With
            -- reset=combat alone a second enemy in the same fight got the
            -- step the first one left off at, often Eviscerate without a
            -- point, and the macro stuck there (31 Dec 2026).
            reset = "target/combat",
            was = { ROGUE_039 },
          }),
        -- Offered, not added by itself since 0.32.0 (Rogue Rotation opens and
        -- strikes, and Subtlety has 18 already).
        LearnedOnly(Manual(M("Opener", "Ambush from stealth, else Sinister Strike",
          "Your first attack button, from level 1: with no enemy targeted it targets the nearest one. Uses Ambush while you are in stealth (level 18, from behind, with a dagger), otherwise Sinister Strike, so one button opens and then keeps building combo points. Until you learn Ambush it uses Sinister Strike from stealth too; MacroKit adds Ambush when you learn it.",
          { "Sinister Strike" }, [[
#showtooltip
/targetenemy [noharm][dead]
/startattack [nostealth,harm,nodead]
/cast [stealth] Ambush; Sinister Strike]]))),
        M("Stun", "Cheap Shot from stealth, else Kidney Shot",
          "Uses Cheap Shot while you are in stealth, otherwise Kidney Shot (a finisher, level 30).",
          { "Cheap Shot" }, [[
#showtooltip
/startattack [nostealth,harm,nodead]
/cast [stealth] Cheap Shot; Kidney Shot]]),
        M("Interrupt", "Kick on mouseover or target",
          "Uses Kick on the enemy under your mouse, else your target, to interrupt a spell.",
          { "Kick" }, [[
#showtooltip Kick
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Kick]]),
        M("Stealth", "Stealth, without leaving it",
          "Enters stealth. The ! stops a second press from taking you out of it.",
          { "Stealth" }, [[
#showtooltip Stealth
/cast !Stealth]]),
        Pad(M("Sap", "Sap on mouseover or target; Shift to Pick Pocket",
          "Saps the humanoid under your mouse, else your target. In Forever Sap no longer takes you out of stealth, so hold Shift and press again to Pick Pocket them while they are out.",
          { "Sap" }, [[
#showtooltip
/cast [mod:shift,@mouseover,harm,nodead][mod:shift] Pick Pocket; [@mouseover,harm,nodead][] Sap]]), {
            shift = { name = "Pick Pocket", desc = "Pick Pocket on mouseover or target",
                how = "Picks the pocket of the enemy under your mouse, else your target, while you are in stealth. For a controller, which can't hold Shift for Sap's other choice in Forever." } }),
        Pad(M("Finisher", "Eviscerate; Shift for Slice and Dice",
          "Spends your combo points on Eviscerate. Hold Shift for Slice and Dice instead (level 10).",
          { "Eviscerate" }, [[
#showtooltip
/startattack [harm,nodead]
/cast [mod:shift] Slice and Dice; Eviscerate]]), {
            shift = { name = "Slice and Dice", desc = "Combo points for faster attacks",
                how = "Spends your combo points on Slice and Dice: 30% faster attacks, for 15 seconds with three points. Rogue Rotation saves the same points for Eviscerate, so after this one it has to build them again. Worth it in a long fight." } }),
        M("Shank", "Starts attacking and uses Shank",
          "Turns on your auto-attack and uses Shank, new in Forever (level 24): a cheap off-hand stab that gives you Energy back and cannot miss. It needs an off-hand weapon. 10 second cooldown.",
          { "Shank" }, [[
#showtooltip Shank
/startattack
/cast Shank]]),
        M("Blind", "Blind on mouseover or target",
          "Uses Blind on the enemy under your mouse, else your target. Needs Blinding Powder.",
          { "Blind" }, [[
#showtooltip Blind
/cast [@mouseover,harm,nodead][] Blind]]),
        M("Evasion", "Evasion",
          "Uses Evasion: you dodge most attacks for a few seconds. Your answer when a fight turns on you (level 8).",
          { "Evasion" }, [[
#showtooltip Evasion
/cast Evasion]]),
        M("Vanish", "Vanish, back into stealth",
          "Uses Vanish (level 22): you drop out of the fight into stealth, so you can escape or open again with Ambush or Cheap Shot.",
          { "Vanish" }, [[
#showtooltip Vanish
/cast Vanish]]),
        M("Sprint", "Sprint",
          "Uses Sprint (level 10) to run much faster for a few seconds: to catch a runner or get away.",
          { "Sprint" }, [[
#showtooltip Sprint
/cast Sprint]]),
        M("Gouge", "Gouge on mouseover or target",
          "Uses Gouge on the enemy under your mouse, else your target: it can't act for 4 seconds unless it takes damage, so you can bandage, step behind it or get away. It has to be facing you.",
          { "Gouge" }, [[
#showtooltip Gouge
/cast [@mouseover,harm,nodead][] Gouge]]),
        M("Bleed", "Garrote from stealth, else Rupture",
          "Uses Garrote while you are in stealth (level 14, from behind), otherwise Rupture (level 20), the finisher that makes the target bleed over time. Subtlety's talents make both stronger.",
          { "Garrote" }, [[
#showtooltip
/startattack [nostealth,harm,nodead]
/cast [stealth] Garrote; Rupture]]),
        M("Feint", "Feint",
          "Uses Feint (level 16) to lower the threat you have built, so in a group the enemy stays on your tank.",
          { "Feint" }, [[
#showtooltip Feint
/cast Feint]]),
    },
    order = { 259, 260, 261 },
    names = { [259] = "Assassination", [260] = "Combat", [261] = "Subtlety" },
    treeSpells = {
        [259] = { "Mutilate", "Cold Blood" },
        [260] = { "Adrenaline Rush", "Blade Flurry", "Riposte" },
        [261] = { "Death Mark", "Ghostly Strike", "Hemorrhage", "Preparation", "Premeditation" },
    },
    specs = {
        [259] = {
            M("Mutilate", "Starts attacking and uses Mutilate",
              "Turns on your auto-attack and uses Mutilate, new in Forever: a strike with both daggers for 2 combo points, harder on poisoned targets.",
              { "Mutilate" }, [[
#showtooltip Mutilate
/startattack
/cast Mutilate]]),
            M("Cold Eviscerate", "Cold Blood, then Eviscerate",
              "Uses Cold Blood (no global cooldown) so your next finisher is a sure critical, then Eviscerate.",
              { "Cold Blood", "Eviscerate" }, [[
#showtooltip Cold Blood
/startattack [harm,nodead]
/cast Cold Blood
/cast Eviscerate]]),
        },
        [260] = {
            M("Burst", "Blade Flurry and Adrenaline Rush together",
              "Uses Blade Flurry (faster attacks that also hit a second enemy) and Adrenaline Rush (once you have it, double Energy regeneration) in one press.",
              { "Blade Flurry" }, [[
#showtooltip Blade Flurry
/cast Blade Flurry
/cast Adrenaline Rush]]),
            M("Riposte", "Riposte after a parry",
              "Uses Riposte, which becomes usable after you parry: a heavy hit that also disarms the target.",
              { "Riposte" }, [[
#showtooltip Riposte
/startattack [harm,nodead]
/cast Riposte]]),
        },
        [261] = {
            M("Hemorrhage", "Starts attacking and uses Hemorrhage",
              "Turns on your auto-attack and uses Hemorrhage, which also makes your Rupture and Garrote on the target hit harder for 15 seconds.",
              { "Hemorrhage" }, [[
#showtooltip Hemorrhage
/startattack
/cast Hemorrhage]]),
            M("Ghostly Strike", "Starts attacking and uses Ghostly Strike",
              "Turns on your auto-attack and uses Ghostly Strike: damage, more dodge, and your next Ambush or Garrote within 7 seconds works out of stealth.",
              { "Ghostly Strike" }, [[
#showtooltip Ghostly Strike
/startattack
/cast Ghostly Strike]]),
            M("Premeditation", "Premeditation for 2 combo points",
              "Uses Premeditation for 2 combo points on your target. In Forever it no longer needs stealth.",
              { "Premeditation" }, [[
#showtooltip Premeditation
/cast Premeditation]]),
            M("Death Mark", "Death Mark on mouseover or target",
              "Uses Death Mark, new in Forever, on the enemy under your mouse, else your target: a finisher that stores part of your damage and releases it after 6 seconds.",
              { "Death Mark" }, [[
#showtooltip Death Mark
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Death Mark]]),
        },
    },
}

-- 0.40.0: the window lists them by when you press them, not by where they
-- stand (a level 10 rogue had ten macros in one flat list, three of them
-- doing what the rotation does).
ns.SETS.ROGUE.groups = {
    { title = "Every fight", "Rogue Rotation" },
    { title = "Before a fight", "Stealth", "Opener", "Sap", "Pick Pocket" },
    { title = "When in trouble", "Gouge", "Evasion", "Interrupt", "Stun", "Sprint", "Blind", "Vanish", "Feint" },
    { title = "More damage", "Riposte", "Burst", "Mutilate", "Cold Eviscerate", "Ghostly Strike", "Premeditation", "Death Mark", "Shank", "Bleed" },
}
-- Macros you can do without. Never added by themselves or by Add all.
--   cast   only while a rotation macro you have (or can add) casts this;
--          that is then the reason, unless `why` gives another
--   by     the same for the macro of this name instead of a rotation
--   till   only until this spell is learned
--   why    the reason (short: it stands on the row)
ns.SETS.ROGUE.extras = {
    ["Opener"] = { cast = "Sinister Strike", till = "Ambush" },
    ["Finisher"] = { cast = "Eviscerate" },
    ["Slice and Dice"] = { cast = "Eviscerate", why = "Uses the rotation's combo points" },
    ["Hemorrhage"] = { cast = "Hemorrhage" },
    ["Missing Buff"] = { why = "Rogues only have tracking for it" },
}

-- Hunter: trees Beast Mastery, Marksmanship, Survival.
ns.SETS.HUNTER = {
    shared = {
        -- 0.31.0: the whole levelling rotation on one button, for a
        -- controller. Each press sends the pet in; Auto Shot only starts once
        -- the fight has begun ([combat]), so the pet gets there first (pet
        -- first raised a hunter's damage by 31%, SecondOpinion, 25 Dec 2026).
        -- The sequence marks, stings, then uses Arcane Shot whenever it's
        -- ready; a step that's cooling down just waits, and Raptor Strike
        -- lands when an enemy reaches you (at range it's harmlessly out of
        -- range). The end of a fight starts it over. 0.31.1: not a new
        -- target too: the first press picks the target itself (/targetenemy),
        -- and that change reset the sequence right after its Hunter's Mark,
        -- so the second press marked again (the author, 26 Dec 2026).
        -- Mark, Sting and Arcane Shot are only added when asked since this
        -- one does all three (and the 18 slots stay free for the rest).
        M("Hunter Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. It targets the nearest enemy if you have none and sends your pet in. Then: Hunter's Mark, Serpent Sting, and Arcane Shot whenever it is ready, with Auto Shot firing in between once the fight has begun (so your pet gets there first). When an enemy reaches you it uses Raptor Strike. It starts over after each fight.",
          { "Hunter's Mark", "Serpent Sting", "Arcane Shot" }, [[
#showtooltip
/targetenemy [noharm][dead]
/petattack [harm,nodead]
/startattack [harm,nodead,combat]
/castsequence [harm,nodead] reset=combat Hunter's Mark, Serpent Sting, Arcane Shot, Arcane Shot, Arcane Shot
/cast [harm,nodead] Raptor Strike]]),
        M("Shoot", "Auto Shot and your pet on your target",
          "Starts Auto Shot on your target and sends your pet in. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller)."
          .. " Your other shots keep Auto Shot going too.",
          { "Auto Shot" }, [=[
#showtooltip Auto Shot
/targetenemy [noharm][dead]
/petattack [harm,nodead]
/startattack [harm,nodead]]=]),
        Manual(M("Mark", "Hunter's Mark on mouseover or target",
          "Puts Hunter's Mark on the enemy under your mouse, else your target.",
          { "Hunter's Mark" }, [[
#showtooltip Hunter's Mark
/cast [@mouseover,harm,nodead][] Hunter's Mark]])),
        Manual(M("Sting", "Serpent Sting; Shift for Scorpid Sting",
          "Uses Serpent Sting on the enemy under your mouse, else your target. Hold Shift for Scorpid Sting instead (level 22).",
          { "Serpent Sting" }, [[
#showtooltip
/startattack [harm,nodead]
/cast [mod:shift,@mouseover,harm,nodead][mod:shift] Scorpid Sting; [@mouseover,harm,nodead][] Serpent Sting]])),
        Manual(M("Arcane Shot", "Arcane Shot on mouseover or target",
          "Uses Arcane Shot on the enemy under your mouse, else your target. In Forever it shares a 6 second cooldown with Summon Hawk.",
          { "Arcane Shot" }, [[
#showtooltip Arcane Shot
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Arcane Shot]])),
        M("Aimed Shot", "Aimed Shot on mouseover or target",
          "Uses Aimed Shot, trained by every hunter in Forever (level 20), on the enemy under your mouse, else your target. It shares a 6 second cooldown with Multi-Shot, and your Auto Shot keeps firing while you cast it.",
          { "Aimed Shot" }, [[
#showtooltip Aimed Shot
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Aimed Shot]]),
        M("Multi-Shot", "Multi-Shot on mouseover or target",
          "Uses Multi-Shot on the enemy under your mouse, else your target, hitting enemies around it.",
          { "Multi-Shot" }, [[
#showtooltip Multi-Shot
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Multi-Shot]]),
        M("Concussive", "Concussive Shot on mouseover or target",
          "Uses Concussive Shot on the enemy under your mouse, else your target, slowing them.",
          { "Concussive Shot" }, [[
#showtooltip Concussive Shot
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Concussive Shot]]),
        M("Pet", "Calls, revives, heals or feeds your pet",
          "One button for your pet: calls it if it is not out, revives it if it is dead, otherwise heals it with Mend Pet. When your pet is not happy, MacroKit switches the macro to Feed Pet with the best food in your bags (hold Shift to Mend Pet instead), and back once it is happy. A food your pet refuses is remembered and skipped.",
          { "Call Pet" }, [[
#showtooltip
/cast [nopet] Call Pet; [@pet,dead] Revive Pet; Mend Pet]]),
        -- Its own icon (the pet bar's Attack paw): when the pet is out the
        -- macro casts nothing, so #showtooltip has no spell to show.
        -- One button both ways: while the pet has a live enemy targeted it
        -- comes back, otherwise it goes in. The game answers pet orders on a
        -- later frame, so both lines see the pet as it was before the press.
        Pad(M("Pet Attack", "Press to send your pet in, again to call it back",
          "Press it to send your pet at the enemy under your mouse, else your target, else the nearest enemy (it targets it for you), without you pulling or shooting. Press it again while your pet is fighting to call it back to you. If your pet isn't out, the first press calls it."
          .. " Hold Shift to call it back, or Ctrl to make it stay. To move your pet to a new enemy straight away, use Shoot.",
          { "Call Pet" }, [[
#showtooltip
/petfollow [mod:shift][@pettarget,harm,nodead]
/petstay [mod:ctrl]
/stopmacro [mod][@pettarget,harm,nodead]
/cast [nopet] Call Pet
/target [@mouseover,harm,nodead]
/targetenemy [noharm][dead]
/petattack]], "Ability_GhoulFrenzy"), {
            shift = { name = "Pet Back", desc = "Calls your pet back to you",
                how = "Calls your pet back to your side. For a controller, which can't hold Shift for Pet Attack in Forever.",
                body = "#showtooltip\n/petfollow" },
            ctrl = { name = "Pet Stay", desc = "Tells your pet to stay where it is",
                how = "Tells your pet to stay where it stands. For a controller, which can't hold Ctrl for Pet Attack in Forever.",
                body = "#showtooltip\n/petstay" } }),
        Pad(M("Trap", "Freezing Trap; Shift for Frost, Ctrl for Explosive",
          "Places Freezing Trap. Hold Shift for Frost Trap or Ctrl for Explosive Trap. In Forever traps can be placed in combat and all share one 30 second cooldown.",
          { "Freezing Trap" }, [[
#showtooltip
/cast [mod:ctrl] Explosive Trap; [mod:shift] Frost Trap; Freezing Trap]]), {
            shift = { name = "Frost Trap", desc = "Places Frost Trap" },
            ctrl = { name = "Explosive Trap", desc = "Places Explosive Trap" } }),
        -- Mongoose Bite (level 16) is only usable for a moment after you
        -- dodge, so it rides along: when it can't be used, the press is
        -- Raptor Strike's alone (foreverchanges.pro, 2026-12-05).
        -- 0.30.0: one button at any distance, with the pet sent in (it took
        -- in 0.29.0's Shot or Stab, which only copied it).
        Pad(M("Melee", "Shoots at range, Raptor Strike up close; Shift for Wing Clip",
          "One button for any distance: with no enemy targeted it targets the nearest one, sends your pet in, and starts attacking, which is Auto Shot at range and your melee swing up close. When an enemy reaches you it uses Raptor Strike (from level 1); at range the game says Raptor Strike is out of range, which is harmless. From level 16 it also uses Mongoose Bite whenever it lights up, which is just after you dodge. Hold Shift for Wing Clip instead (level 12) to slow them so you can step away. All three need a melee weapon.",
          { "Raptor Strike" }, [[
#showtooltip
/targetenemy [noharm][dead]
/petattack [harm,nodead]
/startattack [harm,nodead]
/cast [mod:shift] Wing Clip; Raptor Strike
/cast [nomod,harm,nodead] Mongoose Bite]]), {
            shift = { name = "Wing Clip", desc = "Wing Clip to slow an enemy next to you" } }),
        Pad(M("Aspect", "Hawk; Shift for Cheetah, Ctrl for Monkey",
          "Uses Aspect of the Hawk. Hold Shift for Aspect of the Cheetah (level 20) or Ctrl for Aspect of the Monkey.",
          { "Aspect of the Hawk" }, [[
#showtooltip
/cast [mod:ctrl] Aspect of the Monkey; [mod:shift] Aspect of the Cheetah; Aspect of the Hawk]]), {
            shift = { name = "Cheetah", desc = "Aspect of the Cheetah, to run faster" },
            ctrl = { name = "Monkey", desc = "Aspect of the Monkey, to dodge more" } }),
        M("Lacerate", "Lacerate on mouseover or target",
          "Uses Lacerate on the enemy under your mouse, else your target: a bleed new for hunters in Forever, trained at level 30, that does its damage over 21 seconds. It needs a melee weapon and melee range.",
          { "Lacerate" }, [[
#showtooltip Lacerate
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Lacerate]]),
        M("Feign Death", "Feign Death",
          "Uses Feign Death (level 30): you drop as if dead and enemies stop attacking you. Stand up to carry on; in Forever, staying down for 6 minutes kills you for real.",
          { "Feign Death" }, [[
#showtooltip Feign Death
/cast Feign Death]]),
        M("Disengage", "Disengage",
          "Uses Disengage (level 20) to get some distance from an enemy in melee, so you can shoot again. It needs a melee weapon, and in Forever it turns off your auto-attack: use Shoot afterwards to start Auto Shot.",
          { "Disengage" }, [[
#showtooltip Disengage
/cast Disengage]]),
    },
    order = { 253, 254, 255 },
    names = { [253] = "Beast Mastery", [254] = "Marksmanship", [255] = "Survival" },
    treeSpells = {
        [253] = { "Bestial Wrath", "Intimidation", "Summon Hawk" },
        [254] = { "Sniper Shot", "Scatter Shot", "Trueshot Aura" },
        [255] = { "Strider Kick", "Counterattack", "Deterrence" },
    },
    specs = {
        [253] = {
            M("Bestial Wrath", "Bestial Wrath and send the pet in",
              "Uses Bestial Wrath (your pet does 50% more damage for 18 seconds) and sends your pet to attack your target.",
              { "Bestial Wrath" }, [[
#showtooltip Bestial Wrath
/cast Bestial Wrath
/petattack]]),
            M("Intimidation", "Intimidation",
              "Uses Intimidation: your pet's next hit stuns the target for 3 seconds.",
              { "Intimidation" }, [[
#showtooltip Intimidation
/cast Intimidation]]),
            M("Hawk", "Summon Hawk on mouseover or target",
              "Uses Summon Hawk, new in Forever, on the enemy under your mouse, else your target: a hawk dives at it and keeps attacking for 18 seconds. Shares a cooldown with Arcane Shot.",
              { "Summon Hawk" }, [[
#showtooltip Summon Hawk
/cast [@mouseover,harm,nodead][] Summon Hawk]]),
        },
        [254] = {
            M("Scatter Shot", "Scatter Shot on mouseover or target",
              "Uses Scatter Shot on the enemy under your mouse, else your target, disorienting it for 4 seconds.",
              { "Scatter Shot" }, [[
#showtooltip Scatter Shot
/cast [@mouseover,harm,nodead][] Scatter Shot]]),
            M("Sniper Shot", "Sniper Shot on mouseover or target",
              "Uses Sniper Shot, new in Forever, on the enemy under your mouse, else your target: a long-range shot that also extends the range of your next 3 shots.",
              { "Sniper Shot" }, [[
#showtooltip Sniper Shot
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Sniper Shot]]),
        },
        [255] = {
            M("Deterrence", "Deterrence",
              "Uses Deterrence: much more dodge and parry for 10 seconds.",
              { "Deterrence" }, [[
#showtooltip Deterrence
/cast Deterrence]]),
            M("Counterattack", "Counterattack after a parry",
              "Uses Counterattack, which becomes usable after you parry, rooting the enemy in place.",
              { "Counterattack" }, [[
#showtooltip Counterattack
/startattack [harm,nodead]
/cast Counterattack]]),
            M("Strider Kick", "Starts attacking and uses Strider Kick",
              "Turns on your auto-attack and uses Strider Kick, new in Forever: a melee hit that makes you 30% faster for 3 seconds, to get back to range. It shares its cooldown with Aimed Shot and Multi-Shot.",
              { "Strider Kick" }, [[
#showtooltip Strider Kick
/startattack
/cast Strider Kick]]),
        },
    },
}

-- Mage: trees Arcane, Fire, Frost.
ns.SETS.MAGE = {
    shared = {
        M("Fireball", "Fireball on mouseover or target",
          "Casts Fireball, the mage's first attack spell, on the enemy under your mouse, else your target. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Fireball" }, [[
#showtooltip Fireball
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Fireball]]),
        M("Frostbolt", "Frostbolt on mouseover or target",
          "Casts Frostbolt (level 4) on the enemy under your mouse, else your target, slowing them. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Frostbolt" }, [[
#showtooltip Frostbolt
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Frostbolt]]),
        M("Missiles", "Arcane Missiles on mouseover or target",
          "Channels Arcane Missiles (level 8) at the enemy under your mouse, else your target. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Arcane Missiles" }, [[
#showtooltip Arcane Missiles
/targetenemy [noharm][dead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Arcane Missiles]]),
        M("Sheep", "Polymorph on mouseover or target; Shift for focus",
          "Polymorphs the enemy under your mouse, else your target. Hold Shift to polymorph your focus target instead, so you can keep them asleep while fighting something else.",
          { "Polymorph" }, [[
#showtooltip Polymorph
/cast [mod:shift,@focus,harm,nodead] Polymorph; [@mouseover,harm,nodead][] Polymorph]]),
        M("Counterspell", "Counterspell on mouseover or target",
          "Uses Counterspell on the enemy under your mouse, else your target, to interrupt a spell.",
          { "Counterspell" }, [[
#showtooltip Counterspell
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Counterspell]]),
        M("Decurse", "Remove Lesser Curse on a mouseover friend, target or you",
          "Casts Remove Lesser Curse on the friend under your mouse, else your friendly target, else you. In Forever it removes Banes too.",
          { "Remove Lesser Curse" }, [[
#showtooltip Remove Lesser Curse
/cast [@mouseover,help,nodead][help,nodead][@player] Remove Lesser Curse]]),
        M("Intellect", "Arcane Intellect; Shift for Arcane Brilliance",
          "Casts Arcane Intellect on the friend under your mouse, else your friendly target, else you; it lasts an hour in Forever. Hold Shift for Arcane Brilliance on the whole group once you have it (level 56).",
          { "Arcane Intellect" }, [[
#showtooltip
/cast [mod:shift] Arcane Brilliance; [@mouseover,help,nodead][help,nodead][@player] Arcane Intellect]]),
        M("Conjure", "Conjure Water; Shift for food",
          "Conjures water. Hold Shift to conjure food instead.",
          { "Conjure Water" }, [[
#showtooltip
/cast [mod:shift] Conjure Food; Conjure Water]]),
        M("Fire Blast", "Fire Blast on mouseover or target",
          "Uses Fire Blast, your instant fire spell, on the enemy under your mouse, else your target.",
          { "Fire Blast" }, [[
#showtooltip Fire Blast
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Fire Blast]]),
        M("Slow Fall", "Slow Fall on a mouseover friend, target or you",
          "Casts Slow Fall on the friend under your mouse, else your friendly target, else you.",
          { "Slow Fall" }, [[
#showtooltip Slow Fall
/cast [@mouseover,help,nodead][help,nodead][@player] Slow Fall]]),
        M("Frostfire", "Frostfire Bolt on mouseover or target",
          "Casts Frostfire Bolt, new in Forever (level 40), on the enemy under your mouse, else your target. It counts as both Fire and Frost, slows the target and burns over 9 seconds.",
          { "Frostfire Bolt" }, [[
#showtooltip Frostfire Bolt
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Frostfire Bolt]]),
        M("Frost Nova", "Frost Nova",
          "Uses Frost Nova (level 10): every enemy near you is frozen in place, so you can step away and keep casting.",
          { "Frost Nova" }, [[
#showtooltip Frost Nova
/cast Frost Nova]]),
        M("Blink", "Blink",
          "Uses Blink (level 20): you jump forward and break free of roots and stuns.",
          { "Blink" }, [[
#showtooltip Blink
/cast Blink]]),
        M("Evocation", "Evocation",
          "Uses Evocation (level 20): you channel to get your mana back quickly. Best out of a fight, or when nothing is hitting you.",
          { "Evocation" }, [[
#showtooltip Evocation
/cast Evocation]]),
        -- Your wand on its own button (0.24.0): the attack macros don't
        -- start it (0.10.2: starting Shoot cuts short a spell being cast).
        -- !Shoot so a second press doesn't stop it.
        -- Mages: offered, not added by itself (Arcane already has 18).
        Manual(M("Wand", "Shoot your wand at your target",
          "Starts shooting your wand at your target, and keeps shooting until you cast something else. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller). Pressing it again doesn't stop the wand. Use it to finish off enemies and to save mana between spells.",
          { "Shoot" }, [=[
#showtooltip Shoot
/targetenemy [noharm][dead]
/cast [harm,nodead] !Shoot]=])),
    },
    order = { 62, 63, 64 },
    names = { [62] = "Arcane", [63] = "Fire", [64] = "Frost" },
    treeSpells = {
        [62] = { "Arcane Blast", "Arcane Wrath", "Presence of Mind", "Arcane Power" },
        [63] = { "Pyroblast", "Blast Wave", "Combustion" },
        [64] = { "Ice Lance", "Ice Block", "Cold Snap", "Ice Barrier" },
    },
    specs = {
        [62] = {
            M("Arcane Blast", "Arcane Blast on mouseover or target",
              "Casts Arcane Blast, new in Forever, on the enemy under your mouse, else your target. Each cast stacks up to 4 times, raising its damage and its mana cost.",
              { "Arcane Blast" }, [[
#showtooltip Arcane Blast
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Arcane Blast]]),
            M("Burst", "Arcane Power and Presence of Mind together",
              "Uses Arcane Power (30% more spell damage for 15 seconds) and, once you have it, Presence of Mind (your next spell is instant) in one press.",
              { "Arcane Power" }, [[
#showtooltip Arcane Power
/cast Arcane Power
/cast Presence of Mind]]),
            M("Quick Blast", "Presence of Mind, then an instant Arcane Blast",
              "Uses Presence of Mind so your next spell is instant, then Arcane Blast on the enemy under your mouse, else your target.",
              { "Presence of Mind", "Arcane Blast" }, [[
#showtooltip Presence of Mind
/startattack [harm,nodead]
/cast Presence of Mind
/cast [@mouseover,harm,nodead][] Arcane Blast]]),
            M("Arcane Wrath", "Arcane Wrath on mouseover or target",
          "Casts Arcane Wrath, new in Forever, on the enemy under your mouse, else your target: a long, heavy arcane spell that grows with your mana. Your Arcane Blast stacks make it hit harder.",
          { "Arcane Wrath" }, [[
#showtooltip Arcane Wrath
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Arcane Wrath]]),
        },
        [63] = {
            M("Pyroblast", "Pyroblast on mouseover or target",
              "Casts Pyroblast on the enemy under your mouse, else your target.",
              { "Pyroblast" }, [[
#showtooltip Pyroblast
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Pyroblast]]),
            M("Combustion", "Combustion",
              "Uses Combustion, raising your fire critical strike chance.",
              { "Combustion" }, [[
#showtooltip Combustion
/cast Combustion]]),
            M("Blast Wave", "Blast Wave",
              "Uses Blast Wave: fire damage to enemies around you, slowing them by 50% for 6 seconds.",
              { "Blast Wave" }, [[
#showtooltip Blast Wave
/cast Blast Wave]]),
            M("Flamestrike", "Flamestrike where you aim",
          "Casts Flamestrike (level 16) on the spot you aim at: a patch of fire that burns every enemy standing in it.",
          { "Flamestrike" }, [[
#showtooltip Flamestrike
/cast [@cursor] Flamestrike]]),
        },
        [64] = {
            M("Ice Lance", "Ice Lance on mouseover or target",
              "Casts Ice Lance, new in Forever, on the enemy under your mouse, else your target. It does four times the damage to frozen targets; 8 second cooldown.",
              { "Ice Lance" }, [[
#showtooltip Ice Lance
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Ice Lance]]),
            M("Ice Block", "Ice Block; press again to leave it",
              "Uses Ice Block: immune to everything for 10 seconds. Pressing it again while you are in the block takes you out of it early.",
              { "Ice Block" }, [[
#showtooltip Ice Block
/cancelaura Ice Block
/cast Ice Block]]),
            M("Ice Barrier", "Ice Barrier",
              "Uses Ice Barrier, a shield that absorbs damage for up to a minute. In Forever it also makes your Frost spells stronger and stops your casts being pushed back, so Frost mages keep it up all fight.",
              { "Ice Barrier" }, [[
#showtooltip Ice Barrier
/cast Ice Barrier]]),
            M("Cold Snap", "Cold Snap, then Ice Block ready again",
          "Uses Cold Snap: every Frost spell's cooldown is finished at once, so Ice Block, Frost Nova and Ice Barrier are ready again.",
          { "Cold Snap" }, [[
#showtooltip Cold Snap
/cast Cold Snap]]),
        },
    },
}

-- Warlock: trees Affliction, Demonology, Destruction.
ns.SETS.WARLOCK = {
    shared = {
        Rot("Lock Rotation", "Your whole leveling rotation: keep pressing it",
          "Press it again and again through the fight. It targets the nearest enemy if you have none and sends your pet in. Then: Corruption (Immolate before you learn it) and Bane of Agony, then your wand to finish the enemy off while they tick, which saves mana (with no wand equipped, Shadow Bolt instead). Pressing it while the wand shoots doesn't stop the wand; after a dozen presses it goes round again from Corruption. It starts over after each fight, and only uses the spells you've learned: MacroKit writes it again as you level, train or respec.",
          { "Shadow Bolt" }, {
            head = { "/targetenemy [noharm][dead]", "/petattack [harm,nodead]" },
            opener = { { "Corruption", "Immolate" }, "Bane of Agony" },
            filler = "Shadow Bolt", wand = true, cond = "harm",
          }),
        M("Shadow Bolt", "Shadow Bolt on mouseover or target; sends your demon",
          "Casts Shadow Bolt, the warlock's first attack spell, on the enemy under your mouse, else your target, and sends your demon in. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller).",
          { "Shadow Bolt" }, [[
#showtooltip Shadow Bolt
/targetenemy [noharm][dead]
/petattack [harm,nodead]
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Shadow Bolt]]),
        -- As the hunter's: one button both ways. It never summons (a long
        -- cast that can cost a Soul Shard); with no demon out it does nothing.
        Gate(M("Pet Attack", "Press to send your demon in, again to call it back",
          "Press it to send your demon at the enemy under your mouse, else your target, else the nearest enemy (it targets it for you), without you casting anything. Press it again while your demon is fighting to call it back to you."
          .. " Hold Shift to call it back, or Ctrl to make it stay. To move your demon to a new enemy straight away, use Shadow Bolt.",
          { "Summon Imp" }, [[
#showtooltip
/petfollow [mod:shift][@pettarget,harm,nodead]
/petstay [mod:ctrl]
/stopmacro [mod][@pettarget,harm,nodead][nopet]
/target [@mouseover,harm,nodead]
/targetenemy [noharm][dead]
/petattack]], "Ability_GhoulFrenzy")),
        -- Offered, not added by itself since 0.32.0 (Lock Rotation casts it,
        -- and Destruction has 18 already).
        Manual(M("Corruption", "Corruption on mouseover or target",
          "Casts Corruption on the enemy under your mouse, else your target, so you can spread it without changing target.",
          { "Corruption" }, [[
#showtooltip Corruption
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Corruption]])),
        M("Agony", "Bane of Agony on mouseover or target",
          "Casts Bane of Agony (Forever's new name for Curse of Agony) on the enemy under your mouse, else your target. In Forever you can keep one Bane and one Curse on the same target.",
          { "Bane of Agony" }, [[
#showtooltip Bane of Agony
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Bane of Agony]]),
        M("Curse", "Curse of Weakness; Shift for Elements, Ctrl for Tongues",
          "Casts Curse of Weakness on the enemy under your mouse, else your target. Hold Shift for Curse of the Elements (level 20) or Ctrl for Curse of Tongues (level 26).",
          { "Curse of Weakness" }, [[
#showtooltip
/startattack [harm,nodead]
/cast [mod:ctrl,@mouseover,harm,nodead][mod:ctrl] Curse of Tongues; [mod:shift,@mouseover,harm,nodead][mod:shift] Curse of the Elements; [@mouseover,harm,nodead][] Curse of Weakness]]),
        M("Immolate", "Immolate on mouseover or target",
          "Casts Immolate on the enemy under your mouse, else your target.",
          { "Immolate" }, [[
#showtooltip Immolate
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Immolate]]),
        M("Fear", "Fear on mouseover or target",
          "Casts Fear on the enemy under your mouse, else your target.",
          { "Fear" }, [[
#showtooltip Fear
/cast [@mouseover,harm,nodead][] Fear]]),
        M("Banish", "Banish on mouseover or target",
          "Banishes the demon or elemental under your mouse, else your target.",
          { "Banish" }, [[
#showtooltip Banish
/cast [@mouseover,harm,nodead][] Banish]]),
        M("Drain", "Drain Soul; Shift for Drain Life",
          "Channels Drain Soul on your target, which can give you Soul Shards. Hold Shift for Drain Life instead (level 14). Pressing it again while you channel does nothing, so a mashed button doesn't restart the channel.",
          { "Drain Soul" }, [[
#showtooltip
/stopmacro [channeling]
/startattack [harm,nodead]
/cast [mod:shift] Drain Life; Drain Soul]]),
        M("Death Coil", "Death Coil on mouseover or target",
          "Casts Death Coil on the enemy under your mouse, else your target: it horrifies them and heals you.",
          { "Death Coil" }, [[
#showtooltip Death Coil
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Death Coil]]),
        M("Life Tap", "Life Tap",
          "Uses Life Tap (level 6): turns some of your health into mana. Heal it back with Drain Life or a bandage.",
          { "Life Tap" }, [[
#showtooltip Life Tap
/cast Life Tap]]),
        M("Howl", "Howl of Terror",
          "Uses Howl of Terror (level 40): every enemy near you runs in fear, for when several are on you at once.",
          { "Howl of Terror" }, [[
#showtooltip Howl of Terror
/cast Howl of Terror]]),
        M("Hellfire", "Hellfire",
          "Channels Hellfire (level 30): fire burns the enemies around you while you channel it. For packs, with Rain of Fire.",
          { "Hellfire" }, [[
#showtooltip Hellfire
/cast Hellfire]]),
        -- Your wand on its own button (0.24.0): the attack macros don't
        -- start it (0.10.2: starting Shoot cuts short a spell being cast).
        -- !Shoot so a second press doesn't stop it.
        -- Warlocks: offered, not added by itself (Destruction already has 18).
        Manual(M("Wand", "Shoot your wand at your target",
          "Starts shooting your wand at your target, and keeps shooting until you cast something else. If you have no enemy targeted, it targets the nearest one first, so one button starts a fight (handy on a controller). Pressing it again doesn't stop the wand. Use it to finish off enemies and to save mana between spells.",
          { "Shoot" }, [=[
#showtooltip Shoot
/targetenemy [noharm][dead]
/cast [harm,nodead] !Shoot]=])),
    },
    order = { 265, 266, 267 },
    names = { [265] = "Affliction", [266] = "Demonology", [267] = "Destruction" },
    treeSpells = {
        [265] = { "Wrack", "Siphon Life", "Curse of Exhaustion", "Amplify Curse" },
        [266] = { "Soul Link", "Fel Domination", "Demonic Sacrifice" },
        [267] = { "Incinerate", "Bane of Havoc", "Conflagrate", "Shadowburn" },
    },
    specs = {
        [265] = {
            M("Siphon Life", "Siphon Life on mouseover or target",
              "Casts Siphon Life on the enemy under your mouse, else your target, draining their health to you.",
              { "Siphon Life" }, [[
#showtooltip Siphon Life
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Siphon Life]]),
            M("Exhaustion", "Curse of Exhaustion on mouseover or target",
              "Casts Curse of Exhaustion on the enemy under your mouse, else your target, slowing them by 30%.",
              { "Curse of Exhaustion" }, [[
#showtooltip Curse of Exhaustion
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Curse of Exhaustion]]),
            M("Big Agony", "Amplify Curse, then Bane of Agony",
              "Uses Amplify Curse, then Bane of Agony on the enemy under your mouse, else your target, so the Bane hits harder.",
              { "Amplify Curse", "Bane of Agony" }, [[
#showtooltip Amplify Curse
/startattack [harm,nodead]
/cast Amplify Curse
/cast [@mouseover,harm,nodead][] Bane of Agony]]),
            M("Wrack", "Wrack on mouseover or target",
              "Casts Wrack, new in Forever, on the enemy under your mouse, else your target: a channel that deals Shadow damage every second for 6 seconds, and while you channel it your Corruption, Siphon Life and Bane of Agony on them tick twice as fast. Use it on an enemy that already has your damage over time spells.",
              { "Wrack" }, [[
#showtooltip Wrack
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Wrack]]),
        },
        [266] = {
            M("Quick Demon", "Fel Domination, then a demon; Shift Succubus, Ctrl Felhunter",
              "Uses Fel Domination so your next demon summon is fast, then summons your Voidwalker. Hold Shift for the Succubus or Ctrl for the Felhunter instead.",
              { "Fel Domination", "Summon Voidwalker" }, [[
#showtooltip Fel Domination
/cast Fel Domination
/cast [mod:ctrl] Summon Felhunter; [mod:shift] Summon Succubus; Summon Voidwalker]]),
            M("Sacrifice", "Demonic Sacrifice",
              "Uses Demonic Sacrifice: sacrifices your demon for a bonus that depends on which demon it was.",
              { "Demonic Sacrifice" }, [[
#showtooltip Demonic Sacrifice
/cast Demonic Sacrifice]]),
            M("Soul Link", "Soul Link",
              "Uses Soul Link, sharing the damage you take with your demon.",
              { "Soul Link" }, [[
#showtooltip Soul Link
/cast Soul Link]]),
        },
        [267] = {
            M("Conflagrate", "Conflagrate on mouseover or target",
              "Uses Conflagrate on the enemy under your mouse, else your target. It needs your Immolate on them, which it uses up.",
              { "Conflagrate" }, [[
#showtooltip Conflagrate
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Conflagrate]]),
            M("Shadowburn", "Shadowburn on mouseover or target",
              "Uses Shadowburn on the enemy under your mouse, else your target. It costs a Soul Shard; you get it back if the enemy dies within 8 seconds.",
              { "Shadowburn" }, [[
#showtooltip Shadowburn
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Shadowburn]]),
            M("Havoc", "Bane of Havoc on mouseover or target",
              "Casts Bane of Havoc, new in Forever, on the enemy under your mouse, else your target: 15% of the damage you do to others is copied to it. Put it on a second enemy.",
              { "Bane of Havoc" }, [[
#showtooltip Bane of Havoc
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Bane of Havoc]]),
            M("Incinerate", "Incinerate on mouseover or target",
              "Casts Incinerate, new in Forever, on the enemy under your mouse, else your target. It hits harder if your Immolate is on them.",
              { "Incinerate" }, [[
#showtooltip Incinerate
/startattack [harm,nodead]
/cast [@mouseover,harm,nodead][] Incinerate]]),
            M("Rain of Fire", "Rain of Fire where you aim",
          "Casts Rain of Fire (level 20) on the spot you aim at, burning every enemy there while you channel.",
          { "Rain of Fire" }, [[
#showtooltip Rain of Fire
/cast [@cursor] Rain of Fire]]),
        },
    },
}

---------------------------------------------------------------------------
-- The other classes' groups and extras (0.41.0; the rogue's are above).
-- Mage and druid have no rotation macro, so they have no extras.
---------------------------------------------------------------------------

ns.SETS.PALADIN.groups = {
    { title = "Every fight", "Ret Rotation", "Prot Rotation", "Holy Strike", "Judgement", "Seal", "Crusader Seal", "Command", "Command 2" },
    { title = "Before a fight", "Tank Up", "Righteous Fury", "Might", "Missing Buff" },
    { title = "When in trouble", "Stun", "Bubble", "Lay on Hands", "Bulwark", "Taunt", "Repent", "Protect Ally", "Freedom" },
    { title = "Healing and helping", "Heal", "Quick Heal", "Holy Shock", "Big Heal", "Vigil", "Oath", "Dispel", "Rez" },
    { title = "More damage", "Execute", "Exorcism", "Consecration" },
}
ns.SETS.PALADIN.extras = {
    ["Holy Strike"] = { cast = "Holy Strike" },
    ["Judgement"] = { cast = "Judgement" },
    ["Seal"] = { cast = "Seal of Righteousness" },
    ["Crusader Seal"] = { cast = "Seal of the Crusader" },
    ["Command"] = { cast = "Seal of Command" },
    ["Command 2"] = { why = "Same as Crusader Seal" },
    ["Consecration"] = { cast = "Consecration" },
}

ns.SETS.WARRIOR.groups = {
    { title = "Every fight", "Warrior Rotation", "Charge", "Strike", "Mortal Strike", "Bloodthirst", "Shield Slam" },
    { title = "When it lights up", "Victory Rush", "Overpower", "Execute", "Revenge" },
    { title = "Before a fight", "Shout", "Charge Revenge", "Charge Rage", "Missing Buff" },
    { title = "When in trouble", "Interrupt", "Hamstring", "Taunt", "Demo Shout", "Shield Block", "Last Stand", "Berserker Rage" },
    { title = "More damage", "Tank Group", "Sunder", "Tank Fill", "Thunder Clap", "Rend", "Cleave", "Slam", "Bloodrage", "Sweeping", "Spearing", "Whirlwind", "Death Wish", "Recklessness" },
}
ns.SETS.WARRIOR.extras = {
    ["Charge"] = { cast = "Charge", till = "Intercept" },
    ["Strike"] = { cast = "Heroic Strike" },
    ["Rend"] = { cast = "Rend" },
    ["Mortal Strike"] = { cast = "Mortal Strike" },
    ["Bloodthirst"] = { cast = "Bloodthirst" },
    ["Shield Slam"] = { cast = "Shield Slam" },
    ["Shield Block"] = { cast = "Shield Block" },
    ["Bloodrage"] = { cast = "Bloodrage" },
    ["Tank Fill"] = { cast = "Sunder Armor" },
    ["Charge Revenge"] = { cast = "Revenge" },
    ["Charge Rage"] = { cast = "Revenge" },
    ["Thunder Clap"] = { cast = "Thunder Clap", by = "Tank Group" },
}

ns.SETS.HUNTER.groups = {
    { title = "Every fight", "Hunter Rotation", "Shoot", "Mark", "Sting", "Scorpid Sting", "Arcane Shot" },
    { title = "Before a fight", "Aspect", "Cheetah", "Monkey", "Missing Buff" },
    { title = "Your pet", "Pet", "Pet Attack", "Pet Back", "Pet Stay", "Intimidation" },
    { title = "When in trouble", "Melee", "Wing Clip", "Concussive", "Trap", "Frost Trap", "Explosive Trap", "Scatter Shot", "Feign Death", "Disengage", "Deterrence" },
    { title = "More damage", "Aimed Shot", "Multi-Shot", "Sniper Shot", "Bestial Wrath", "Hawk", "Lacerate", "Counterattack", "Strider Kick" },
}
ns.SETS.HUNTER.extras = {
    ["Shoot"] = { cast = "/startattack" },
    ["Mark"] = { cast = "Hunter's Mark" },
    ["Sting"] = { cast = "Serpent Sting" },
    ["Arcane Shot"] = { cast = "Arcane Shot" },
}

ns.SETS.PRIEST.groups = {
    { title = "Every fight", "Priest Rotation", "Smite", "Mind Blast", "SW: Pain", "Mind Flay", "Wand" },
    { title = "Before a fight", "Shadowform", "Fortitude", "Group Fortitude", "Fear Ward", "Missing Buff" },
    { title = "When in trouble", "Shield", "Silence" },
    { title = "Healing and helping", "Flash Heal", "Renew", "Big Heal", "Penance", "Focus Heal", "Mending", "Group Heal", "Dispel", "Cure", "Power Infusion", "Rez" },
    { title = "More damage", "SW: Death", "Plague", "Holy Fire", "Vamp Embrace" },
}
ns.SETS.PRIEST.extras = {
    ["Smite"] = { cast = "Smite" },
    ["Mind Blast"] = { cast = "Mind Blast" },
    ["SW: Pain"] = { cast = "Shadow Word: Pain" },
    ["Wand"] = { cast = "Shoot" },
}

ns.SETS.SHAMAN.groups = {
    { title = "Every fight", "Shaman Rotation", "Lightning Bolt", "Flame Shock", "Stormstrike" },
    { title = "Before a fight", "Totems", "Totem Set 2", "Totem Set 3", "Totems to Me", "Recall", "Shield", "Water Shield", "Missing Buff" },
    { title = "When in trouble", "Interrupt", "Frost Shock", "Earthbind", "Purge", "Ghost Wolf" },
    { title = "Healing and helping", "Heal", "Quick Heal", "Chain Heal", "Riptide", "Swift Heal", "Mana Tide", "Cure", "Cure Disease", "Rez" },
    { title = "More damage", "Fire Nova", "Chain Lightning", "Mastery Bolt", "Farseer" },
}
ns.SETS.SHAMAN.extras = {
    ["Lightning Bolt"] = { cast = "Lightning Bolt" },
    ["Flame Shock"] = { cast = "Flame Shock" },
    ["Stormstrike"] = { cast = "Stormstrike" },
    ["Shield"] = { cast = "Lightning Shield" },
}

ns.SETS.MAGE.groups = {
    { title = "Main attacks", "Fireball", "Frostbolt", "Missiles", "Frostfire", "Arcane Blast", "Wand" },
    { title = "Before a fight", "Intellect", "Group Intellect", "Conjure", "Conjure Food", "Missing Buff" },
    { title = "When in trouble", "Sheep", "Sheep Focus", "Frost Nova", "Blink", "Counterspell", "Ice Barrier", "Ice Block", "Cold Snap", "Evocation", "Slow Fall", "Decurse" },
    { title = "More damage", "Fire Blast", "Pyroblast", "Ice Lance", "Blast Wave", "Flamestrike", "Combustion", "Burst", "Quick Blast", "Arcane Wrath" },
}

ns.SETS.WARLOCK.groups = {
    { title = "Every fight", "Lock Rotation", "Shadow Bolt", "Immolate", "Corruption", "Agony", "Wand" },
    { title = "Your demon", "Pet Attack", "Pet Back", "Pet Stay", "Quick Demon", "Quick Succubus", "Quick Felhunter", "Soul Link", "Sacrifice" },
    { title = "Before a fight", "Missing Buff" },
    { title = "When in trouble", "Fear", "Death Coil", "Howl", "Banish", "Life Tap", "Drain Life", "Exhaustion" },
    { title = "More damage", "Drain", "Curse", "Curse Elements", "Curse Tongues", "Siphon Life", "Big Agony", "Wrack", "Conflagrate", "Shadowburn", "Incinerate", "Havoc", "Rain of Fire", "Hellfire" },
}
ns.SETS.WARLOCK.extras = {
    ["Shadow Bolt"] = { cast = "Shadow Bolt" },
    ["Immolate"] = { cast = "Immolate" },
    ["Corruption"] = { cast = "Corruption" },
    ["Agony"] = { cast = "Bane of Agony" },
    ["Wand"] = { cast = "Shoot" },
}

ns.SETS.DRUID.groups = {
    { title = "Main attacks", "Wrath", "Moonfire", "Insect Swarm", "Lacerate", "Primal Bite" },
    { title = "Before a fight", "Mark", "Group Mark", "Thorns", "Moonkin", "Faerie Fire", "Feral Charge", "Missing Buff" },
    { title = "When in trouble", "Roots", "Hibernate" },
    { title = "Healing and helping", "Heal", "Rejuv", "Regrowth", "Swiftmend", "Wild Growth", "Swift Heal", "Innervate", "Decurse", "Cure Poison", "Battle Rez", "Rez" },
    { title = "More damage", "Hurricane" },
}

-- Names that say what it does for the controller versions, instead of
-- "Seal 2" (0.41.0). By class, macro and the key it stands for.
local PET_BACK = { name = "Pet Back", desc = "Calls your demon back to you", body = "#showtooltip\n/petfollow" }
local PET_STAY = { name = "Pet Stay", desc = "Tells your demon to stay where it is", body = "#showtooltip\n/petstay" }
for class, macros in pairs({
    PALADIN = {
        ["Seal"] = { shift = { name = "Crusader Seal", desc = "Puts up Seal of the Crusader" } },
        ["Tank Up"] = { shift = { name = "Righteous Fury", desc = "Puts up Righteous Fury" } },
    },
    WARRIOR = {
        ["Strike"] = { shift = { name = "Cleave", desc = "Cleave: hits two enemies" } },
        ["Shout"] = { shift = { name = "Demo Shout", desc = "Demoralizing Shout" } },
    },
    HUNTER = { ["Sting"] = { shift = { name = "Scorpid Sting", desc = "Scorpid Sting on mouseover or target" } } },
    PRIEST = { ["Fortitude"] = { shift = { name = "Group Fortitude", desc = "Prayer of Fortitude for your group" } } },
    SHAMAN = {
        ["Cure"] = { shift = { name = "Cure Disease", desc = "Cure Disease on a friend or you" } },
        ["Totems"] = { shift = { name = "Totem Set 2", desc = "Drops your second totem set" },
            ctrl = { name = "Totem Set 3", desc = "Drops your third totem set" } },
        ["Recall"] = { shift = { name = "Totems to Me", desc = "Totemic Call: brings your totems to you" } },
        ["Shield"] = { shift = { name = "Water Shield", desc = "Puts up Water Shield" } },
    },
    MAGE = {
        ["Sheep"] = { shift = { name = "Sheep Focus", desc = "Polymorph on your focus" } },
        ["Intellect"] = { shift = { name = "Group Intellect", desc = "Arcane Brilliance for your group" } },
        ["Conjure"] = { shift = { name = "Conjure Food", desc = "Conjures food" } },
    },
    WARLOCK = {
        ["Pet Attack"] = { shift = PET_BACK, ctrl = PET_STAY },
        ["Curse"] = { shift = { name = "Curse Elements", desc = "Curse of the Elements" },
            ctrl = { name = "Curse Tongues", desc = "Curse of Tongues" } },
        ["Drain"] = { shift = { name = "Drain Life", desc = "Drain Life" } },
        ["Quick Demon"] = { shift = { name = "Quick Succubus", desc = "Fel Domination, then a Succubus" },
            ctrl = { name = "Quick Felhunter", desc = "Fel Domination, then a Felhunter" } },
    },
    DRUID = { ["Mark"] = { shift = { name = "Group Mark", desc = "Gift of the Wild for your group" } } },
}) do
    local set = ns.SETS[class]
    local function Name(list)
        for _, macro in ipairs(list) do macro.pad = macro.pad or macros[macro.name] end
    end
    Name(set.shared)
    for _, list in pairs(set.specs) do Name(list) end
end
