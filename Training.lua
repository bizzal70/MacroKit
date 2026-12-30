local addonName, ns = ...

-- "Training": what your class trainer can teach you now, what it costs and
-- which to buy first when money is short, what comes at the next levels, and
-- the way to the trainer.
--
-- The game's spellbook doesn't say what is still to be learned; the
-- trainer's own list does. So each time you talk to your class trainer the
-- list is remembered for this character, and the place for every character
-- of the class. Only read: nothing is bought, the game's window isn't touched.

local T = {}
ns.Training = T

local SETTLE = 0.4      -- the list arrives in a few goes
local MANY = 5          -- a riding or weapon trainer has fewer than this
local AHEAD = 10        -- levels shown one by one; the rest is one line

local open, seen, waiting = false, false, false

local function Usable(value) return value ~= nil and not (issecretvalue and issecretvalue(value)) end
local function Text(value) return Usable(value) and type(value) == "string" and value ~= "" and value or nil end
local function Number(value) return Usable(value) and tonumber(value) or nil end
local function Level()
    local ok, level = pcall(UnitLevel, "player")
    return ok and Number(level) or nil
end

---------------------------------------------------------------------------
-- Reading the trainer
---------------------------------------------------------------------------

-- The words under the trainer's name ("Warlock Trainer") name your class.
local function SaysMyClass()
    local ok, answer = pcall(function()
        local class = UnitClass("player")
        local data = C_TooltipInfo.GetUnit("npc")
        if not Usable(class) or type(data) ~= "table" then return nil end
        for index = 2, 3 do
            local line = data.lines and data.lines[index]
            local text = line and Text(line.leftText)
            if text and text:lower():find(class:lower(), 1, true) then return true end
        end
        return false
    end)
    if ok then return answer end
end

local function Filtered(kind)
    if type(GetTrainerServiceTypeFilter) ~= "function" then return false end
    local ok, on = pcall(GetTrainerServiceTypeFilter, kind)
    return ok and on == false
end

local function Key(spell) return spell.name .. (spell.rank or "") end

local function Shares(kept, list)
    local names = {}
    for _, spell in ipairs(kept) do names[Key(spell)] = true end
    for _, spell in ipairs(list) do if names[Key(spell)] then return true end end
    return false
end

-- What is missing before this one can be learned, by the trainer's word.
local function Missing(index)
    local ok, count = pcall(GetTrainerServiceNumAbilityReq, index)
    for at = 1, ok and Number(count) or 0 do
        local okReq, ability, has = pcall(GetTrainerServiceAbilityReq, index, at)
        if okReq and Text(ability) and Usable(has) and not has then return ability end
    end
end

