local addonName, ns = ...

-- "My bars": copies of your action bars, and one press to put one back.
--
-- A copy is kept by itself, once a day, and one more just before a copy is
-- put back, so that can always be taken back too. Two more are the player's
-- own ("Save my bars now"). Spells, macros and items are put back; anything
-- else on a button (a flyout, say) is left the way it is.
--
-- Every page, stance and controller bar is in a copy. The pet's bar, a
-- shaman's totem choices and the bars the game puts up for a while (a
-- vehicle, mind control) are not, and are never touched.

local B = {}
ns.Backup = B

local LAST_SLOT = 500
local KEEP = { auto = 3, before = 1, mine = 2 }
B.MOST = KEEP.auto + KEEP.before + KEEP.mine

-- The game's ordinary bars: ten pages (stances included), then three more.
-- 121 to 144 are the ones it lends out and the totems (133 on). The controller's follow, and the
-- game says which of those are real.
local function Slots()
    local list = {}
    for slot = 1, 120 do list[#list + 1] = slot end
    for slot = 145, 180 do list[#list + 1] = slot end
    if C_GamepadUI and C_GamepadUI.IsValidGamepadActionStorageSlotIndex then
        for slot = 181, LAST_SLOT do
            local ok, valid = pcall(C_GamepadUI.IsValidGamepadActionStorageSlotIndex, slot)
            if ok and valid == true then list[#list + 1] = slot end
        end
    end
    return list
end

local function Name(fn, id)
    local ok, name = pcall(fn, id)
    return ok and type(name) == "string" and name ~= "" and name or nil
end

-- What is on a button: { k = kind, id =, n = name, top = highest rank }, or nil.
local function Read(slot)
    local ok, kind, id = pcall(GetActionInfo, slot)
    if not ok or not kind then return nil end
    if kind == "macro" then
        -- In Forever the id isn't the macro's index: the button's text is its name.
        local name = Name(GetActionText, slot) or Name(GetMacroInfo, id)
        return { k = "macro", n = name or "?" }
    elseif kind == "spell" and C_Spell and C_Spell.GetSpellName then
        local top
        if C_ActionBar and C_ActionBar.IsHighestSpellRank then
            local okTop, highest = pcall(C_ActionBar.IsHighestSpellRank, id)
            top = okTop and highest == true or nil
        end
        return { k = "spell", id = id, n = Name(C_Spell.GetSpellName, id) or "a spell", top = top }
    elseif kind == "item" then
        return { k = "item", id = id, n = C_Item and C_Item.GetItemNameByID and Name(C_Item.GetItemNameByID, id) or "an item" }
    end
    return { k = "other", n = kind }
end

local function CanPut(thing) return thing.k == "spell" or thing.k == "macro" or thing.k == "item" end

-- A spell saved at its highest rank is the same thing after a new rank; one
-- kept at a lower rank on purpose has to be that rank.
local function Same(saved, now)
    if not saved or not now then return saved == now end
    if saved.k ~= now.k then return false end
    if saved.k == "macro" or saved.k == "other" then return saved.n == now.n end
    if saved.id == now.id then return true end
    return saved.k == "spell" and saved.top == true and saved.n == now.n
end

local function Now()
    local slots, count = {}, 0
    for _, slot in ipairs(Slots()) do
        local thing = Read(slot)
        if thing then slots[slot] = thing; count = count + 1 end
    end
    return slots, count
end

local function Copies()
    ns.char.barCopies = ns.char.barCopies or {}
    return ns.char.barCopies
end

-- Newest first.
function B.List()
    local list = {}
    for _, copy in ipairs(Copies()) do list[#list + 1] = copy end
    table.sort(list, function(a, b) return a.order > b.order end)
    return list
end

local function Add(why, slots, count)
    local copies, order = Copies(), 0
    for _, copy in ipairs(copies) do order = math.max(order, copy.order) end
    copies[#copies + 1] = { why = why, at = time(), day = date("%Y-%m-%d"), order = order + 1, count = count, slots = slots }
    -- The oldest of its sort goes.
    local kept = 0
    for _, copy in ipairs(B.List()) do
        if copy.why == why then
            kept = kept + 1
            if kept > KEEP[why] then
                for index, other in ipairs(copies) do if other == copy then table.remove(copies, index) break end end
            end
        end
    end
end

-- What putting a copy back would change: { slot =, want = (nil: empty), now = }.
-- A button holding something that can't be put back is left alone both ways.
function B.Changes(copy, slots)
    slots = slots or Now()
    local changes = {}
    for _, slot in ipairs(Slots()) do
        local want, now = copy.slots[slot], slots[slot]
        if not Same(want, now) and (not want or CanPut(want)) and (not now or CanPut(now)) then
            changes[#changes + 1] = { slot = slot, want = want, now = now }
        end
    end
    return changes
end

local function SameBars(copy, slots)
    for _, slot in ipairs(Slots()) do if not Same(copy.slots[slot], slots[slot]) then return false end end
    return true
end

-- Once a day, at the first loading screen. Not when nothing changed since
-- the newest copy, and never an empty one.
function B.Daily()
    if InCombatLockdown() or not ns.char then return false end
    local today = date("%Y-%m-%d")
    for _, copy in ipairs(Copies()) do if copy.why == "auto" and copy.day == today then return false end end
    local slots, count = Now()
    local newest = B.List()[1]
    if count == 0 or newest and SameBars(newest, slots) then return false end
    Add("auto", slots, count)
    return true
end

function B.Save()
    local slots, count = Now()
    if count == 0 then return "There's nothing on your bars to save." end
    for _, copy in ipairs(Copies()) do
        if copy.why == "mine" and SameBars(copy, slots) then return "Already saved: your bars haven't changed since." end
    end
    Add("mine", slots, count)
    return ("Saved: %d buttons."):format(count)
end

local function HasOnCursor()
    if type(GetCursorInfo) ~= "function" then return true end
    local ok, kind = pcall(GetCursorInfo)
    return ok and kind ~= nil
end

local function PickUp(thing, byName)
    pcall(ClearCursor)
    if thing.k == "macro" then
        local ok, index = pcall(GetMacroIndexByName, thing.n)
        if not (ok and type(index) == "number" and index > 0) then return false end
        pcall(PickupMacro, thing.n)
    elseif thing.k == "spell" then
        pcall(C_Spell.PickupSpell, byName and thing.n or thing.id)
    else
        pcall(C_Item.PickupItem, thing.id)
    end
    return HasOnCursor()
end

local function Put(change)
    local slot, want = change.slot, change.want
    if not want then
        pcall(ClearCursor)
        pcall(PickupAction, slot)
        pcall(ClearCursor)
        return Read(slot) == nil
    end
    -- By name first for one saved at its highest rank: a new rank may have
    -- been learned since. Kept only when the highest is what came of it.
    for _, byName in ipairs(want.top and { true, false } or { false }) do
        if PickUp(want, byName) then pcall(PlaceAction, slot) end
        pcall(ClearCursor)
        local now = Read(slot)
        if Same(want, now) and (not byName or now.top) then return true end
    end
    return Same(want, Read(slot))
end

local function WhyNot(want)
    if want.k == "macro" then return want.n .. " (no longer in your macros)" end
    if want.k == "spell" then return want.n .. " (you don't know it now)" end
    return want.n .. " (not in your bags)"
end

-- Puts a copy back. Returns what happened, in words, and whether all of it did.
function B.PutBack(copy)
    if InCombatLockdown() then return "Not in a fight: put your bars back when it's over.", false end
    local slots, count = Now()
    local changes = B.Changes(copy, slots)
    if #changes == 0 then return "Your bars are already like this.", true end
    if count > 0 then Add("before", slots, count) end
    local done, failed, seen = 0, {}, {}
    for _, change in ipairs(changes) do
        if Put(change) then
            done = done + 1
        elseif change.want then
            local why = WhyNot(change.want)
            if not seen[why] then seen[why] = true; failed[#failed + 1] = why end
        end
    end
    local words = done == 0 and "No button could be put back." or ("Done: %d button%s changed."):format(done, done == 1 and "" or "s")
    if #failed > 0 then words = words .. " Not put back: " .. table.concat(failed, ", ") .. "." end
    return words, #failed == 0 and done == #changes
end

---------------------------------------------------------------------------
-- In words
---------------------------------------------------------------------------

function B.When(copy)
    local clock = date("%H:%M", copy.at)
    if copy.day == date("%Y-%m-%d") then return "Today, " .. clock end
    if copy.day == date("%Y-%m-%d", time() - 86400) then return "Yesterday, " .. clock end
    return date("%d %b", copy.at):gsub("^0", "") .. ", " .. clock
end

local WHY = { auto = "kept by itself", mine = "saved by you", before = "before you last put bars back" }
function B.Why(copy) return WHY[copy.why] or "" end

-- "Comes back: Holy Light, Rotation. Goes away: Attack."
function B.ChangeWords(changes)
    if #changes == 0 then return "The same as your bars now." end
    local function Names(key, other)
        local names, seen = {}, {}
        for _, change in ipairs(changes) do
            local thing = change[key]
            if thing and not (other and change[other]) and not seen[thing.n] then
                seen[thing.n] = true
                names[#names + 1] = thing.n
            end
        end
        return names
    end
    local back, gone = Names("want"), Names("now", "want")
    local parts = { ("%d button%s would change."):format(#changes, #changes == 1 and "" or "s") }
    if #back > 0 then parts[#parts + 1] = "Comes back: " .. table.concat(back, ", ") .. "." end
    if #gone > 0 then parts[#parts + 1] = "Goes away: " .. table.concat(gone, ", ") .. "." end
    return table.concat(parts, " ")
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------

local ROW = 42
local page

function B.Refresh()
    if not page or not ns.char then return end
    local slots = Now()
    local list = B.List()
    for index, row in ipairs(page.rows) do
        local copy = list[index]
        row.copy = copy
        row:SetShown(copy ~= nil)
        if copy then
            local changes = B.Changes(copy, slots)
            row.head:SetText(("%s  |cff999999%s, %d buttons|r"):format(B.When(copy), B.Why(copy), copy.count))
            row.what:SetText(B.ChangeWords(changes))
            row.put:SetActive(#changes > 0)
        end
    end
    page.empty:SetShown(#list == 0)
end

-- The controller's cursor: the newest copy that would change something.
function B.First()
    for _, row in ipairs(page.rows) do if row:IsShown() and row.put.active then return row.put end end
    return page.save
end

-- Made with the window, before it is shown.
function B.Build(window)
    local L = ns.Look
    page = L.Cover(window, "My bars")
    page.note = L.Text(page, "GameFontHighlightSmall")
    page.note:SetPoint("LEFT", page.title, "RIGHT", 14, 0)
    page.note:SetText("MacroKit keeps a copy of your action bars each day you play.")
    page.rows = {}
    for index = 1, B.MOST do
        local row = CreateFrame("Frame", nil, page)
        row:SetHeight(ROW)
        row:SetPoint("TOPLEFT", 14, -44 - (index - 1) * (ROW + 3))
        row:SetPoint("RIGHT", page, "RIGHT", -14, 0)
        L.Fill(row, 1, 1, 1, 0.045)
        row.put = L.Button(row, "Put back", function()
            local copy = row.copy
            if not copy then return end
            local words = B.PutBack(copy)
            page.answer:SetText(words)
            ns.Print(words)
            ns.RefreshWindow()
        end, nil, 96, 30)
        row.put:SetPoint("RIGHT", -8, 0)
        row.head = L.Text(row, "GameFontNormal")
        row.head:SetPoint("TOPLEFT", 10, -5)
        row.head:SetPoint("RIGHT", row.put, "LEFT", -10, 0)
        -- One line: a long list of names is cut short by the game.
        row.what = L.Text(row, "GameFontHighlightSmall")
        row.what:SetPoint("BOTTOMLEFT", 10, 5)
        row.what:SetPoint("RIGHT", row.put, "LEFT", -10, 0)
        page.rows[index] = row
    end
    page.empty = L.Text(page, "GameFontHighlight")
    page.empty:SetPoint("TOPLEFT", 16, -56)
    page.empty:SetText("No copies yet. The first is made by itself soon after you log in.")
    page.save = L.Button(page, "Save my bars now", function()
        page.answer:SetText(B.Save())
        ns.RefreshWindow()
    end, nil, 160, 30)
    page.save:SetPoint("BOTTOMLEFT", 14, 14)
    page.answer = L.Text(page, "GameFontHighlight", "LEFT", true)
    page.answer:SetPoint("LEFT", page.save, "RIGHT", 12, 0)
    page.answer:SetPoint("RIGHT", page.done, "LEFT", -12, 0)
    page.answer:SetTextColor(1, 0.92, 0.6)
    page:SetScript("OnShow", function() page.answer:SetText(""); B.Refresh() end)
    B.page = page
    return page
end

local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function()
    -- A moment after a loading screen, when the bars are filled in.
    C_Timer.After(8, function() ns.Try("copy of the bars", B.Daily) end)
end)
pcall(frame.RegisterEvent, frame, "PLAYER_ENTERING_WORLD")
