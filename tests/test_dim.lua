-- 0.23.0: a button holding a MacroKit macro with nothing to cast (its
-- stand-in /run print text) is greyed out, and back when it has something.
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
MACROS[1] = { name = "Missing Buff", body = '/run print("MacroKit: no buffs missing")' }
MACROS[2] = { name = "Ret Rotation", body = "#showtooltip Judgement\n/cast Judgement" }
-- Like Forever: the action id is not the macro's index.
ACTIONS[1] = { kind = "macro", id = 7, text = "Missing Buff" }
ACTIONS[2] = { kind = "macro", id = 8, text = "Ret Rotation" }
ACTIONS[3] = { kind = "spell", id = 20271 }
for i = 1, 3 do
    local b = CreateFrame("CheckButton", "ActionButton" .. i)
    b.action = i
    b.icon = CreateFrame("Frame"):CreateTexture()
end
MacroKitDB = MacroKitDB or {}
Fire("ADDON_LOADED", "MacroKit")
Fire("PLAYER_LOGIN")
RunAfters()
check(ActionButton1.icon.__desaturated == true, "Missing Buff with nothing missing is grayed out")
check(not ActionButton2.icon.__desaturated, "a macro with something to cast is left alone")
check(not ActionButton3.icon.__desaturated, "a plain spell is left alone")
MACROS[1].body = "#showtooltip\n/cast [@player] Blessing of Might"
Fire("UPDATE_MACROS"); RunAfters()
check(ActionButton1.icon.__desaturated == false, "it lights up again once a buff is missing")
MACROS[1].body = '/run print("MacroKit: no buffs missing")'
Fire("UPDATE_MACROS"); RunAfters()
SlashCmdList.MACROKIT("dim")
check(ActionButton1.icon.__desaturated == false and MacroKitDB.dimIdle == false, "/macrokit dim turns it off")
SlashCmdList.MACROKIT("dim")
check(ActionButton1.icon.__desaturated == true, "and on again")

-- 0.25.0: the idle macro names are read once per UPDATE_MACROS, so a
-- body change the game hasn't announced yet is not seen until it is.
MACROS[1].body = "#showtooltip\n/cast [@player] Blessing of Might"
ns.RefreshDim()
check(ActionButton1.icon.__desaturated == true, "button refreshes use the names read at the last UPDATE_MACROS")
Fire("UPDATE_MACROS"); RunAfters()
check(ActionButton1.icon.__desaturated == false, "and UPDATE_MACROS reads them again")
MACROS[1].body = '/run print("MacroKit: no buffs missing")'
Fire("UPDATE_MACROS"); RunAfters()
check(ActionButton1.icon.__desaturated == true, "grayed again")

-- Both addons loaded: a button the other addon greyed is left grey.
BizzalDimOwners[ActionButton2] = "GamepadMacros"
ActionButton2.icon.__desaturated = true
Fire("ACTIONBAR_SLOT_CHANGED"); RunAfters()
check(ActionButton2.icon.__desaturated == true, "a button GamepadMacros grayed is left for GamepadMacros to light up")
check(BizzalDimOwners[ActionButton1] == "MacroKit", "a button this addon grayed is marked as its own")
SlashCmdList.MACROKIT("dim")
check(ActionButton1.icon.__desaturated == false and BizzalDimOwners[ActionButton1] == nil, "turning it off lights up its own button")
check(ActionButton2.icon.__desaturated == true, "but not GamepadMacros's")
SlashCmdList.MACROKIT("dim")
BizzalDimOwners[ActionButton2] = nil
ActionButton2.icon.__desaturated = nil

-- Buttons are looked for at login, the first loading screen and when the
-- controller turns on or off; not on every loading screen.
local scans = 0
EnumerateFrames = function(current)
    local list = Frames()
    if current == nil then scans = scans + 1; return list[1] end
    for i, f in ipairs(list) do if f == current then return list[i + 1] end end