-- Where the trainer stands: by where the player stands talking to them.
local function RememberPlace()
    local name = Text((UnitName("npc")))
    local map = C_Map and C_Map.GetBestMapForUnit and Number(C_Map.GetBestMapForUnit("player"))
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    if not (name and spot) then return end
    local x, y = spot:GetXY()
    if not (Number(x) and Number(y)) or x == 0 and y == 0 then return end
    local _, class = UnitClass("player")
    ns.db.trainers = ns.db.trainers or {}
    local list = ns.db.trainers[class] or {}
    ns.db.trainers[class] = list
    local side = UnitFactionGroup and Text((UnitFactionGroup("player"))) or nil
    for _, place in ipairs(list) do
        if place.name == name and place.map == map then place.x, place.y, place.side = x, y, side return end
    end
    list[#list + 1] = { name = name, map = map, x = x, y = y, side = side }
end

local function Read()
    if not open or not ns.char or type(GetNumTrainerServices) ~= "function" then return end
    if type(IsTradeskillTrainer) == "function" and IsTradeskillTrainer() then return end
    local general = Enum and Enum.TrainerType and Enum.TrainerType.General
    if general and C_Trainer and C_Trainer.GetTrainerType and C_Trainer.GetTrainerType() ~= general then return end
    -- With "available" hidden in the trainer's filter the list says nothing.
    if Filtered("available") then return end
    local level, count = Level(), Number(GetNumTrainerServices()) or 0
    if not level or (count == 0 and not seen) then return end
    local list = {}
    for index = 1, count do
        local name, kind, icon, needs, rank = GetTrainerServiceInfo(index)
        if Text(name) and (kind == "available" or kind == "unavailable") then
            local ok, cost = pcall(GetTrainerServiceCost, index)
            local okSays, says = pcall(GetTrainerServiceDescription, index)
            list[#list + 1] = { name = name, rank = Text(rank), level = Number(needs) or 0,
                now = kind == "available" or nil, cost = ok and Number(cost) or nil,
                icon = Usable(icon) and icon or nil, says = okSays and Text(says) or nil,
                missing = kind ~= "available" and Missing(index) or nil }
        end
    end
    -- Someone else's trainer (a demon trainer stands beside the warlock's)
    -- must not take the place of what is remembered.
    local mine = SaysMyClass()
    if not seen and not mine then
        local kept = T.Saved()
        if kept and #kept.list > 0 then
            if not Shares(kept.list, list) then return end
        elseif #list < MANY then return end
    end
    if not seen then ns.Try("trainer's place", RememberPlace) end
    seen = true
    ns.char.trainer = { level = level, when = time(), list = list, partial = Filtered("unavailable") or nil }
    ns.RefreshWindow()
end
T.Read = Read

-- What is remembered: this addon's, or the Toolkit's when that is newer
-- (it has read trainers for longer).
function T.Saved()
    local own = ns.char and ns.char.trainer
    local other = type(BizzalsForeverToolkitCharDB) == "table" and BizzalsForeverToolkitCharDB.trainer
    local function Good(saved) return type(saved) == "table" and type(saved.list) == "table" and saved or nil end
    own, other = Good(own), Good(other)
    if own and other and (tonumber(other.when) or 0) > (tonumber(own.when) or 0) + 60 then return other end
    return own or other
end

---------------------------------------------------------------------------
-- What to buy
---------------------------------------------------------------------------

-- The words of every spell and macro on the bars, for "On your bars".
local function BarWords()
    local spells, bodies = {}, {}
    for slot = 1, 500 do
        local ok, kind, id = pcall(GetActionInfo, slot)
        if ok and kind == "spell" and C_Spell and C_Spell.GetSpellName then
            local okName, name = pcall(C_Spell.GetSpellName, id)
            if okName and Text(name) then spells[name] = true end
        elseif ok and kind == "macro" then
            local okText, name = pcall(GetActionText, slot)
            if okText and Text(name) and not bodies[name] then
                local okAt, at = pcall(GetMacroIndexByName, name)
                local okBody, _, _, body = pcall(GetMacroInfo, okAt and at or 0)
                bodies[name] = okBody and Text(body) or ""
            end
        end
    end
    return spells, bodies
end

-- Why a spell comes first: it's on the bars, or a MacroKit macro waits for it.
local function Uses()
    local spells, bodies = BarWords()
    local waits = {}
    local ok, wanted = pcall(ns.Wanted)
    for _, macro in ipairs(ok and type(wanted) == "table" and wanted or {}) do
        local okStatus, status, missing = pcall(ns.Status, macro)
        if okStatus and status == "needs" and missing and not macro.extra then waits[missing] = waits[missing] or macro.name end
    end
    return function(name)
        if spells[name] then return 1, "On your bars" end
        for macro, body in pairs(bodies) do
            -- As a whole name: "Fire" isn't in "Fireball".
            local at, stop = body:find(name, 1, true)
            while at do
                if not body:sub(at - 1, at - 1):find("%a") and not body:sub(stop + 1, stop + 1):find("%a") then return 1, "In your " .. macro .. " macro" end
                at, stop = body:find(name, stop + 1, true)
            end
        end
        if waits[name] then return 2, "For the " .. waits[name] .. " macro" end
        return 3
    end
