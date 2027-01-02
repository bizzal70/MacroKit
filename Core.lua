local addonName, ns = ...

-- Adds the macros in Data.lua to the character's own macro list, the first
-- time each specialization is played, and from the window (Window.lua).
--
-- It only ever adds a macro under a name the character does not already
-- use, so macros you made or changed yourself are never overwritten.
-- /macrokit remove deletes only the macros MacroKit added.

local ICON = 134400      -- the question mark: with #showtooltip, the macro shows the spell it will cast
local MAX_NAME, MAX_BODY = 16, 255
-- Character macro slots that adding by itself always leaves free, for the
-- player's own macros and other addons' (GamepadMacros' Heal Me, Heal
-- Nearest and Buff Nearest are character macros). Add from the window to
-- use them anyway.
local RESERVE = 3

---------------------------------------------------------------------------
-- Controller versions: a macro's Shift (or Ctrl) choice as its own macro
---------------------------------------------------------------------------
-- In Forever a controller can't hold Shift or Ctrl for a macro: the game's
-- controller layout takes the stick presses (L3 is auto-run) before its
-- GamePadEmulateShift setting does, so [mod:shift] never flips (the
-- author's 8BitDo and Legion Go, 2026-12-05). So each macro with such a
-- choice also comes as "<name> 2" (its Shift choice) and "<name> 3" (its
-- Ctrl choice), for a button of its own. They are only added when asked.

-- One condition group's inside ("mod:shift,@focus,harm") with the modifier
-- held: the group without its mod conditions, or nil when it can't match.
local function HeldGroup(inside, mod)
    local out = {}
    for token in (inside .. ","):gmatch("([^,]*),") do
        local t = token:match("^%s*(.-)%s*$")
        local lower = t:lower()
        local negated = lower:sub(1, 2) == "no"
        local base = negated and lower:sub(3) or lower
        if base:match("^mod") then
            local which = base:match("^mod%a*:(.+)$")
            local hits = which == nil or which:find(mod, 1, true) ~= nil
            if hits == negated then return nil end   -- this group can't match with only `mod` held
        elseif t ~= "" then
            out[#out + 1] = t
        end
    end
    return table.concat(out, ",")
end

-- One macro line with the modifier held: the same line with the choices
-- that need other modifiers gone and the held one's choice first. Nil when
-- nothing in the line would run.
local function HeldLine(line, mod)
    if not line:lower():find("%[[^%]]*mod") then return line end
    local command, rest = line:match("^(/%S+)%s+(.*)$")
    if not command then return line end
    local clauses = {}
    for clause in (rest .. ";"):gmatch("([^;]*);") do
        local s = clause:match("^%s*(.-)%s*$")
        local groups, had, always = {}, false, false
        while s:sub(1, 1) == "[" do
            local group = s:match("^%b[]")
            if not group then break end
            had = true
            local kept = HeldGroup(group:sub(2, -2), mod)
            if kept then
                groups[#groups + 1] = "[" .. kept .. "]"
                -- No condition, or only a unit ([@player]): it always matches.
                if kept == "" or kept:match("^@%w+$") then always = true end
            end
            s = s:sub(#group + 1):match("^%s*(.-)$")
        end
        if not had or #groups > 0 then
            local allEmpty = #groups > 0
            for _, group in ipairs(groups) do if group ~= "[]" then allEmpty = false end end
            local conditions = allEmpty and "" or table.concat(groups)
            clauses[#clauses + 1] = (conditions ~= "" and s ~= "") and (conditions .. " " .. s) or (conditions .. s)
            -- Nothing after a choice that always matches can run.
            if always or not had then break end
        end
    end
    if #clauses == 0 then return nil end
    local joined = table.concat(clauses, "; ")
    return joined == "" and command or (command .. " " .. joined)
end

local function HeldBody(body, mod)
    local lines = {}
    for line in ((body or "") .. "\n"):gmatch("([^\n]*)\n") do
        local held = HeldLine(line, mod)
        if held then lines[#lines + 1] = held end
    end
    return table.concat(lines, "\n")
end
ns.HeldBody = HeldBody

local MOD_WORDS = { shift = "Shift", ctrl = "Ctrl" }

-- The controller version of a macro for one modifier, or nil when the
-- macro has no choice for it.
local function PadVersion(macro, mod, number)
    local body = macro.body
    if type(body) ~= "string" or not body:lower():find("mod:" .. mod, 1, true) then return nil end
    local held = HeldBody(body, mod)
    if held == body then return nil end
    local name = macro.name
    if #name + 2 > MAX_NAME then name = name:sub(1, MAX_NAME - 2):gsub("%s+$", "") end
    name = name .. " " .. number
    -- 0.31.0: a version can have a name of its own ("Pet Back", not "Pet
    -- Attack 2"), and its own text when the held one is clumsy. The old
    -- numbered name is kept so a macro made under it is renamed.
    local own = type(macro.pad) == "table" and macro.pad[mod] or nil
    local oldName
    if own then
        oldName = name
        name = own.name or name
        held = own.body or held
    end
    -- Its spells: what its /cast lines cast, so it is only offered once
    -- they are learned (Trap 2 waits for Frost Trap).
    local spells, seen = {}, {}
    for line in (held .. "\n"):gmatch("([^\n]*)\n") do
        local rest = line:match("^/cast%s+(.*)$")
        if rest then
            for clause in (rest .. ";"):gmatch("([^;]*);") do
                local spell = clause:gsub("%b[]", ""):match("^%s*!?(.-)%s*$")
                if spell ~= "" and not seen[spell] then
                    seen[spell] = true
                    spells[#spells + 1] = spell
                end
            end
        end
    end
    -- Nothing cast (Pet Attack): offered alongside the macro itself.
    local gate = false
    if #spells == 0 then
        -- (A text of its own that casts nothing, like Pet Back's.)
        gate = macro.gate or (own and own.body and true) or false
        for _, spell in ipairs(macro.spells or {}) do spells[#spells + 1] = spell end
    end
    local word = MOD_WORDS[mod]
    return {
        name = name,
        oldName = oldName,
        desc = own and own.desc or (macro.name .. "'s " .. word .. " choice, on a button of its own"),
        how = own and own.how or ("For a controller, which can't hold " .. word .. " in Forever: this does what " .. macro.name
            .. " does with " .. word .. " held. Put it on a button next to " .. macro.name .. "."),
        spells = spells,
        gate = gate,
        icon = macro.icon,
        body = held,
        extra = true,     -- only added when asked, and only listed with controller versions on
        parent = macro.name,
        mod = mod,
    }
end

-- Puts each macro's controller versions right after it, in every list.
local function AddPadVersions()
    local function Expand(list)
        if type(list) ~= "table" then return list end
        local out = {}
        for _, macro in ipairs(list) do
            out[#out + 1] = macro
            if not macro.extra then
                local number = 2
                for _, mod in ipairs({ "shift", "ctrl" }) do
                    local version = PadVersion(macro, mod, number)
                    if version then
                        out[#out + 1] = version
                        macro.versions = macro.versions or {}
                        macro.versions[#macro.versions + 1] = version.name
                        number = number + 1
                    end
                end
            end
        end
        return out
    end
    for _, set in pairs(ns.SETS or {}) do
        set.shared = Expand(set.shared)
        for id, list in pairs(set.specs or {}) do set.specs[id] = Expand(list) end
    end
end
AddPadVersions()

-- Whether the window lists the controller versions: ticked in Options, or
-- before that, whenever the game's controller support is on.
function ns.PadVersionsShown()
    if ns.db and ns.db.padVersions ~= nil then return ns.db.padVersions end
    if C_CVar and C_CVar.GetCVar then
        local ok, value = pcall(C_CVar.GetCVar, "GamePadEnable")
        if ok then return value == "1" end
    end
    return false
end

-- Shared by all characters: where the minimap button sits.
local accountDefaults = {
    minimapButton = true,
    minimapAngle = 5.4,
    actionTooltips = true,   -- explain MacroKit's macros in action button tooltips
    quietNotReady = true,    -- clear "Spell is not ready yet" from every button (QuietRotation.lua)
    buffReminder = true,     -- the row of missing self-buffs (Buffs.lua)
    -- Whether a character MacroKit hasn't seen yet starts with adding by
    -- itself on. Set when MacroKit first loads: off for a new install (the
    -- player picks what goes in their macro list), on for an account that
    -- already used MacroKit before 0.14.0. Follows the last choice made.
    autoDefault = nil,
    windowPoint = nil,       -- where the window was last dragged to
    welcomed = false,        -- the one-time welcome line has been shown
}

local defaults = {
    auto = nil,    -- add macros by itself as their spells are learned (starts as ns.db.autoDefault)
    heldForRoom = nil, -- the macros last held back to keep slots free, so it's said once
    view = nil,    -- the spec picked in the window's menu, before talents show it
    lastSpec = nil, -- the spec last worked out, so a change resets the view
    seen = {},     -- macro name -> true once announced as newly ready
    fresh = {},    -- macro name -> true: new since the window was last opened
    done = {},     -- spec ID (or "any") -> true once it has been offered
    made = {},     -- macro name -> true for each macro MacroKit added
    written = {},  -- macro name -> the text MacroKit last gave it
    past = {},     -- macro name -> texts MacroKit gave it before that one, oldest first
    pastLooked = {}, -- macro name -> true once its text was compared with what the recipe would write
    skipped = {},  -- macro name -> true once removed in the window: not added back by itself
    renamed = {},  -- spell name in Data.lua -> the name this character's spellbook gives it
}

function ns.Print(msg)
    print("|cffd9a066MacroKit|r: " .. tostring(msg))
end

-- The names of the spells in this character's spellbook (learned ones
-- only: not the greyed-out ones still to come, nor another spec's), read
-- at most every couple of seconds. false when the spellbook can't be read.
-- Each entry: the name as the game writes it, plus every spell ID it goes
-- by (its own, the base spell it overrides and the spell overriding it).
local book, bookRead
local function SpellbookNames()
    local now = type(GetTime) == "function" and GetTime() or 0
    -- Kept for a while: every spell, talent and spec event forgets it anyway.
    if book ~= nil and bookRead and now - bookRead < 10 then return book end
    bookRead = now
    local names, actual, ids = {}, {}, {}
    local ok = pcall(function()
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
        local future = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.FutureSpell
        for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
            if info and not info.shouldHide and not info.offSpecID then
                for index = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                    local item = C_SpellBook.GetSpellBookItemInfo and C_SpellBook.GetSpellBookItemInfo(index, bank)
                    local learned = not (type(item) == "table" and ((future and item.itemType == future) or item.isOffSpec))
                    local name = learned and C_SpellBook.GetSpellBookItemName(index, bank)
                    if type(name) == "string" then
                        names[name:lower()] = true
                        actual[#actual + 1] = name
                        local id = type(item) == "table" and (item.spellID or item.actionID) or nil
                        if type(id) == "number" then
                            ids[id] = name
                            local okBase, base = pcall(function() return FindBaseSpellByID and FindBaseSpellByID(id) end)
                            if okBase and type(base) == "number" then ids[base] = ids[base] or name end
                            local okOver, over = pcall(function() return C_Spell.GetOverrideSpell and C_Spell.GetOverrideSpell(id) end)
                            if okOver and type(over) == "number" then ids[over] = ids[over] or name end
                        end
                    end
                end
            end
        end
    end)
    book = ok and next(names) and { lower = names, actual = actual, ids = ids, resolved = {} } or false
    return book
end
function ns.ForgetSpellbook() book, bookRead = nil, nil end

-- Asked every way the client offers whether a spell ID is learned:
-- true, false, or nil when it gives no answer at all. Forever can give a
-- spell's name a different ID from the one in the spellbook (a rank, an
-- override, a spell it reworked), which IsPlayerSpell alone says no to:
-- Ghost Wolf and Rage of the Farseer on a shaman (CurseForge, 2026-11-30).
local function KnownByID(spellID)
    local answered = false
    for _, check in ipairs({ IsPlayerSpell, IsSpellKnownOrOverridesKnown, IsSpellKnown,
            C_SpellBook and C_SpellBook.IsSpellKnown }) do
        if type(check) == "function" then
            local ok, known = pcall(check, spellID)
            if ok and known ~= nil then
                answered = true
                if known then return true end
            end
        end
    end
    if answered then return false end
end

-- Whether the spellbook lists a spell by this name: true, false, or nil
-- when the spellbook can't be read.
local function InBook(name)
    local names = SpellbookNames()
    if not names then return nil end
    return names.lower[tostring(name):lower()] == true
end

----------------------------------------------------------------------------
-- Names corrected in the background. Data.lua names each spell the way we
-- believe Forever does; when the character's spellbook has it under
-- another name (renamed, a rank in the name, different punctuation or
-- capitals), the macro is offered anyway and written with the spellbook's
-- name, so it casts. Nothing is said in chat; /macrokit spells lists them.
----------------------------------------------------------------------------

-- Lower case, without "Rank 3", punctuation or spaces.
local function Plain(name)
    return (tostring(name):lower():gsub("%(%s*rank%s*%d+%s*%)", ""):gsub("rank%s*%d+", ""):gsub("[^%w]", ""))
end

local function Distance(a, b)
    if math.abs(#a - #b) > 2 then return 99 end
    local previous = {}
    for j = 0, #b do previous[j] = j end
    for i = 1, #a do
        local current = { [0] = i }
        for j = 1, #b do
            local cost = a:sub(i, i) == b:sub(j, j) and 0 or 1
            current[j] = math.min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
        end
        previous = current
    end
    return previous[#b]
end

-- Every spell name Data.lua uses for this character's class: a near
-- spelling is never taken for one of these (Holy Light is not Holy Might).
local function ClassSpellNames()
    local names = {}
    local class = select(2, UnitClass("player"))
    local set = ns.SETS and ns.SETS[class]
    local function Add(list)
        for _, macro in ipairs(list or {}) do
            for _, spell in ipairs(macro.spells or {}) do names[Plain(spell)] = true end
        end
    end
    if set then
        Add(set.shared)
        for _, list in pairs(set.specs or {}) do Add(list) end
    end
    return names
end

-- The name this character's spellbook gives a spell Data.lua names, or nil
-- when the spellbook doesn't have it (or can't be read).
function ns.GameName(name)
    local names = SpellbookNames()
    if not names or type(name) ~= "string" then return nil end
    local known = names.resolved[name]
    if known ~= nil then return known or nil end
    local found
    if names.lower[name:lower()] then
        for _, actual in ipairs(names.actual) do
            if actual:lower() == name:lower() then found = actual; break end
        end
    end
    -- The same spell by ID, under another name.
    local heard = C_Spell and C_Spell.GetSpellInfo and select(2, pcall(C_Spell.GetSpellInfo, name))
    local id = type(heard) == "table" and heard.spellID or nil
    if not found and id then
        found = names.ids[id]
        if not found then
            for _, other in ipairs({ FindBaseSpellByID or false, C_Spell and C_Spell.GetOverrideSpell or false }) do
                if other then
                    local ok, otherID = pcall(other, id)
                    if ok and type(otherID) == "number" and names.ids[otherID] then found = names.ids[otherID]; break end
                end
            end
        end
    end
    -- The same name but for capitals, punctuation or a rank.
    if not found then
        local plain = Plain(name)
        for _, actual in ipairs(names.actual) do
            if Plain(actual) == plain then found = actual; break end
        end
    end
    -- A near spelling, only for a name the game has never heard of, and only
    -- when exactly one spell in the spellbook is that close.
    if not found and not id and #Plain(name) >= 6 then
        local plain, ours, best, count = Plain(name), ClassSpellNames(), nil, 0
        for _, actual in ipairs(names.actual) do
            local other = Plain(actual)
            if not ours[other] and Distance(plain, other) <= 2 then
                if best ~= actual then count = count + 1; best = actual end
            end
        end
        if count == 1 then found = best end
    end
    -- A macro casts a spell by its name alone, without "(Rank 1)".
    if found then found = (found:gsub("%s*%(%s*[Rr]ank%s*%d+%s*%)%s*$", "")) end
    names.resolved[name] = found or false
    if ns.char then
        ns.char.renamed = ns.char.renamed or {}
        ns.char.renamed[name] = (found and found ~= name) and found or nil
    end
    return found
end

-- A macro's text with each spell written the way this character's
-- spellbook names it.
function ns.BodyFor(macro)
    local body = macro.body or ""
    if macro.rotation then
        local _, specID = ns.ClassAndSpec()
        body = ns.RotationBody(macro.rotation, ns.Learned, specID, nil, ns.WandEquipped())
    elseif macro.learnedOnly then
        body = ns.LearnedBody(body)
    end
    -- A spell that takes another's place once learned (Ret Rotation's
    -- Seal of Command); UpgradeMacros then rewrites a macro MacroKit added.
    for _, swap in ipairs(macro.upgrade or {}) do
        if ns.Learned(swap.learned) then
            body = body:gsub(swap.from:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"), (swap.to:gsub("%%", "%%%%")))
        end
    end
    for _, spell in ipairs(macro.spells or {}) do
        local actual = ns.GameName(spell)
        if actual and actual ~= spell then
            body = body:gsub(spell:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"), (actual:gsub("%%", "%%%%")))
        end
    end
    return ns.NameTooltip(body)
end

---------------------------------------------------------------------------
-- Rotation macros built from a recipe (0.32.0). A /castsequence with a
-- spell you haven't learned stops on it for good, so a rotation written
-- for level 20 does nothing useful at level 8. A recipe names every spell
-- the rotation can use; the macro is written with only the ones this
-- character knows, for its spec, and written again as it levels, trains or
-- respecs (UpgradeMacros already runs then).
--
-- recipe = {
--   head   = { lines },         -- each line kept only when its spells are learned
--   opener = { spell or {first learned of these}, ... },  -- the sequence's steps
--   filler = spell or { first learned of these },       -- repeated after them
--   repeats = n,                -- how many fillers (default: as many as fit, up to 4)
--   finish = spell,             -- one step after the fillers (a rogue's Eviscerate)
--   stall = true,               -- no filler: the sequence stops after the opener
--   wand = true,                -- with a wand equipped, the wand is the filler
--   after = { line or { line, spec = id } or { line, notspec = id } },
-- }
-- A line's /cast clauses whose spell isn't learned are left out (and the
-- line with them when none is left).
---------------------------------------------------------------------------

-- Whether a wand is in the ranged slot.
function ns.WandEquipped()
    local okID, id = pcall(GetInventoryItemID, "player", 18)
    if not okID or type(id) ~= "number" then return false end
    local info = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if type(info) ~= "function" then return false end
    local ok, _, _, _, _, _, classID, subclassID = pcall(info, id)
    return ok and classID == 2 and subclassID == 19
end

-- level: the entry's first spell only from that level on (Flame Shock).
local function FirstLearned(entry, learned, base)
    if type(entry) == "string" then return learned(entry) and entry or nil end
    if base then return entry[#entry] end     -- the plain one (Sinister Strike)
    local level = entry and entry.level and UnitLevel and tonumber(UnitLevel("player"))
    for index, spell in ipairs(entry or {}) do
        local early = index == 1 and level and level < entry.level
        if not early and learned(spell) then return spell end
    end
end

-- A /cast line with only its learned clauses, or nil.
local function LearnedLine(line, learned)
    local verb, rest = line:match("^(/cast)%s+(.+)$")
    if not verb then return line end
    local keep = {}
    for clause in (rest .. ";"):gmatch("([^;]*);") do
        local spell = clause:gsub("%b[]", ""):match("^%s*!?(.-)%s*$")
        if spell == "" or learned(spell) then keep[#keep + 1] = clause:match("^%s*(.-)%s*$") end
    end
    if #keep == 0 then return nil end
    return verb .. " " .. table.concat(keep, "; ")
end

-- learnedOnly macros (the rogue's Opener): a /cast line without the spells
-- not learned yet. "[stealth] Ambush; Sinister Strike" did nothing in
-- Stealth before level 18: the game stops at Ambush, known or not (a level
-- 3 rogue's question mark, 31 Dec 2026).
function ns.LearnedBody(body)
    local lines = {}
    for line in (body .. "\n"):gmatch("([^\n]*)\n") do lines[#lines + 1] = LearnedLine(line, ns.Learned) or line end
    return table.concat(lines, "\n")
end

-- The macro's text for spells known by learned(name), in spec specID.
function ns.RotationBody(recipe, learned, specID, base, hasWand)
    learned = learned or ns.Learned
    -- bySpec: a spec with a recipe of its own (0.32.2: Protection warriors
    -- stay in Defensive Stance and fight with Revenge, not Battle Stance's
    -- Rend and Heroic Strike).
    if recipe.bySpec and specID and recipe.bySpec[specID] then recipe = recipe.bySpec[specID] end
    -- tooltip: the spell the button shows, once learned (else the game
    -- shows the first line it would cast, often a stance).
    local tip = recipe.tooltip and FirstLearned(recipe.tooltip, learned, base)
    local lines = { tip and ("#showtooltip " .. tip) or "#showtooltip" }
    -- A head line can be { line, optional = true }: left out, last first,
    -- when the macro would be too long (Protection's Victory Rush once
    -- Shield Slam comes at 40).
    local optional = {}
    for _, entry in ipairs(recipe.head or {}) do
        local line = type(entry) == "table" and entry[1] or entry
        local kept = LearnedLine(line, learned)
        if kept then
            lines[#lines + 1] = kept
            if type(entry) == "table" and entry.optional then optional[#optional + 1] = #lines end
        end
    end
    -- gate: a /stopmacro line before the sequence once its spell is known
    -- (Protection: nothing until Defensive Stance is up; before 0.32.5 the
    -- first press after Charge failed with "Must be in Defensive Stance" in
    -- every fight). pre: spells that get a one-step /castsequence line each
    -- before the sequence. In Forever only a spell that isn't usable yet
    -- (Revenge before a block, dodge or parry) is passed over quietly; one
    -- cooling down stops the macro there, /cast or /castsequence alike
    -- (0.32.5/0.32.6 put Shield Block and Slam on lines of their own: every
    -- press stopped at Shield Block's cooldown, and Sunder Armor and Slam
    -- were never cast; a warrior, 26 Dec 2026). So only Revenge goes there.
    local gateLine = recipe.gate and (learned(recipe.gate[1]) and recipe.gate[2] or recipe.gateElse)
    if gateLine then lines[#lines + 1] = gateLine end
    for _, entry in ipairs(recipe.pre or {}) do
        local spell = FirstLearned(entry, learned, base)
        if spell then lines[#lines + 1] = "/castsequence " .. spell end
    end
    local steps = {}
    for _, entry in ipairs(recipe.opener or {}) do
        local spell = FirstLearned(entry, learned, base)
        if spell then steps[#steps + 1] = spell end
    end
    local filler = recipe.filler and FirstLearned(recipe.filler, learned, base)
    local finish = recipe.finish and FirstLearned(recipe.finish, learned, base)
    -- cond = false: no conditions, so the button can show the next spell
    -- without a target too (with one it can't, it's a red question mark).
    local cond = recipe.cond == nil and "harm,nodead" or recipe.cond
    -- condBefore: other conditions until a spell is learned (a rogue's
    -- builders work from Stealth too until Cheap Shot opens from it).
    if recipe.condBefore and not learned(recipe.condBefore[1]) then cond = recipe.condBefore[2] end
    local afterLines = {}
    for _, entry in ipairs(recipe.after or {}) do
        local line, ok = entry, true
        if type(entry) == "table" then
            line = entry[1]
            if entry.spec and entry.spec ~= specID then ok = false end
            if entry.notspec and entry.notspec == specID then ok = false end
        end
        local kept = ok and LearnedLine(line, learned)
        if kept then afterLines[#afterLines + 1] = kept end
    end
    -- One sequence line: the opener, then n fillers (and the finisher).
    -- stall: the sequence stops on a name that is no spell ("null"), so
    -- further presses leave it be: after a pull, for the lines after it
    -- (only when there are some: a level 1 shaman just casts Lightning
    -- Bolt), and after the wand, so pressing on doesn't put the opener up
    -- again over the wand.
    local function Sequence(conds, fill, n, stall)
        local list = {}
        for _, s in ipairs(steps) do list[#list + 1] = s end
        -- Nothing before or after the filler: just the filler.
        if fill and #steps == 0 and not finish then n = 1 end
        if fill then for _ = 1, n do list[#list + 1] = fill end end
        if finish and fill then
            list[#list + 1] = finish
            for _ = 1, recipe.tail or 0 do list[#list + 1] = fill end
        end
        if #list == 0 then return nil end
        -- The same spell over and over (a level 3 shaman's Lightning
        -- Bolts): one /cast is the same and reads better.
        local same = true
        for _, x in ipairs(list) do if x ~= list[1] then same = false end end
        if same and not stall then list = { list[1] } end
        if stall then list[#list + 1] = "null" end
        local brackets = conds and ("[" .. conds .. "] ") or ""
        if #list == 1 then return "/cast " .. brackets .. list[1] end
        -- reset = false: no reset=combat (room for one more filler).
        -- reset = "target/combat": also on a new enemy (a rogue's combo
        -- points stay on the one they were built on).
        local reset = recipe.reset == false and "" or ("reset=" .. (recipe.reset or "combat") .. " ")
        return "/castsequence " .. brackets .. reset .. table.concat(list, ", ")
    end
    local function Build(n)
        local out = {}
        for _, l in ipairs(lines) do out[#out + 1] = l end
        if recipe.wand and hasWand and learned("Shoot") then
            -- With a wand on (0.32.1: MacroKit looks, and writes the macro
            -- again when the wand changes), the wand is the filler. Starting
            -- it cuts short a spell being cast, so it is a step of the
            -- sequence, never a line of its own. A step is used up each time
            -- the wand starts (moving or a fleeing enemy stops it), so there
            -- are many: a priest's 0.32.0 macro, three wand steps then a stop
            -- ("null"), went dead mid-fight once the wand had stopped three
            -- times, and the stop showed as a question mark (26 Dec 2026).
            -- After the last one it starts over with the opener.
            local seq = Sequence(cond, "!Shoot", n)
            if seq then out[#out + 1] = seq end
        else
            local seq = Sequence(cond, filler, n, not filler and recipe.stall and #afterLines > 0)
            if seq then out[#out + 1] = seq end
        end
        for _, l in ipairs(afterLines) do out[#out + 1] = l end
        return table.concat(out, "\n")
    end
    local most = recipe.repeats or ((recipe.wand and hasWand) and 12 or 4)
    local body = Build(most)
    local n = most
    while #body > MAX_BODY and n > 1 do
        n = n - 1
        body = Build(n)
    end
    -- Still too long: optional head lines go, last first, then the lines
    -- after the sequence.
    while #body > MAX_BODY and #optional > 0 do
        table.remove(lines, table.remove(optional))
        body = Build(n)
    end
    while #body > MAX_BODY and #afterLines > 0 do
        afterLines[#afterLines] = nil
        body = Build(n)
    end
    return body
end

-- Every rotation macro's text with all its spells known (the plain one of
-- each choice): what the tests read before a character is looked at.
for _, set in pairs(ns.SETS or {}) do
    local function Fill(list)
        for _, macro in ipairs(list or {}) do
            if macro.rotation then macro.body = ns.RotationBody(macro.rotation, function() return true end, nil, true) end
        end
    end
    Fill(set.shared)
    for _, list in pairs(set.specs or {}) do Fill(list) end
end

-- The spell a /cast line casts first: conditions and a leading ! left out,
-- the first of "A; B". Nil for any other line.
local function CastSpell(line)
    local rest = line:match("^/cast%s+(.+)$")
    if not rest then return nil end
    local spell = rest:gsub("%b[]", ""):match("^%s*([^;]*)")
    spell = spell and spell:gsub("^!", ""):match("^%s*(.-)%s*$")
    if spell and spell ~= "" then return spell end
end

-- A bare #showtooltip shows the first /cast line's spell, and a question
-- mark while that one isn't learned yet (Bubble's Divine Shield before
-- level 34, Dispel's Cleanse before 42). Then the first learned spell the
-- macro casts is named, so the button shows it. Left bare when the first
-- one is learned (it can follow conditions such as Shift) or none is.
function ns.NameTooltip(body)
    if type(body) ~= "string" or not body:match("^#showtooltip%s*\n") then return body end
    local first = true
    for line in body:gmatch("[^\n]+") do
        local spell = CastSpell(line)
        if spell then
            if ns.Learned(spell) then
                if first then return body end
                return (body:gsub("^#showtooltip%s*\n", function() return "#showtooltip " .. spell .. "\n" end, 1))
            end
            first = false
        end
    end
    return body
end

-- Whether this character knows a spell, by name. A name neither the client
-- nor the spellbook recognises counts as not known.
function ns.Knows(name)
    if not (C_Spell and C_Spell.GetSpellInfo) then return true end
    local ok, info = pcall(C_Spell.GetSpellInfo, name)
    if not ok then return true end           -- the client refused to answer: do not hold it back
    if type(info) ~= "table" or not info.spellID then return InBook(name) == true or ns.GameName(name) ~= nil end
    local known = KnownByID(info.spellID)
    if known then return true end
    if InBook(name) or ns.GameName(name) then return true end
    if known == nil then return true end    -- no way to ask: do not hold it back
    return false
end

-- Whether the character has certainly learned a spell (unlike ns.Knows,
-- an unanswered question counts as no).
function ns.Learned(name)
    if not (C_Spell and C_Spell.GetSpellInfo) then return InBook(name) == true or ns.GameName(name) ~= nil end
    local ok, info = pcall(C_Spell.GetSpellInfo, name)
    if ok and type(info) == "table" and info.spellID and KnownByID(info.spellID) then return true end
    return InBook(name) == true or ns.GameName(name) ~= nil
end

-- Talent points in each tree, from the trait system, the way Forever's own
-- talent frame draws its tree headers (Blizzard_PlayerSpells/Camelot,
-- ClassTalentsFrameMixin:RefreshTreeHeaders, build 70862): the class tree's
-- groups are the three talent trees, and each group's first currency says
-- how many points are spent in it.
local function TraitPoints()
    if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits and C_Traits.GetConfigInfo
        and C_Traits.GetGroupDisplayInfoByTreeID and C_Traits.GetGroupCurrencyInfo) then return nil end
    local ok, points, names = pcall(function()
        local configID = C_ClassTalents.GetActiveConfigID()
        if not configID and C_SpecializationInfo and C_SpecializationInfo.GetCombatConfigIDForSpecGroup
            and C_SpecializationInfo.GetActiveSpecGroup then
            configID = C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup())
        end
        if not configID then return nil end
        local config = C_Traits.GetConfigInfo(configID)
        local treeID = config and config.treeIDs and config.treeIDs[1]
        if not treeID then return nil end
        local displays = C_Traits.GetGroupDisplayInfoByTreeID(treeID)
        if type(displays) ~= "table" or #displays == 0 then return nil end
        local ids = {}
        for _, display in ipairs(displays) do ids[#ids + 1] = display.groupID end
        local infos = C_Traits.GetGroupCurrencyInfo(configID, ids) or {}
        local spent, labels = {}, {}
        for index, display in ipairs(displays) do
            spent[index] = 0
            labels[index] = display.displayName
            for _, info in ipairs(infos) do
                if info.traitNodeGroupID == display.groupID and info.currencyInfos and info.currencyInfos[1] then
                    spent[index] = tonumber(info.currencyInfos[1].spent) or 0
                end
            end
        end
        return spent, labels
    end)
    if ok and points then return points, names end
end

-- Talent points spent in each tree, in the game's order, with each tree's
-- name where the game gives one. Nil if this client reports neither way.
-- The trait system first (Forever); then the classic talent functions,
-- which Forever no longer has but older clients do, in either layout:
-- (name, icon, points, ...) or (id, name, description, icon, points, ...).
function ns.TalentPoints()
    local points, names = TraitPoints()
    if points then return points, names end
    if type(GetNumTalentTabs) ~= "function" or type(GetTalentTabInfo) ~= "function" then return nil end
    local ok, count = pcall(GetNumTalentTabs)
    if not ok or type(count) ~= "number" or count < 1 then return nil end
    local points, names = {}, {}
    for tab = 1, count do
        local ok2, a, b, c, d, e = pcall(GetTalentTabInfo, tab)
        if not ok2 then return nil end
        local spent, name
        if type(a) == "number" then spent, name = e, b else spent, name = c, a end
        points[tab] = type(spent) == "number" and spent or 0
        names[tab] = type(name) == "string" and name or nil
    end
    return points, names
end

-- The character's class and spec ID, and how the spec was found:
--   "game"          a specialization the game reports (and MacroKit has macros for)
--   "talent points" the tree with the most points (Forever: classic talent trees)
--   "talent spell"  a talent spell only one tree gives, if points cannot be read
-- The spec is nil while none of these says.
function ns.ClassAndSpec()
    local _, class = UnitClass("player")
    local set = ns.SETS[class]
    local specs = set and set.specs or {}
    if type(GetSpecialization) == "function" and type(GetSpecializationInfo) == "function" then
        local ok, index = pcall(GetSpecialization)
        if ok and type(index) == "number" and index > 0 then
            local ok2, id = pcall(GetSpecializationInfo, index)
            if ok2 and type(id) == "number" and specs[id] then return class, id, "game" end
        end
    end
    if set and set.order and #set.order > 0 then
        local points, names = ns.TalentPoints()
        if points then
            local best, most = nil, 0
            for tab, spent in ipairs(points) do
                if spent > most then best, most = tab, spent end
            end
            if best then
                -- The tree's name decides when it matches one of the class's;
                -- otherwise its position does.
                local name = names and names[best]
                if type(name) == "string" and set.names then
                    for id, specName in pairs(set.names) do
                        if specName:lower() == name:lower() or specName:lower():find(name:lower(), 1, true) == 1 then
                            return class, id, "talent points"
                        end
                    end
                end
                if set.order[best] then return class, set.order[best], "talent points" end
            end
        end
    end
    if set and set.treeSpells then
        for _, id in ipairs(set.order or {}) do
            for _, spell in ipairs(set.treeSpells[id] or {}) do
                if ns.Learned(spell) then return class, id, "talent spell" end
            end
        end
    end
    return class, nil
end

local BUFF_NAME = "Missing Buff"

-- Macros MacroKit added for a spec the character is no longer: still in the
-- macro list, but no longer among the macros wanted now.
function ns.StaleMacros()
    local class = ns.ClassAndSpec()
    local set = ns.SETS[class]
    if not set or not set.specs or not ns.char then return {} end
    local wanted = {}
    for _, macro in ipairs(ns.Wanted() or {}) do wanted[macro.name] = true end
    local stale = {}
    for _, id in ipairs(set.order or {}) do
        for _, macro in ipairs(set.specs[id] or {}) do
            if ns.char.made[macro.name] and not wanted[macro.name] and ns.Exists(macro.name) then
                stale[#stale + 1] = macro.name
            end
        end
    end
    table.sort(stale)
    return stale
end

-- Deletes the macros MacroKit added for the old spec.
function ns.ClearStale()
    if InCombatLockdown() then
        ns.Print("Macros cannot be removed in combat.")
        return
    end
    local stale = ns.StaleMacros()
    for _, name in ipairs(stale) do
        pcall(DeleteMacro, GetMacroIndexByName(name))
        ns.char.made[name] = nil
    end
    if #stale > 0 then
        ns.Print("Cleared " .. #stale .. " macro" .. (#stale > 1 and "s" or "") .. " from your old spec: " .. table.concat(stale, ", ") .. ".")
    else
        ns.Print("There are no macros from an old spec to clear.")
    end
    ns.RefreshWindow()
end

-- Macros left from a character of another class. Make a new character with
-- the name of a deleted one and the game hands it the old one's macros: a
-- level 1 warrior starting with fourteen paladin macros, none of them able
-- to cast anything, and 14 of the 18 slots gone (Dec 2026).
-- Only ones that are surely that: a macro in this character's own list,
-- with a name from another class's kit, casting spells and every one of
-- them another class's.
local function AllSpells(line)
    local rest = line:match("^/cast%s+(.+)$")
    if not rest then return {} end
    local spells = {}
    for part in rest:gsub("%b[]", ""):gmatch("[^;]+") do
        local spell = Plain(part:gsub("^%s*!", ""))
        if spell ~= "" then spells[#spells + 1] = spell end
    end
    return spells
end
local kitNames, kitSpells   -- class -> { name = true }, class -> { plain spell = true }
local function Kits()
    if kitNames then return end
    kitNames, kitSpells = {}, {}
    for class, set in pairs(ns.SETS or {}) do
        local names, spells = {}, {}
        local function Add(list)
            for _, macro in ipairs(list or {}) do
                names[macro.name] = true
                for _, spell in ipairs(macro.spells or {}) do spells[Plain(spell)] = true end
                for line in tostring(macro.body or ""):gmatch("[^\n]+") do
                    for _, spell in ipairs(AllSpells(line)) do spells[spell] = true end
                end
            end
        end
        Add(set.shared)
        for _, list in pairs(set.specs or {}) do Add(list) end
        kitNames[class], kitSpells[class] = names, spells
    end
end
-- { { index, name }, ... }
function ns.LeftoverMacros()
    local found = {}
    local class = select(2, UnitClass("player"))
    if type(GetMacroInfo) ~= "function" or not (ns.SETS and ns.SETS[class]) then return found end
    Kits()
    local names, others = { [BUFF_NAME] = true }, {}
    for other in pairs(kitNames) do
        if other ~= class then
            for name in pairs(kitNames[other]) do names[name] = true end
            for spell in pairs(kitSpells[other]) do others[spell] = true end
        end
    end
    local first = (MAX_ACCOUNT_MACROS or 120) + 1
    for index = first, first + (MAX_CHARACTER_MACROS or 18) - 1 do
        local ok, name, _, body = pcall(GetMacroInfo, index)
        if ok and type(name) == "string" and type(body) == "string" and names[name] then
            local casts, foreign = 0, 0
            for line in body:gmatch("[^\r\n]+") do
                for _, spell in ipairs(AllSpells(line)) do
                    casts = casts + 1
                    if others[spell] and not kitSpells[class][spell] then foreign = foreign + 1 end
                end
            end
            if casts > 0 and casts == foreign then found[#found + 1] = { index = index, name = name } end
        end
    end
    return found
end

function ns.ClearLeftovers()
    if InCombatLockdown() then
        ns.Print("Macros cannot be removed in combat.")
        return
    end
    local found, gone = ns.LeftoverMacros(), {}
    -- From the last: deleting one moves the ones after it up.
    for at = #found, 1, -1 do
        if pcall(DeleteMacro, found[at].index) then
            table.insert(gone, 1, found[at].name)
            ns.char.made[found[at].name], ns.char.written[found[at].name] = nil, nil
        end
    end
    if #gone > 0 then
        ns.Print(("Cleared %d macro%s for another class: %s."):format(#gone, #gone > 1 and "s" or "", table.concat(gone, ", ")))
    end
    ns.RefreshWindow()
    if #gone > 0 and ns.ScheduleCheck then ns.ScheduleCheck(true) end
end

-- Says what the game reports about talents, to check spec detection.
function ns.ListTalents()
    local class, spec, how = ns.ClassAndSpec()
    local set = ns.SETS[class]
    local points, names = ns.TalentPoints()
    if points then
        local parts = {}
        for tab, spent in ipairs(points) do
            parts[#parts + 1] = (names and names[tab] or ("tree " .. tab)) .. " " .. spent
        end
        ns.Print("Talent points: " .. table.concat(parts, ", ") .. ".")
    else
        ns.Print("This client does not report talent points to addons.")
    end
    local group, groups
    if C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup then
        local ok, value = pcall(C_SpecializationInfo.GetActiveSpecGroup)
        if ok then group = value end
        if type(GetNumSpecGroups) == "function" then
            local ok2, count = pcall(GetNumSpecGroups)
            if ok2 then groups = count end
        end
    elseif type(GetActiveTalentGroup) == "function" then
        local ok, value = pcall(GetActiveTalentGroup)
        if ok then group = value end
        if type(GetNumTalentGroups) == "function" then
            local ok2, count = pcall(GetNumTalentGroups)
            if ok2 then groups = count end
        end
    end
    if group then ns.Print("Active talent set: " .. tostring(group) .. (groups and (" of " .. groups) or "") .. ".") end
    ns.Print("Spec: " .. (spec and ns.SpecName(class, spec) or "none yet") .. (how and (" (from " .. how .. ")") or "") .. ".")
end

-- The spec whose macros to use: the one worked out from the game or the
-- talents, else the one picked in the window's menu. Nil: shared only.
function ns.ActiveSpec()
    local class, spec = ns.ClassAndSpec()
    if spec then return spec end
    local set = ns.SETS[class]
    local view = ns.char and ns.char.view
    if set and set.specs and type(view) == "number" and set.specs[view] then return view end
end

-- The class's name as the game shows it, and the spec's name, for the
-- window's title. Either may be nil.
function ns.ClassAndSpecNames()
    local className = UnitClass("player")
    local specName
    if type(GetSpecialization) == "function" and type(GetSpecializationInfo) == "function" then
        local ok, index = pcall(GetSpecialization)
        if ok and type(index) == "number" and index > 0 then
            local ok2, _, name = pcall(GetSpecializationInfo, index)
            if ok2 and type(name) == "string" then specName = name end
        end
    end
    return className, specName
end

-- The macros for this character: the class's shared ones, then the spec's.
-- If the spec is unknown, every spec's macros are offered and the spell
-- check keeps out the ones this character cannot use.
function ns.Wanted()
    local class = ns.ClassAndSpec()
    local spec = ns.ActiveSpec()
    local set = ns.SETS[class]
    if not set then return nil, class, spec end
    local list, seen = {}, {}
    local function Add(macros)
        for _, macro in ipairs(macros or {}) do
            if not seen[macro.name] then
                seen[macro.name] = true
                list[#list + 1] = macro
            end
        end
    end
    Add(set.shared)
    local specs = set.specs or {}
    if spec and specs[spec] then Add(specs[spec]) end
    Add({ ns.BUFF_MACRO })
    return list, class, spec
end

-- A spec's name: the client's, else the one in Data.lua.
function ns.SpecName(class, id)
    if type(GetSpecializationInfoByID) == "function" then
        local ok, _, name = pcall(GetSpecializationInfoByID, id)
        if ok and type(name) == "string" then return name end
    end
    local set = ns.SETS[class]
    return set and set.names and set.names[id] or tostring(id)
end

-- The choices for the window's spec menu: "Every spec" (the macros all
-- specs share) and each spec, as { key =, label = } with key "shared" or a
-- spec ID. Also returns the choice to start on: the character's own spec,
-- or "shared" before one is chosen. Nil for a class without macros.
function ns.SpecChoices()
    local class, spec = ns.ClassAndSpec()
    local set = ns.SETS[class]
    -- A class whose macros are all shared (every class in Forever, which
    -- has no specializations) gets no menu.
    if not set or not set.order or #set.order == 0 then return nil end
    local choices = { { key = "shared", label = "Every spec" } }
    for _, id in ipairs(set.order) do
        local label = ns.SpecName(class, id)
        if id == spec then label = label .. " (yours)" end
        choices[#choices + 1] = { key = id, label = label }
    end
    return choices, spec or "shared"
end

-- What the window lists for a view: "shared" for the macros every spec
-- has, or a spec ID for those plus that spec's own. Nil means the
-- character's own spec, or "shared" before one is chosen.
function ns.WindowList(view)
    local class, spec = ns.ClassAndSpec()
    local set = ns.SETS[class]
    if not set then return nil, class end
    view = view or spec or "shared"
    local specs = set.specs or {}
    if view ~= "shared" and not specs[view] then view = "shared" end
    local list, seen = {}, {}
    local function Add(macros)
        for _, macro in ipairs(macros or {}) do
            if not seen[macro.name] then
                seen[macro.name] = true
                list[#list + 1] = macro
            end
        end
    end
    Add(set.shared)
    if view ~= "shared" then Add(specs[view]) end
    Add({ ns.BUFF_MACRO })
    return list, class, view
end

-- Prints the character's spec and every spell in its spellbook, to check
-- the spell names in Data.lua against this client.
function ns.ListSpells()
    local class, spec = ns.ClassAndSpec()
    local count = "?"
    if type(GetNumSpecializations) == "function" then
        local ok, n = pcall(GetNumSpecializations)
        if ok then count = tostring(n) end
    end
    ns.Print(("Class %s, spec %s (the game offers %s specs)."):format(tostring(class), tostring(spec or "none chosen"), count))
    local names = {}
    local ok = pcall(function()
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
        for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
            if info and not info.shouldHide then
                for index = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                    local name = C_SpellBook.GetSpellBookItemName(index, bank)
                    if name then names[#names + 1] = name end
                end
            end
        end
    end)
    if not ok or #names == 0 then
        ns.Print("Could not read the spellbook on this client.")
        return
    end
    ns.Print(#names .. " spells: " .. table.concat(names, ", "))
    local renamed = {}
    for name, actual in pairs(ns.char and ns.char.renamed or {}) do renamed[#renamed + 1] = name .. " = " .. actual end
    table.sort(renamed)
    if #renamed > 0 then ns.Print("Spell names matched to your spellbook: " .. table.concat(renamed, ", ") .. ".") end
end

local function Exists(name)
    local ok, index = pcall(GetMacroIndexByName, name)
    return ok and type(index) == "number" and index > 0
end
ns.Exists = Exists

local function FreeSlots()
    local max = MAX_CHARACTER_MACROS or 18
    local ok, _, perCharacter = pcall(GetNumMacros)
    if not ok or type(perCharacter) ~= "number" then return max end
    return max - perCharacter
end
ns.FreeSlots = FreeSlots
ns.RESERVE = RESERVE

-- "Missing Buff": one macro that casts whatever the missing-buffs row
-- (Buffs.lua) would cast first, rewritten out of combat as buffs come and
-- go, so one controller button does all the buffing. It needs no spell of
-- its own, so it is only added when asked, never by adding by itself.
local BUFF_MACRO = "Missing Buff"
ns.BUFF_DONE_ICON = "Spell_Holy_WordFortitude"   -- shown while no buff is missing
ns.BUFF_MACRO = {
    name = BUFF_MACRO,
    desc = "Casts the first buff or tracking you are missing",
    how = "Casts whatever the missing-buffs row would cast first: press it again for the next one. "
        .. "MacroKit rewrites it out of combat as your buffs come and go. Needs the missing-buffs row switched on.",
    spells = {},
    manual = true,
    icon = ns.BUFF_DONE_ICON,   -- in the window; the macro itself shows the buff it casts
    body = '/run print("MacroKit: no buffs missing")',
}
-- wanted: the missing buffs if already worked out (saves doing it twice).
-- Also returns the missing buff it casts, or nil when nothing is missing.
function ns.BuffMacroBody(wanted)
    local body, missing
    if ns.db and ns.db.buffReminder == false then
        body = '/run print("MacroKit: Missing Buff needs the missing-buffs row on (/macrokit buffs)")'
    else
        local first = (wanted or (ns.MissingBuffs and ns.MissingBuffs()) or {})[1]
        -- 0.32.1: with nothing missing it casts the buff that runs out
        -- first, not a "no buffs missing" line. A macro can't be changed in
        -- a fight, so one that drops mid-fight (a priest's Inner Fire, 26
        -- Dec 2026) used to get the line, and the press did nothing.
        local soonest = not (first and first.spell) and ns.SoonestBuff and ns.SoonestBuff()
        if first and first.spell then
            missing = first.spell
            body = "#showtooltip\n/cast [@player] " .. missing
        elseif soonest then
            body = "#showtooltip\n/cast [@player] " .. soonest
        else
            body = '/run print("MacroKit: no buffs missing")'
        end
    end
    ns.BUFF_MACRO.body = body
    return body, missing
end

-- The first spell a macro needs that this character does not know.
local function MissingSpell(macro)
    for _, spell in ipairs(macro.spells or {}) do
        if not ns.Knows(spell) then return spell end
    end
end

-- Where a macro stands for this character: "have" (in the macro list),
-- "needs" (a spell it uses is not learned yet; also returns that spell) or
-- "ready" (can be added).
function ns.Status(macro)
    if Exists(macro.name) then return "have" end
    local missing = MissingSpell(macro)
    if missing then return "needs", missing end
    return "ready"
end

-- Why this character can do without a macro (Data.lua's extras), or nil.
function ns.ExtraWhy(name)
    local set = ns.SETS[ns.ClassAndSpec()]
    local extra = set and set.extras and set.extras[name]
    if not extra or (extra.till and ns.Learned(extra.till)) then return nil end
    if not extra.cast then return extra.why end
    -- Only while the macro that does it is in your macros, or can be added
    -- and you didn't remove it, and really casts the spell: its text goes
    -- by your level, talents and your own changes.
    local spell = ns.GameName(extra.cast) or extra.cast
    for _, macro in ipairs(ns.Wanted() or {}) do
        local does = macro.name == extra.by or (not extra.by and macro.name:find(" Rotation$") ~= nil)
        if does and macro.name ~= name then
            local status, body = ns.Status(macro), nil
            if status == "have" then
                local ok, _, _, text = pcall(GetMacroInfo, GetMacroIndexByName(macro.name))
                body = ok and type(text) == "string" and text or nil
            elseif status == "ready" and not ns.char.skipped[macro.name] then
                body = ns.BodyFor(macro)
            end
            if body and (body:find(extra.cast, 1, true) or body:find(spell, 1, true)) then
                return extra.why or (macro.name .. " already does this")
            end
        end
    end
    return nil
end

-- Adds a single macro, from the window. Returns whether it was added.
function ns.AddOne(macro)
    if InCombatLockdown() then
        ns.Print("Macros cannot be added in combat.")
        return false
    end
    if ns.Status(macro) ~= "ready" then return false end
    if FreeSlots() <= 0 then
        ns.Print("Your character macros are full, so " .. macro.name .. " was not added.")
        return false
    end
    local body = macro == ns.BUFF_MACRO and ns.BuffMacroBody() or ns.BodyFor(macro)
    local icon = macro.icon or ICON
    if macro == ns.BUFF_MACRO then
        icon = select(2, ns.BuffMacroBody()) and ICON or ns.BUFF_DONE_ICON
        ns.char.buffIcon = icon == ICON and "dynamic" or "fixed"
    end
    local ok, index = pcall(CreateMacro, macro.name, icon, body, true)
    if not ok and macro.icon then ok, index = pcall(CreateMacro, macro.name, ICON, body, true) end
    if ok and index then
        ns.char.made[macro.name] = true
        ns.char.written[macro.name] = body
        ns.char.skipped[macro.name] = nil
        if macro == ns.BUFF_MACRO then ns.UpdateBuffMacro() end
        ns.Print("Added " .. macro.name .. ". Click To bar to put it on your action bar, or drag it there.")
        ns.RefreshWindow()
        return true
    end
    ns.Print("The game would not create " .. macro.name .. ".")
    return false
end

-- Adds the macros this character is missing. With quiet, says nothing
-- unless something was added. With auto (adding by itself), it keeps
-- RESERVE character slots free and leaves Missing Buff for the window.
function ns.Install(quiet, auto)
    if InCombatLockdown() then
        ns.pending = true
        ns.Print("Your macros will be added when combat ends.")
        return
    end
    local list = ns.Wanted()
    if not list then
        if not quiet then ns.Print("There are no macros for your class yet.") end
        return
    end
    local added, kept, unknown, noRoom, failed = {}, {}, {}, {}, {}
    local free = FreeSlots()
    if auto then free = free - RESERVE end
    for _, macro in ipairs(list) do
        local missing = MissingSpell(macro)
        if macro.extra or ns.char.skipped[macro.name] or (auto and macro.manual) or ns.ExtraWhy(macro.name) then
            -- Only added when asked, one at a time: a controller version, an
            -- extra you can do without, or
            -- one you removed (Add all and adding by itself leave it out).
        elseif Exists(macro.name) then
            kept[#kept + 1] = macro.name
        elseif missing then
            unknown[#unknown + 1] = macro.name .. " (" .. missing .. ")"
        elseif free <= 0 then
            noRoom[#noRoom + 1] = macro.name
        else
            local body = macro == ns.BUFF_MACRO and ns.BuffMacroBody() or ns.BodyFor(macro)
            local ok, index = pcall(CreateMacro, macro.name, macro.icon or ICON, body, true)
            if not ok and macro.icon then ok, index = pcall(CreateMacro, macro.name, ICON, body, true) end
            if ok and index then
                added[#added + 1] = macro.name
                if macro == ns.BUFF_MACRO then ns.char.buffIcon = nil end
                ns.char.made[macro.name] = true
                ns.char.written[macro.name] = body
                free = free - 1
            else
                failed[#failed + 1] = macro.name
            end
        end
    end

    -- Held back to keep slots free: said once for each new set of names.
    if auto then
        if #noRoom > 0 then
            local key = table.concat(noRoom, ",")
            if ns.char.heldForRoom ~= key then
                ns.char.heldForRoom = key
                ns.Print(("Stopped adding macros by itself, to keep %d character macro slots free for your own. "
                    .. "Add these from /macrokit if you want them: %s."):format(RESERVE, table.concat(noRoom, ", ")))
            end
            noRoom = {}
        else
            ns.char.heldForRoom = nil
        end
    end
    if #added > 0 then
        ns.RefreshWindow()
        ns.Print("Added " .. #added .. (#added == 1 and " macro: " or " macros: ") .. table.concat(added, ", ") .. (#added == 1 and ". Put it" or ". Put them") .. " on your bars with To bar in /macrokit, or drag them.")
    elseif not quiet then
        ns.Print("No new macros to add.")
    end
    if quiet and #added == 0 then return added end
    if #kept > 0 and not quiet then
        ns.Print("Already have: " .. table.concat(kept, ", ") .. ".")
    end
    -- After adding by itself (a level or training), the not-yet list is
    -- left out: it was the same long list each time.
    if #unknown > 0 and not (quiet and #added > 0) then
        ns.Print("Not added yet, spell not known: " .. table.concat(unknown, ", ") .. ". They are ready once you learn the spell.")
    end
    if #noRoom > 0 then
        ns.Print("No room for: " .. table.concat(noRoom, ", ") .. ". Your character macros are full.")
    end
    if #failed > 0 then
        ns.Print("The game would not create: " .. table.concat(failed, ", ") .. ".")
    end
    return added
end

-- Lines 0.8.0 added to the attack macros. A macro body without them is
-- what that macro was before.
local ADDED_LINES = {
    ["/startattack [harm,nodead]"] = true,
    ["/startattack [nostealth,harm,nodead]"] = true,
    ["/cast [harm,nodead] !Auto Shot"] = true,
    -- 0.10.0-0.10.1 (removed in 0.10.2): casters shot a wand when one was
    -- equipped. Kept here so those macros go back to plain /startattack.
    ["/startattack [harm,nodead,noequipped:Wands]"] = true,
    ["/cast [harm,nodead,equipped:Wands] !Shoot"] = true,
}

local function Clean(body)
    return ((body or ""):gsub("\r", ""):gsub("%s+$", ""))
end

-- The same fingerprint as tools/old_bodies.py (djb2 under 2^32).
local function Fingerprint(text)
    local h = 5381
    for i = 1, #text do h = (h * 33 + text:byte(i)) % 4294967296 end
    return h
end

-- Whether a macro's text is one an earlier MacroKit gave it (OldBodies.lua),
-- with spell names put back the way Data.lua spells them (Call Magnus is
-- Call Pet there).
function ns.IsOldBody(name, current)
    local prints = ns.OLD_BODIES and ns.OLD_BODIES[name]
    if type(prints) ~= "table" or type(current) ~= "string" then return false end
    local text = Clean(current)
    for from, to in pairs(ns.char and ns.char.renamed or {}) do
        if type(from) == "string" and type(to) == "string" and to ~= "" then
            local plain = to:gsub("(%W)", "%%%1")
            text = text:gsub(plain, (from:gsub("%%", "%%%%")))
        end
    end
    local want = Fingerprint(text)
    for _, p in ipairs(prints) do
        if p == want then return true end
    end
    return false
end

local function Before080(body)
    local kept = {}
    for line in (Clean(body) .. "\n"):gmatch("(.-)\n") do
        if not ADDED_LINES[line] then kept[#kept + 1] = line end
    end
    return table.concat(kept, "\n")
end

-- 0.31.0: MacroKit's own macros it no longer offers (Shot or Stab, folded
-- into Melee in 0.30.0), known by the text an earlier version gave them, are
-- removed by themselves when they're on none of your bars. One still on a
-- bar is left for you (the window lists it to remove). Macros you wrote, and
-- macros for this class's other specs, are never touched here.
function ns.TidyRetired()
    if InCombatLockdown() or not ns.char or type(DeleteMacro) ~= "function" then return {} end
    local set = ns.SETS[(ns.ClassAndSpec())]
    if not set then return {} end
    local current = { [BUFF_NAME] = true }
    local function Note(list)
        for _, macro in ipairs(list or {}) do
            current[macro.name] = true
            if macro.oldName then current[macro.oldName] = true end
        end
    end
    Note(set.shared)
    for _, list in pairs(set.specs or {}) do Note(list) end
    local onBars = ns.MacrosOnBars and ns.MacrosOnBars() or {}
    local first = (MAX_ACCOUNT_MACROS or 120) + 1
    local found = {}
    for index = first + (MAX_CHARACTER_MACROS or 18) - 1, first, -1 do
        local ok, name, _, body = pcall(GetMacroInfo, index)
        if ok and type(name) == "string" and not current[name] and ns.IsOldBody(name, body) then
            local okKey, key = pcall(GetBindingKey, "MACRO " .. name)
            if onBars[name] or (okKey and key) then
                ns.retiredOnBars = ns.retiredOnBars or {}
                if not ns.retiredOnBars[name] then
                    ns.Print(name .. " is an old MacroKit macro it no longer offers. Take it off your bar and MacroKit removes it; /macrokit shows what replaced it.")
                end
                ns.retiredOnBars[name] = true
            elseif pcall(DeleteMacro, index) then
                ns.char.made[name], ns.char.written[name] = nil, nil
                found[#found + 1] = name
            end
        end
    end
    table.sort(found)
    if #found > 0 then
        ns.Print("Removed " .. #found .. " old MacroKit macro" .. (#found > 1 and "s" or "") .. " that " .. (#found > 1 and "are" or "is")
            .. " no longer part of it and on none of your bars: " .. table.concat(found, ", ") .. ".")
    end
    return found
end

-- 0.32.9: the game can put back an older copy of a macro at login (a shaman,
-- 27 Dec 2026: Shaman Rotation went back to its level 3 text, and MacroKit
-- took that for the player's own change and stopped updating it). So the
-- texts MacroKit gave a macro before are kept, and known again.
local PAST_KEPT = 20
local function KeepPast(name, text)
    if type(text) ~= "string" then return end
    local char = ns.char
    char.past = char.past or {}
    local list = char.past[name] or {}
    for _, old in ipairs(list) do if old == Clean(text) then return end end
    list[#list + 1] = Clean(text)
    while #list > PAST_KEPT do table.remove(list, 1) end
    char.past[name] = list
end

local function IsPast(name, current)
    for _, old in ipairs(ns.char.past and ns.char.past[name] or {}) do
        if old == Clean(current) then return true end
    end
    return false
end

-- Whether a rotation's text is what its recipe writes for someone who knows
-- only the spells it names: MacroKit's own, from a lower level. (The
-- #showtooltip line isn't compared.)
function ns.IsEarlierRotation(macro, current)
    if not macro.rotation or type(current) ~= "string" then return false end
    local function NoTip(text) return (Clean(text):gsub("^#showtooltip[^\n]*\n", "")) end
    local text = NoTip(current)
    local function Named(spell)
        return text:find(ns.GameName(spell) or spell, 1, true) ~= nil or text:find(spell, 1, true) ~= nil
    end
    local set = ns.SETS[(ns.ClassAndSpec())]
    local specs = { false }
    for _, id in ipairs(set and set.order or {}) do specs[#specs + 1] = id end
    -- was: the recipes earlier versions had.
    local tries = {}
    for _, recipe in ipairs({ macro.rotation, unpack(macro.rotation.was or {}) }) do
        for _, id in ipairs(specs) do
            for _, wand in ipairs({ false, true }) do tries[#tries + 1] = { recipe = recipe, spec = id or nil, wand = wand } end
        end
    end
    for _, try in ipairs(tries) do
        local body = ns.RotationBody(try.recipe, Named, try.spec, nil, try.wand)
        for _, spell in ipairs(macro.spells or {}) do
            local actual = ns.GameName(spell)
            if actual and actual ~= spell then
                body = body:gsub(spell:gsub("%p", "%%%0"), (actual:gsub("%%", "%%%%")))
            end
        end
        if NoTip(body) == text then return true end
    end
    return false
end

-- Brings the macros MacroKit added up to date with this version's Data.lua,
-- so an improvement in a later version reaches macros added before it.
-- Runs when you log in and after levelling, training or a respec. A macro
-- is only rewritten while it still has exactly the text MacroKit last gave
-- it (ns.char.written, kept since 0.11.8), or is the same macro as before
-- the auto-attack lines of 0.8.0; one the player has changed is left alone.
-- Not in combat: the game does not allow it. Returns the names it updated.
--
-- refresh: a spell or a new rank of one was just learned. The game keeps
-- using what a macro meant when it last read it (a /castsequence keeps the
-- old rank and stops moving on) until the macro is saved again or the game
-- reloads, so every MacroKit macro is saved again as it is, once.
function ns.UpgradeMacros(refresh)
    if InCombatLockdown() or not ns.char or type(EditMacro) ~= "function" then return {} end
    ns.refreshed = 0
    local class = ns.ClassAndSpec()
    local set = ns.SETS[class]
    if not set then return {} end
    local updated, rewritten = {}, {}
    -- Controller versions made under their old numbered name get their own
    -- name; the macro keeps its place on your bars.
    local function Rename(macro)
        local old = macro.oldName
        if not old or not ns.char.made[old] then return end
        local okOld, index = pcall(GetMacroIndexByName, old)
        local okNew, taken = pcall(GetMacroIndexByName, macro.name)
        if not okOld or type(index) ~= "number" or index == 0 or not okNew or (type(taken) == "number" and taken ~= 0) then return end
        if pcall(EditMacro, index, macro.name) then
            ns.char.made[macro.name], ns.char.made[old] = true, nil
            ns.char.written[macro.name], ns.char.written[old] = ns.char.written[old], nil
            ns.char.skipped[macro.name], ns.char.skipped[old] = ns.char.skipped[old], nil
            updated[#updated + 1] = old .. " (now " .. macro.name .. ")"
        end
    end
    for _, macro in ipairs(set.shared or {}) do Rename(macro) end
    for _, list in pairs(set.specs or {}) do
        for _, macro in ipairs(list) do Rename(macro) end
    end
    local function Check(macro)
        local okIndex, index = pcall(GetMacroIndexByName, macro.name)
        if not okIndex or type(index) ~= "number" or index == 0 then return end
        local okInfo, _, _, current = pcall(GetMacroInfo, index)
        if not okInfo or type(current) ~= "string" then return end
        local body = ns.BodyFor(macro)       -- with spell names as this character's spellbook has them
        local wanted = Clean(body)
        -- 0.31.0: a macro of MacroKit's whose record was lost (an older
        -- save, another PC) is known by its text: today's, or one an earlier
        -- version gave it. Taken back, so it improves again; one you wrote
        -- yourself matches neither and is left alone.
        if not ns.char.made[macro.name] then
            if Clean(current) ~= wanted and not ns.IsOldBody(macro.name, current) then return end
            ns.char.made[macro.name] = true
            ns.char.written[macro.name] = current
            ns.adopted = (ns.adopted or 0) + 1
        end
        if Clean(current) == wanted then
            -- Already current: remembered as what MacroKit wrote (macros
            -- added before 0.11.8 have no record until now).
            ns.char.written[macro.name] = body
            if macro.rotation then
                ns.char.pastLooked = ns.char.pastLooked or {}
                ns.char.pastLooked[macro.name] = true
            end
            if refresh and pcall(EditMacro, index, nil, nil, current) then ns.refreshed = ns.refreshed + 1 end
            return
        end
        -- Only a spell's name differs from the spellbook's: corrected
        -- quietly, nothing for the player to read.
        if body ~= macro.body and Clean(current) == Clean(macro.body) then
            if pcall(EditMacro, index, nil, nil, body) then ns.char.written[macro.name] = body end
            return
        end
        local written = ns.char.written[macro.name]
        -- Still exactly as MacroKit last wrote it, or the same macro apart
        -- from the auto-attack lines MacroKit adds (0.7.0, or 0.8.0 with a
        -- hunter's !Auto Shot): bring it up to date.
        local untouched = (written and Clean(current) == Clean(written)) or Before080(current) == Before080(wanted)
        -- An older text of MacroKit's own, put back by the game. The recipe
        -- is only asked once per macro, for texts from before they were
        -- kept: after that, a spell you take out of it stays out.
        ns.char.pastLooked = ns.char.pastLooked or {}
        local restored = not untouched and (IsPast(macro.name, current)
            or (not ns.char.pastLooked[macro.name] and ns.IsEarlierRotation(macro, current)))
        untouched = untouched or restored
        ns.char.pastLooked[macro.name] = true
        if untouched and pcall(EditMacro, index, nil, nil, body) then
            KeepPast(macro.name, current)
            if written and Clean(written) ~= wanted then KeepPast(macro.name, written) end
            ns.char.written[macro.name] = body
            if ns.char.editedNoted then ns.char.editedNoted[macro.name] = nil end
            if macro.rotation or macro.learnedOnly then rewritten[#rewritten + 1] = macro.name else updated[#updated + 1] = macro.name end
        elseif untouched and not (InCombatLockdown and InCombatLockdown()) then
            ns.Print("Couldn't rewrite " .. macro.name .. " just now. MacroKit tries again after your next level, training or /reload.")
        elseif macro.rotation and Clean(current) ~= Clean(body) and not (ns.char.editedNoted or {})[macro.name] then
            -- Told once: a rotation the player changed falls behind as they
            -- level, silently otherwise.
            ns.char.editedNoted = ns.char.editedNoted or {}
            ns.char.editedNoted[macro.name] = true
            ns.Print("You changed " .. macro.name .. " yourself, so MacroKit leaves it as it is and stops rewriting it as you level. To get the updates again, delete it in /macro and add it again in /macrokit.")
            if refresh then pcall(EditMacro, index, nil, nil, current) end
        elseif refresh and pcall(EditMacro, index, nil, nil, current) then
            -- One you changed yourself: saved again exactly as you wrote it.
            ns.refreshed = ns.refreshed + 1
        end
    end
    for _, macro in ipairs(set.shared or {}) do Check(macro) end
    for _, list in pairs(set.specs or {}) do
        for _, macro in ipairs(list) do Check(macro) end
    end
    table.sort(updated)
    if #rewritten > 0 then
        ns.Print("Rewrote " .. table.concat(rewritten, ", ") .. " for the spells you know now.")
    end
    if #updated > 0 then
        ns.Print("Brought " .. #updated .. " of your MacroKit macros up to date with this version: "
            .. table.concat(updated, ", ") .. ".")
    end
    ns.TidyRetired()
    return updated
end

-- Keeps Missing Buff casting the first missing buff. Out of combat only
-- (the game does not allow macro changes in a fight), and only while it is
-- the macro MacroKit added.
function ns.UpdateBuffMacro(wanted)
    if InCombatLockdown() or not ns.char then return end
    if not ns.char.made[BUFF_MACRO] or type(EditMacro) ~= "function" then ns.BuffLook(nil); return end
    local okIndex, index = pcall(GetMacroIndexByName, BUFF_MACRO)
    if not okIndex or type(index) ~= "number" or index == 0 then ns.BuffLook(nil); return end
    local body, missing = ns.BuffMacroBody(wanted)
    -- Gray with nothing missing, glowing with something (Dim.lua). By what
    -- is missing, not by the text: with nothing missing it still casts the
    -- buff that runs out first, for one that drops in a fight.
    ns.BuffLook(missing or false)
    -- Nothing missing: a fixed icon (all buffed), else the question mark
    -- so the button shows the buff it casts.
    local kind = missing and "dynamic" or "fixed"
    local icon = ns.char.buffIcon ~= kind and (kind == "fixed" and ns.BUFF_DONE_ICON or ICON) or nil
    local okInfo, _, _, current = pcall(GetMacroInfo, index)
    if not icon and okInfo and type(current) == "string" and Clean(current) == Clean(body) then return end
    if pcall(EditMacro, index, nil, icon, body) then
        ns.char.written[BUFF_MACRO] = body
        ns.char.buffIcon = kind
    end
end

-- Deletes the macros MacroKit added. Any you made yourself stay.
function ns.Remove()
    if InCombatLockdown() then
        ns.Print("Macros cannot be removed in combat.")
        return
    end
    local removed = {}
    for name in pairs(ns.char.made) do
        if Exists(name) then
            local ok = pcall(DeleteMacro, GetMacroIndexByName(name))
            if ok then removed[#removed + 1] = name end
        end
        ns.char.made[name] = nil
    end
    table.sort(removed)
    ns.RefreshWindow()
    if #removed > 0 then
        ns.Print("Removed " .. #removed .. " macros: " .. table.concat(removed, ", ") .. ".")
    else
        ns.Print("There were no MacroKit macros to remove.")
    end
end

-- The extras in your macros that MacroKit added and you haven't changed.
function ns.ExtrasHere()
    local found = {}
    for _, macro in ipairs(ns.Wanted() or {}) do
        if ns.char.made[macro.name] and ns.ExtraWhy(macro.name) and Exists(macro.name) then
            local ok, _, _, body = pcall(GetMacroInfo, GetMacroIndexByName(macro.name))
            local written = ns.char.written[macro.name]
            if ok and type(body) == "string" and written and Clean(body) == Clean(written) then found[#found + 1] = macro.name end
        end
    end
    return found
end

function ns.RemoveExtras()
    if InCombatLockdown() then
        ns.Print("Macros cannot be removed in combat.")
        return
    end
    local gone = {}
    for _, name in ipairs(ns.ExtrasHere()) do
        if pcall(DeleteMacro, GetMacroIndexByName(name)) then
            gone[#gone + 1] = name
            ns.char.made[name], ns.char.written[name] = nil, nil
        end
    end
    if #gone > 0 then ns.Print("Removed " .. table.concat(gone, ", ") .. ". They stay in /macrokit if you want one back.") end
    ns.RefreshWindow()
end

-- Deletes one macro MacroKit added (from the window), and keeps adding by
-- itself from bringing it back. Returns whether it went.
function ns.RemoveOne(name)
    if InCombatLockdown() then
        ns.Print("Macros cannot be removed in combat.")
        return false
    end
    if not ns.char.made[name] then return false end
    local gone = Exists(name) and pcall(DeleteMacro, GetMacroIndexByName(name))
    ns.char.made[name] = nil
    ns.char.skipped[name] = true
    if gone then ns.Print("Removed " .. name .. ". Add it again from the window whenever you like.") end
    ns.RefreshWindow()
    return gone and true or false
end

-- Lists each macro for this character and whether it is there.
function ns.List()
    local list, class, spec = ns.Wanted()
    if not list then
        ns.Print("There are no macros for your class yet.")
        return
    end
    ns.Print("Macros for your " .. (spec and "spec" or "class") .. ":")
    for _, macro in ipairs(list) do
        if not macro.extra or Exists(macro.name) then
            local missing = MissingSpell(macro)
            local status
            if Exists(macro.name) then status = "|cff40ff40in your macros|r"
            elseif macro.manual or ns.ExtraWhy(macro.name) then status = "|cffffd100add it from /macrokit if you want it|r"
            elseif missing then status = "|cff999999needs " .. missing .. "|r"
            else status = "|cffffd100will be added|r" end
            ns.Print("  " .. macro.name .. " - " .. status)
        end
    end
end

-- How many macros are new since the window was last opened, and how many
-- are ready to add, for the minimap button.
function ns.Counts()
    if not ns.char then return 0, 0 end
    local ready = ns.ReadyNames()
    local isReady, total = {}, 0
    for _, name in ipairs(ready) do isReady[name] = true end
    for name in pairs(ns.char.fresh) do
        -- Only macros still on offer: one removed since then no longer counts.
        if isReady[name] or ns.Exists(name) then total = total + 1 else ns.char.fresh[name] = nil end
    end
    for name in pairs(isReady) do
        if not ns.char.fresh[name] then total = total + 1 end
    end
    local new = 0
    for _ in pairs(ns.char.fresh) do new = new + 1 end
    return new, #ready, total
end

-- The macros that could be added right now.
function ns.ReadyNames()
    local names = {}
    for _, macro in ipairs(ns.Wanted() or {}) do
        -- Missing Buff is always ready; it isn't counted or added by itself.
        if not macro.manual and not macro.extra and not (ns.char.skipped and ns.char.skipped[macro.name]) and not ns.ExtraWhy(macro.name)
            and ns.Status(macro) == "ready" then
            names[#names + 1] = macro.name
        end
    end
    return names
end

-- Looks again at what the character knows: after a level, a trainer visit,
-- a talent, or logging in. Macros whose spells have just been learned are
-- added (with automatic adding on) or announced once (with it off). The
-- window and the minimap button's count follow. On first arrival
-- (quietStart) nothing is announced, only remembered.
function ns.CheckSpells(quietStart)
    if not ns.char then return end
    if not InCombatLockdown() then
        local learned = ns.learnedSpell
        ns.learnedSpell = nil
        ns.UpgradeMacros(learned)
    end
    local class, spec = ns.ClassAndSpec()
    local old = ns.char.lastSpec
    if spec ~= old then
        -- The talents now show a spec, a different one (a respec, or a
        -- switch to the other talent set), or none (a reset): follow them.
        ns.char.lastSpec = spec
        ns.char.view = nil
        if not quietStart then
            if spec and old then
                ns.Print("Talents changed: you are now " .. ns.SpecName(class, spec) .. " (was " .. ns.SpecName(class, old) .. ").")
            elseif spec then
                ns.Print("Your talents show you are " .. ns.SpecName(class, spec) .. ": its macros are now on offer.")
            else
                ns.Print("Your talents were reset. Only the macros every spec shares are on offer until you spend points again.")
            end
        end
    end
    local ready = ns.ReadyNames()
    if #ready > 0 and not InCombatLockdown() then
        if ns.char.auto then
            for _, name in ipairs(ns.Install(true, true) or {}) do
                ns.char.fresh[name] = true
            end
        else
            local fresh = {}
            for _, name in ipairs(ready) do
                if not ns.char.seen[name] then
                    ns.char.seen[name] = true
                    ns.char.fresh[name] = true
                    fresh[#fresh + 1] = name
                end
            end
            if #fresh > 0 and not quietStart then
                ns.Print("New macro" .. (#fresh > 1 and "s" or "") .. " ready: " .. table.concat(fresh, ", ")
                    .. ". Type /macrokit or click the minimap button to add " .. (#fresh > 1 and "them." or "it."))
            end
        end
    end
    -- Macros MacroKit added for the old spec are pointed out, once per change.
    if spec ~= old and not quietStart then
        local stale = ns.StaleMacros()
        if #stale > 0 then
            ns.Print(#stale .. " macro" .. (#stale > 1 and "s" or "") .. " from your old spec no longer fit: "
                .. table.concat(stale, ", ") .. ". Clear them with the button in /macrokit, or /macrokit clear.")
        end
    end
    ns.RefreshWindow()
end

-- Several spell events arrive together when a spell is learned, so the
-- check waits a moment and runs once.
local checkPending = false
function ns.ScheduleCheck(quietStart)
    if checkPending then return end
    checkPending = true
    C_Timer.After(1, function()
        checkPending = false
        ns.CheckSpells(quietStart)
    end)
end

SLASH_MACROKIT1 = "/macrokit"
SlashCmdList.MACROKIT = function(msg)
    local command, rest = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "how" or command == "howto" then
        ns.ShowHowTo(ns.WindowShown() and MacroKitWindow or nil)
    elseif command == "" or command == "window" then
        ns.ToggleWindow()
    elseif command == "train" or command == "training" then
        if not ns.WindowShown() then ns.ToggleWindow() end
        if ns.WindowShown() then ns.Training.page:Show() end
    elseif command == "bars" then
        if not ns.WindowShown() then ns.ToggleWindow() end
        if ns.WindowShown() then ns.Backup.page:Show() end
    elseif command == "quiet" then
        ns.db.quietNotReady = not ns.QuietAll()
        ns.Print(ns.QuietAll() and "\"Not ready yet\" messages are hidden, from every button."
            or "\"Not ready yet\" messages show again (except from the rotation buttons).")
        ns.RefreshWindow()
    elseif command == "log" then
        if ns.RotationLogCommand then ns.RotationLogCommand(rest) end
    elseif command == "light" then
        ns.Moment.Command()
        ns.RefreshWindow()
    elseif command == "dim" then
        if ns.DimCommand then ns.DimCommand() end
    elseif command == "seals" or command == "seal" then
        if ns.SealCommand then ns.SealCommand(rest) end
    elseif command == "install" or command == "add" then
        ns.Install(false)
    elseif command == "buffs" then
        if rest == "reset" then
            -- The step after the last spot is the first one.
            ns.db.buffPoint, ns.db.buffSpot = nil, #ns.BUFF_SPOTS
            local spot = ns.NextBuffSpot()
            if spot then ns.Print("The missing-buffs row is back at its starting place: " .. spot .. ".") end
            ns.RefreshWindow()
        elseif rest == "move" then
            local spot = ns.NextBuffSpot()
            if spot then ns.Print("The missing-buffs row is now: " .. spot .. ".") end
            ns.RefreshWindow()
        else
            ns.db.buffReminder = not ns.db.buffReminder
            ns.Print(ns.db.buffReminder and "Showing your missing buffs and gathering tracking (click one to cast it)."
                or "No longer showing your missing buffs.")
            if ns.RefreshBuffs then ns.RefreshBuffs() end
            ns.RefreshWindow()
        end
    elseif command == "tooltips" then
        ns.db.actionTooltips = not ns.db.actionTooltips
        ns.Print(ns.db.actionTooltips and "Action button tooltips explain MacroKit's macros."
            or "Action button tooltips no longer explain MacroKit's macros.")
    elseif command == "button" then
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
        ns.Print("Minimap button " .. (ns.db.minimapButton and "shown." or "hidden."))
    elseif command == "list" then
        ns.List()
    elseif command == "talents" then
        ns.ListTalents()
    elseif command == "clear" then
        ns.ClearStale()
    elseif command == "spells" then
        ns.ListSpells()
    elseif command == "remove" then
        ns.Remove()
    elseif command == "debug" then
        local version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version") or "?"
        local class, spec, how = ns.ClassAndSpec()
        local made = 0
        for name in pairs(ns.char.made) do if Exists(name) then made = made + 1 end end
        ns.Print(("version %s; %s, spec %s%s; character macros %d of %d used, %d by MacroKit; adding by itself %s; missing-buffs row %s.")
            :format(tostring(version), tostring(class), tostring(spec or "none"), how and (" (from " .. how .. ")") or "",
                (MAX_CHARACTER_MACROS or 18) - FreeSlots(), MAX_CHARACTER_MACROS or 18, made,
                ns.char.auto and "on" or "off", ns.db.buffReminder ~= false and "on" or "off"))
    elseif command == "auto" then
        if rest == "on" then ns.char.auto = true
        elseif rest == "off" then ns.char.auto = false
        else ns.char.auto = not ns.char.auto end
        -- A character MacroKit hasn't seen yet starts the same way.
        ns.db.autoDefault = ns.char.auto
        ns.Print(ns.char.auto and ("Will add new macros by itself as you learn their spells, keeping " .. RESERVE .. " character macro slots free.")
            or "Will tell you about new macros, and add them only when you ask.")
        ns.RefreshWindow()
        if ns.char.auto then ns.ScheduleCheck() end
    else
        ns.Print("/macrokit - open the MacroKit window")
        ns.Print("/macrokit add - add the macros you are missing")
        ns.Print("/macrokit list - show the macros and whether you have them, in chat")
        ns.Print("/macrokit remove - delete the macros MacroKit added")
        ns.Print("/macrokit auto on|off - add new macros by itself as you learn their spells")
        ns.Print("/macrokit button - show or hide the minimap button")
        ns.Print("/macrokit tooltips - explain MacroKit's macros in action button tooltips, on or off")
        ns.Print("/macrokit light - light up a button when its spell's moment comes (Overpower, Execute and the like), on or off")
        ns.Print("/macrokit dim - gray out buttons whose macro has nothing to cast (Missing Buff when you're buffed), on or off")
        ns.Print("/macrokit seals - paladins: was Seal of the Crusader judged in your last fights, and if not, why")
        ns.Print("/macrokit quiet - hide \"Spell is not ready yet\" messages, on or off")
        ns.Print("/macrokit buffs - show your missing self-buffs (click one to cast it), on or off")
        ns.Print("/macrokit buffs move - move that row to the next spot on screen; /macrokit buffs reset - back to the first")
        ns.Print("/macrokit spells - list your spec and spellbook, to report spell names")
        ns.Print("/macrokit talents - what the game reports about your talents")
        ns.Print("/macrokit clear - delete the macros MacroKit added for a spec you are no longer")
        ns.Print("/macrokit log - record a rotation test log (saved at /reload), on or off; /macrokit log clear empties it")
        ns.Print("/macrokit debug - version and the key facts, for a bug report (github.com/bizzal70/MacroKit/issues)")
    end
end

-- Key bindings (Bindings.xml), under Options > Keybindings > AddOns.
BINDING_HEADER_MACROKIT = "MacroKit"
BINDING_NAME_MACROKIT_WINDOW = "Open the MacroKit window"
function MacroKit_ToggleWindow() ns.ToggleWindow() end

-- Entry in the minimap's addon list.
function MacroKit_OnAddonCompartmentClick()
    ns.ToggleWindow()
end

-- Exposed for the tests.
ns.MAX_NAME, ns.MAX_BODY = MAX_NAME, MAX_BODY

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg)
    -- Spells, talents or spec may have changed (not on a fight starting or
    -- ending, or a macro being saved: those come often and change no spell).
    if event ~= "PLAYER_REGEN_DISABLED" and event ~= "PLAYER_REGEN_ENABLED" and event ~= "UPDATE_MACROS" then
        ns.ForgetSpellbook()
    end
    if event == "ADDON_LOADED" then
        if arg ~= addonName then return end
        local newInstall = MacroKitDB == nil
        MacroKitDB = MacroKitDB or {}
        for key, value in pairs(accountDefaults) do
            if MacroKitDB[key] == nil then MacroKitDB[key] = value end
        end
        if MacroKitDB.autoDefault == nil then MacroKitDB.autoDefault = not newInstall end
        ns.db = MacroKitDB
        if newInstall then ns.db.howToDue = true end    -- "How to use", once (HowTo.lua)
        MacroKitCharDB = MacroKitCharDB or {}
        for key, value in pairs(defaults) do
            if MacroKitCharDB[key] == nil then
                MacroKitCharDB[key] = type(value) == "table" and {} or value
            end
        end
        if MacroKitCharDB.auto == nil then MacroKitCharDB.auto = MacroKitDB.autoDefault and true or false end
        ns.char = MacroKitCharDB
        ns.UpdateMinimapButton()
        self:UnregisterEvent("ADDON_LOADED")
        -- Registering an event this client does not have throws, hence pcall.
        for _, name in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_SPECIALIZATION_CHANGED", "PLAYER_REGEN_ENABLED",
                "PLAYER_REGEN_DISABLED", "UPDATE_MACROS", "SPELLS_CHANGED", "PLAYER_LEVEL_UP", "TRAINER_CLOSED",
                "LEARNED_SPELL_IN_SKILL_LINE", "LEARNED_SPELL_IN_TAB", "CHARACTER_POINTS_CHANGED",
                "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED",
                "CONFIRM_TALENT_WIPE", "TALENT_GROUP_ROLE_CHANGED", "TRAIT_NODE_CHANGED",
                "TRAIT_TREE_CURRENCY_INFO_UPDATED", "ACTIVE_COMBAT_CONFIG_CHANGED",
                "ACTIVE_PLAYER_SPECIALIZATION_CHANGED", "PLAYER_EQUIPMENT_CHANGED" }) do
            pcall(self.RegisterEvent, self, name)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- Spells can still be loading on arrival, so it waits a moment.
        ns.RefreshWindow()
        if not ns.db.welcomed then
            ns.db.welcomed = true
            if ns.char.auto then
                ns.Print("Adds ready-made macros for your class as you learn their spells, keeping " .. RESERVE
                    .. " character macro slots free for your own. /macrokit or the minimap button opens the window.")
            else
                ns.Print("Has ready-made macros for your class. Open /macrokit (or the minimap button) to add the ones you want, "
                    .. "or tick \"Add new macros by themselves\" there.")
            end
        end
        C_Timer.After(3, function() ns.CheckSpells(true) end)
    elseif event == "PLAYER_REGEN_ENABLED" then
        if ns.pending then
            ns.pending = nil
            ns.Install(false)
        end
        -- Anything learned during the fight is looked at now.
        ns.ScheduleCheck()
    elseif event == "PLAYER_REGEN_DISABLED" or event == "UPDATE_MACROS" then
        -- The window's buttons and states follow these.
        ns.RefreshWindow()
    elseif event == "PLAYER_SPECIALIZATION_CHANGED" and arg and arg ~= "player" then
        return
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        -- Only the ranged slot matters (a wand on or off: the rotations).
        if arg == 18 then ns.ScheduleCheck() end
    else
        -- A spell or a new rank learned: the macros are saved again so the
        -- game uses it straight away, no /reload (in a fight: once it ends).
        if event == "LEARNED_SPELL_IN_TAB" or event == "LEARNED_SPELL_IN_SKILL_LINE"
            or event == "TRAINER_CLOSED" or event == "PLAYER_LEVEL_UP" then
            ns.learnedSpell = true
        end
        -- A spell, level, trainer or talent change: look at what is new.
        ns.ScheduleCheck()
    end
end)

-- For SecondOpinion's macro check (0.30.0): what MacroKit offers this
-- character, as plain tables. Nil before MacroKit has loaded.
-- { name, desc, spells, status ("have", "needs" or "ready"), needs,
--   manual (added from the window), skipped, body }
function MacroKit_Offers()
    if not ns.char then return nil end
    local ok, list = pcall(ns.Wanted)
    if not ok or type(list) ~= "table" then return nil end
    local out = {}
    for _, macro in ipairs(list) do
        if not macro.extra then
            local okStatus, status, missing = pcall(ns.Status, macro)
            local okBody, body = pcall(ns.BodyFor, macro)
            local spells = {}
            for index, spell in ipairs(macro.spells or {}) do spells[index] = spell end
            out[#out + 1] = { name = macro.name, desc = macro.desc, spells = spells,
                status = okStatus and status or nil, needs = okStatus and missing or nil,
                manual = (macro.manual or ns.ExtraWhy(macro.name)) and true or nil,
                rotation = (macro.rotation or tostring(macro.name):find(" Rotation$")) and true or nil,
                skipped = ns.char.skipped and ns.char.skipped[macro.name] and true or nil,
                body = okBody and body or macro.body }
        end
    end
    return out
end