end
Fire("PLAYER_ENTERING_WORLD"); RunAfters()
check(scans == 1, "the first loading screen looks for buttons")
Fire("PLAYER_ENTERING_WORLD"); RunAfters()
check(scans == 1, "later loading screens don't look again")
-- The controller layout's round buttons appear with the controller.
local pad = CreateFrame("CheckButton", "PadActionButton1")
pad.action = 1
pad.icon = CreateFrame("Frame"):CreateTexture()
pad.IsObjectType = function(_, kind) return kind == "CheckButton" end
Fire("GAME_PAD_ACTIVE_CHANGED", true); RunAfters()
check(scans >= 2 and pad.icon.__desaturated == true, "turning the controller on finds its buttons and grays an idle one")
local scansBefore = scans
Fire("GAME_PAD_ACTIVE_CHANGED", false); RunAfters()
check(scans > scansBefore, "turning it off looks once too")
scansBefore = scans
for _ = 1, 5 do Fire("GAME_PAD_ACTIVE_CHANGED", true); RunAfters(); Fire("GAME_PAD_ACTIVE_CHANGED", false); RunAfters() end
check(scans == scansBefore, "switching back and forth again doesn't look through every frame again (no stall)")
-- Nothing idle: refreshing is no work, and nothing is greyed.
MACROS[1].body = "#showtooltip\n/cast [@player] Blessing of Might"
Fire("UPDATE_MACROS"); RunAfters()
check(pad.icon.__desaturated == false and ActionButton1.icon.__desaturated == false, "with no idle macro every button is lit")

-- The list scrolled away from under the controller's cursor (seen 31 Dec
-- 2026: the yellow arrow below the window): the cursor comes along.
do
    ns.Look.accent = ns.Look.accent or { 1, 1, 1 }
    local list = ns.Look.List(CreateFrame("Frame"), {})
    list.scroll.GetHeight = function() return 400 end
    list.scroll.GetWidth = function() return 300 end
    local entries = { { head = "First" } }
    for i = 1, 30 do entries[#entries + 1] = { item = i } end
    list:Set(entries, function(row) row.add:Show() end)
    local root, cursor, moves = CreateFrame("Frame"), nil, 0
    root.SmartNavigationOnSelect = function() end
    for _, row in ipairs(list.rows) do
        row.GetParent = function() return root end
        -- (The fake game's frames answer to every name.)
        row.SmartNavigationOnSelect, row.add.SmartNavigationOnSelect = false, false
        row.add.GetParent = function() return row end
    end
    local savedNav, savedPad = SmartNavigation, ns.DPad.PadUI
    ns.DPad.PadUI = function() return true end
    SmartNavigation = { GetCurrentButton = function() return cursor end,
        SetTargetButtonForFrame = function(_, window, to) assert(window == root); cursor = to; moves = moves + 1; list:Reveal(to.lookRow or to) end }
    local function InSight()
        local row = cursor.lookRow or cursor
        return row.top >= list.at and row.top + row.height <= list.at + 400
    end
    local wheel = list.scroll.__scripts.OnMouseWheel
    cursor = list.rows[2]
    wheel(nil, -1)
    check(moves == 0 or InSight(), "keep: a little scroll leaves the cursor in sight")
    for _ = 1, 40 do wheel(nil, -1); local r = cursor.lookRow or cursor; local mid = r.top + r.height / 2; assert(mid >= list.at and mid <= list.at + 400, "lost going down at " .. list.at) end
    check(cursor ~= list.rows[2] and list.at > 0 and list.at == list.total - 400, "keep: scrolled to the end, the cursor came along")
    for _ = 1, 40 do wheel(nil, 1); local r = cursor.lookRow or cursor; local mid = r.top + r.height / 2; assert(mid >= list.at and mid <= list.at + 400, "lost going up at " .. list.at) end
    check(list.at == 0, "keep: and all the way back up")
    cursor = list.rows[2].add
    for _ = 1, 10 do wheel(nil, -1) end
    check(cursor.lookRow.top + 22 >= list.at and cursor.lookRow ~= nil and cursor == cursor.lookRow.add, "keep: from a row's own button to another row's own button")
    list:ScrollTo(0); cursor = list.rows[30]
    check(list:Keep() == true and InSight(), "keep: far below, as in the screenshot")
    moves, cursor = 0, CreateFrame("Button")
    wheel(nil, -1)
    check(moves == 0, "keep: a cursor somewhere else stays there")
    ns.DPad.PadUI = function() return false end
    cursor = list.rows[1]; list:ScrollTo(900); wheel(nil, -1)
    check(moves == 0, "keep: nothing with mouse and keyboard")
    SmartNavigation, ns.DPad.PadUI = savedNav, savedPad
end