end

-- { now, blocked, levels = { { level, spells, cost } }, later = { count, cost, level }, cost, enough }
-- `level`: as if at that level (for the line at a level up).
function T.Plan(level, money)
    local saved = T.Saved()
    level = level or Level()
    if not saved or not level then return nil end
    local plan = { now = {}, blocked = {}, levels = {}, cost = 0, enough = 0, partial = saved.partial }
    local use, byLevel = Uses(), {}
    for order, spell in ipairs(saved.list) do
        local first, why = use(spell.name)
        local item = { spell = spell, order = order, first = first, why = why, cost = spell.cost or 0 }
        if spell.now or (spell.level > (saved.level or 0) and spell.level <= level) then
            plan.now[#plan.now + 1] = item
            plan.cost = plan.cost + item.cost
        elseif spell.level <= level then
            plan.blocked[#plan.blocked + 1] = item
        elseif spell.level <= level + AHEAD then
            local group = byLevel[spell.level]
            if not group then
                group = { level = spell.level, spells = {}, cost = 0 }
                byLevel[spell.level] = group
                plan.levels[#plan.levels + 1] = group
            end
            group.spells[#group.spells + 1] = item
            group.cost = group.cost + item.cost
        else
            plan.later = plan.later or { count = 0, cost = 0 }
            plan.later.count, plan.later.cost = plan.later.count + 1, plan.later.cost + item.cost
        end
    end
    local function Sort(list)
        table.sort(list, function(a, b)
            if a.first ~= b.first then return a.first < b.first end
            return a.order < b.order
        end)
    end
    Sort(plan.now)
    table.sort(plan.levels, function(a, b) return a.level < b.level end)
    for _, group in ipairs(plan.levels) do Sort(group.spells) end
    -- Bought from the top down: how far the money goes.
    local left = money or 0
    for _, item in ipairs(plan.now) do
        if item.cost > left then break end
        left = left - item.cost
        item.affordable = true
        plan.enough = plan.enough + 1
    end
    return plan
end

function T.Coins(copper)
    copper = math.floor((copper or 0) + 0.5)
    local gold, silver, rest = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if gold > 0 then parts[#parts + 1] = gold .. "g" end
    if silver > 0 then parts[#parts + 1] = silver .. "s" end
    if gold == 0 and rest > 0 then parts[#parts + 1] = rest .. "c" end
    return #parts > 0 and table.concat(parts, " ") or "free"
end

local function Spells(count) return count == 1 and "1 spell" or count .. " spells" end

-- "Learn now: 5 spells, 24s. You have 12s: enough for the first 2."
function T.NowWords(plan, money)
    local count = #plan.now
    if count == 0 then return "Nothing to learn right now" end
    local words = ("Learn now: %s, %s."):format(Spells(count), T.Coins(plan.cost))
    if plan.cost == 0 then return words end
    if plan.enough == count then return words .. " You have enough." end
    return words .. (" You have %s: %s."):format(money and money > 0 and T.Coins(money) or "no money",
        plan.enough == 0 and "not enough yet" or plan.enough == 1 and "enough for the first" or "enough for the first " .. plan.enough)
end

---------------------------------------------------------------------------
-- The way there
---------------------------------------------------------------------------

local function World(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    local ok, land, spot = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not (ok and land and spot) then return end
    return land, spot:GetXY()
end

-- The nearest trainer of your class anyone on the account has talked to:
-- on this continent when there is one.
function T.Place()
    local _, class = UnitClass("player")
    local side = UnitFactionGroup and Text((UnitFactionGroup("player"))) or nil
    local map = C_Map and C_Map.GetBestMapForUnit and Number(C_Map.GetBestMapForUnit("player"))
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    local land, px, py
    if spot then land, px, py = World(map, spot:GetXY()) end
    local best, bestFar
    for _, place in ipairs(ns.db and ns.db.trainers and ns.db.trainers[class] or {}) do
        if not place.side or not side or place.side == side then
            local far = 1e9
            local there, x, y = World(place.map, place.x, place.y)
            if there and there == land then far = math.sqrt((x - px) ^ 2 + (y - py) ^ 2) end
            if not best or far < bestFar then best, bestFar = place, far end
        end
    end
    return best
end

local function MapName(map)
    local ok, info = pcall(C_Map.GetMapInfo, map)
    return ok and type(info) == "table" and Text(info.name) or nil
end

function T.PlaceWords(place)
    local zone = MapName(place.map)
    return place.name .. (zone and (" in " .. zone) or "")
end

-- The game's own map pin. Returns what to say.
function T.ShowWay()
    local place = T.Place()
    if not place then return "Talk to your class trainer once, and MacroKit remembers where they are." end
    local ok = false
    if UiMapPoint and C_Map.SetUserWaypoint then
        ok = pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(place.map, place.x, place.y))
        if ok and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true) end
    end
    local where = T.PlaceWords(place)
    if ok then return "On your map now: " .. where .. "." end
    return ("%s, at %.0f, %.0f."):format(where, place.x * 100, place.y * 100)
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------

local page

local function IconOf(spell)
    if spell.icon then return spell.icon end
    local ok, texture = pcall(function() return C_Spell.GetSpellTexture(spell.name) end)
    return ok and Usable(texture) and texture or ns.Look.QUESTION_MARK
end

-- What the spell under the cursor does, along the bottom.
function T.Describe(row)
    local item = row and row.train
    if not page then return end
    if not item then page.says:SetText("") return end
    local spell = item.spell
    page.says:SetText(ns.Look.Paint(ns.Look.GOLD, spell.name) .. "  " .. (spell.says and spell.says:gsub("%s+", " ")
        or "What it does shows here after your next visit to the trainer."))
end

local function Fill(row, item)
    local L = ns.Look
    local spell = item.spell
    row.macro, row.mode, row.train = nil, nil, item
    row.icon:SetTexture(IconOf(spell))
    row.icon:SetDesaturated(item.kind ~= "now")
    row.name:SetText(spell.name .. (spell.rank and ("  |cff999999" .. spell.rank .. "|r") or ""))
    row.name:SetTextColor(1, 1, 1)
    local why = item.why or ""
    if item.kind == "blocked" then why = spell.missing and ("Learn " .. spell.missing .. " first") or "The trainer says something else is needed first" end
    row.desc:SetText(why)
    row.tag:SetText("")
    local cost = spell.cost and T.Coins(spell.cost) or ""
    if item.kind == "now" and not item.affordable then cost = cost .. ", save up" end
    row.status:SetText(L.Paint(item.affordable and L.GREEN or L.GREY, cost))
    row.add:Hide()
    -- A does nothing on a line to read: the hint bar leaves out a word that
    -- is the same as B's.
    row.padDoes = "Back"
end

function T.Refresh()
    if not page or not ns.char then return end
    local ok, money = pcall(GetMoney)
    money = ok and Number(money) or 0
    local plan = T.Plan(nil, money)
    local entries = {}
    local function Rows(list, kind)
        for _, item in ipairs(list) do item.kind = kind; entries[#entries + 1] = { item = item } end
    end
    if plan then
        entries[1] = { head = T.NowWords(plan, money) }
        Rows(plan.now, "now")
        if #plan.blocked > 0 then
            entries[#entries + 1] = { head = "Not yet: something else first" }
            Rows(plan.blocked, "blocked")
        end
        for _, group in ipairs(plan.levels) do
            entries[#entries + 1] = { head = ("Level %d: %s, %s"):format(group.level, Spells(#group.spells), T.Coins(group.cost)) }
            Rows(group.spells, "level")
        end
        if plan.later then
            entries[#entries + 1] = { head = ("Later levels: %s, %s in all"):format(Spells(plan.later.count), T.Coins(plan.later.cost)) }
        elseif plan.partial then
            entries[#entries + 1] = { head = "The trainer's list was hiding what you can't learn yet, so later levels are missing" }
        end
    end
    page.list:Set(entries, Fill)
    page.list.empty:SetText("Talk to your class trainer once. MacroKit then knows what you can learn, at which level and for how much, and where to find them.")
    page.list.empty:SetShown(plan == nil)
    local place = T.Place()
    page.way:SetShown(place ~= nil)
    page.where:SetText(place and T.PlaceWords(place) or plan and "Your next visit to a trainer also saves the way there." or "")
end

-- The controller's cursor: the first spell, else the way there.
function T.First()
    local row = page.list.rows[1]
    if row and row:IsShown() then return row end
    return page.way:IsShown() and page.way or page.done
end

-- Made with the window, before it is shown.
function T.Build(window)
    local L = ns.Look
    page = L.Cover(window, "Training")
    page.where = L.Text(page, "GameFontHighlightSmall", "RIGHT")
    page.way = L.Button(page, "Show me the way", function()
        local words = T.ShowWay()
        page.says:SetText(words)
        ns.Print(words)
    end, nil, 140, 28)
    page.way:SetPoint("TOPRIGHT", -14, -8)
    page.where:SetPoint("RIGHT", page.way, "LEFT", -10, 0)
    page.where:SetPoint("LEFT", page.title, "RIGHT", 14, 0)
    page.listWidth = L.WIDTH - L.PAD * 2 - 28
    page.list = L.List(page, { rowHeight = function() return math.max(40, math.ceil(L.FontSize("GameFontHighlight") + L.FontSize("GameFontDisableSmall") + 14)) end,
        onHover = function(row) if row then T.Describe(row) end end,
        onSelect = function(row) T.Describe(row) end })
    page.list.frame:SetPoint("TOPLEFT", 14, -44)
    page.list.frame:SetPoint("BOTTOMRIGHT", -14, 58)
    page.says = L.Text(page, "GameFontHighlightSmall", "LEFT", true)
    page.says:SetPoint("TOPLEFT", page, "BOTTOMLEFT", 16, 52)
    page.says:SetPoint("BOTTOMRIGHT", page.done, "BOTTOMLEFT", -12, -8)
    page:SetScript("OnShow", function() page.says:SetText(""); T.Refresh() end)
    T.page = page
    return page
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

-- One line at a level up, only when that level brings something.
function T.LeveledTo(level)
    local plan = T.Plan(level)
    if not plan then return end
    local count, cost = 0, 0
    for _, item in ipairs(plan.now) do
        if item.spell.level == level then count, cost = count + 1, cost + item.cost end
    end
    if count == 0 then return end
    local place = T.Place()
    ns.Print(("Level %d: %s to learn at your trainer, %s.%s"):format(level, Spells(count), T.Coins(cost),
        place and (" " .. T.PlaceWords(place) .. ".") or ""))
    return count
end

local frame = CreateFrame("Frame")
for _, event in ipairs({ "TRAINER_SHOW", "TRAINER_UPDATE", "TRAINER_SERVICE_INFO_NAME_UPDATE", "TRAINER_CLOSED", "PLAYER_LEVEL_UP", "PLAYER_MONEY" }) do
    pcall(frame.RegisterEvent, frame, event)
end
frame:SetScript("OnEvent", function(_, event, level)
    if event == "PLAYER_LEVEL_UP" then
        if Number(level) then ns.Try("level up", T.LeveledTo, Number(level)) end
        return
    elseif event == "PLAYER_MONEY" then
        if page and page:IsShown() and ns.WindowShown() then ns.Try("training", T.Refresh) end
        return
    elseif event == "TRAINER_CLOSED" then open, seen = false, false return end
    if event == "TRAINER_SHOW" then open, seen = true, false end
    if waiting or not open then return end
    waiting = true
    C_Timer.After(SETTLE, function() waiting = false; ns.Try("reading the trainer", Read) end)
end)
