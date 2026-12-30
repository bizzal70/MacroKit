-- Copies of the action bars (Backup.lua): kept daily, put back in one press.
local CURSOR
local RANKS = { [11] = { "Holy Light", false }, [12] = { "Holy Light", true }, [20] = { "Attack", true }, [30] = { "Smite", true } }
local BOOK = { [11] = true, [12] = true, [20] = true, [30] = true }
local BAG = { [159] = "Refreshing Spring Water" }
ClearCursor = function() CURSOR = nil end
GetCursorInfo = function() return CURSOR and CURSOR.kind end
PickupMacro = function(name) assert(not IN_COMBAT); CURSOR = { kind = "macro", id = 900, text = name } end
PickupAction = function(slot) assert(not IN_COMBAT, "PickupAction in combat"); CURSOR, ACTIONS[slot] = ACTIONS[slot], nil end
PlaceAction = function(slot) assert(not IN_COMBAT, "PlaceAction in combat"); assert(CURSOR, "nothing to place"); CURSOR, ACTIONS[slot] = ACTIONS[slot], CURSOR end
HasAction = function(slot) return ACTIONS[slot] ~= nil end
C_Spell.GetSpellName = function(id) return RANKS[id] and RANKS[id][1] end
C_Spell.PickupSpell = function(what)
    if type(what) == "string" then
        for id, rank in pairs(RANKS) do if rank[1] == what and rank[2] and BOOK[id] then what = id end end
    end
    if BOOK[what] then CURSOR = { kind = "spell", id = what } end
end
C_ActionBar = { IsHighestSpellRank = function(id) return RANKS[id][2] end }
C_Item = C_Item or {}
C_Item.GetItemNameByID = function(id) return id == 159 and "Refreshing Spring Water" or nil end
C_Item.PickupItem = function(id) if BAG[id] then CURSOR = { kind = "item", id = id } end end
C_GamepadUI = { IsValidGamepadActionStorageSlotIndex = function(slot) return slot >= 181 and slot <= 300 end }
local DAY = 0
local realTime = 1800000000
time = function() return realTime + DAY * 86400 end
date = function(format, at) return os.date("!" .. format, at or time()) end

local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local B = ns.Backup
Learn("Seal of Righteousness", "Judgement", "Holy Light")
Fire("ADDON_LOADED", "MacroKit")
ns.char.auto = false
ns.db.howToDue = nil

check(B.Daily() == false and #B.List() == 0, "bars: empty bars are never copied")
CreateMacro("Rotation", 1, "/cast Holy Light", true)
local function Fill()
    for slot in pairs(ACTIONS) do ACTIONS[slot] = nil end
    ACTIONS[1] = { kind = "spell", id = 20 }
    ACTIONS[2] = { kind = "spell", id = 12 }
    ACTIONS[3] = { kind = "spell", id = 11 }                      -- a lower rank, on purpose
    ACTIONS[80] = { kind = "macro", id = 900, text = "Rotation" }  -- a stance's bar
    ACTIONS[181] = { kind = "macro", id = 900, text = "Rotation" } -- the controller's
    ACTIONS[182] = { kind = "item", id = 159 }
    ACTIONS[134] = { kind = "spell", id = 30 }                    -- a totem choice
    ACTIONS[5] = { kind = "flyout", id = 7 }
end
Fill()
Fire("PLAYER_ENTERING_WORLD"); RunAfters()
check(#B.List() == 1 and B.List()[1].why == "auto" and B.List()[1].count == 7, "bars: a copy is made by itself after the loading screen: " .. tostring(#B.List()))
check(B.List()[1].slots[134] == nil, "bars: a shaman's totem choices are no part of it")
check(B.Daily() == false, "bars: once a day")
DAY = 1
check(B.Daily() == false and #B.List() == 1, "bars: and not again while nothing has changed")

-- A mess, and one press back.
local copy = B.List()[1]
ACTIONS[1], ACTIONS[2], ACTIONS[181], ACTIONS[182] = nil, nil, { kind = "spell", id = 30 }, nil
ACTIONS[9] = { kind = "spell", id = 30 }
ACTIONS[134] = nil
local words = B.ChangeWords(B.Changes(copy))
check(words:find("5 buttons would change", 1, true) and words:find("Comes back: Attack, Holy Light, Rotation, Refreshing Spring Water.", 1, true)
    and words:find("Goes away: Smite.", 1, true), "bars: says what would change: " .. words)
local said, all = B.PutBack(copy)
check(all and ACTIONS[1].id == 20 and ACTIONS[2].id == 12 and ACTIONS[3].id == 11 and ACTIONS[181].text == "Rotation"
    and ACTIONS[182].id == 159 and ACTIONS[9] == nil, "bars: all of it is back, on every bar: " .. said)
check(ACTIONS[134] == nil and ACTIONS[5].kind == "flyout" and CURSOR == nil, "bars: totems and flyouts are left alone, nothing hangs on the cursor")
check(B.List()[1].why == "before" and #B.Changes(B.List()[1]) == 5, "bars: how it was just before is kept too")
B.PutBack(B.List()[1])
check(ACTIONS[1] == nil and ACTIONS[9].id == 30, "bars: so putting back can be taken back")
check(#B.List() == 2, "bars: only the newest of those is kept")

-- A new rank since the copy.
Fill()
B.PutBack(copy)
RANKS[12][2] = false; RANKS[13] = { "Holy Light", true }; BOOK[13] = true
ACTIONS[2] = { kind = "spell", id = 13 }
check(#B.Changes(copy) == 0, "bars: a newer rank on the button is not a change")
ACTIONS[2] = nil
B.PutBack(copy)
check(ACTIONS[2].id == 13, "bars: a spell saved at its highest rank comes back at the highest now")
ACTIONS[3] = nil; B.PutBack(copy)
check(ACTIONS[3].id == 11, "bars: one kept at a lower rank comes back at that rank")

-- What can't come back is said, and the button is left as it is.
MACROS = {}; BAG = {}; BOOK[20] = nil
ACTIONS[1], ACTIONS[80], ACTIONS[182] = { kind = "spell", id = 30 }, nil, nil
said, all = B.PutBack(copy)
check(not all and said:find("Attack (you don't know it now)", 1, true) and said:find("Rotation (no longer in your macros)", 1, true)
    and said:find("Refreshing Spring Water (not in your bags)", 1, true) and ACTIONS[1].id == 30, "bars: says what couldn't come back: " .. said)

-- The player's own copies, and how many are kept.
Fill()
check(B.Save():find("Saved: 7 buttons", 1, true) and B.Save():find("Already saved", 1, true), "bars: Save my bars now")
for i = 1, 4 do ACTIONS[20 + i] = { kind = "spell", id = 30 }; B.Save(); DAY = DAY + 1; ACTIONS[30 + i] = { kind = "spell", id = 30 }; B.Daily() end
local kinds = {}
for _, c in ipairs(B.List()) do kinds[c.why] = (kinds[c.why] or 0) + 1 end
check(kinds.auto == 3 and kinds.mine == 2 and #B.List() <= B.MOST, "bars: three days' copies and two of your own are kept")
check(B.When(B.List()[1]):find("^Today, ") and B.When(B.List()[#B.List()]):find("%d %a+, "), "bars: when, in words: " .. B.When(B.List()[#B.List()]))

-- The page.
ns.ToggleWindow()
local win = ns.WindowParts().window
win.bars.__scripts.OnClick(win.bars)
if B.page.__scripts.OnShow then B.page.__scripts.OnShow(B.page) end
check(B.page:IsShown() and win.padHints().close == "Back" and win.padFirst() ~= nil, "bars: the page opens, B says Back")
local shown, active = 0, 0
for _, row in ipairs(B.page.rows) do if row:IsShown() then shown = shown + 1; if row.put.active then active = active + 1 end end end
check(shown == #B.List() and active >= 1 and active < shown, "bars: a row for each copy; one the same as now can't be pressed")
check(win.padFirst() == nil or win.padFirst().active, "bars: the cursor starts on one that does something")
IN_COMBAT = true
check(select(2, B.PutBack(B.List()[2])) == false and B.PutBack(B.List()[2]):find("fight", 1, true), "bars: not in a fight, and it says so")
IN_COMBAT = false
check(win.padBack() == true and not B.page:IsShown() and win.padBack() == false, "bars: B shuts the page, then the window")
SlashCmdList.MACROKIT("bars")
check(B.page:IsShown(), "bars: /macrokit bars opens it")
