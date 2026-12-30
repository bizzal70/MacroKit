-- The training planner (Training.lua).
local SERVICES, LEVEL, MONEY = {}, 10, 600
UnitLevel = function() return LEVEL end
GetMoney = function() return MONEY end
time = function() return 1800000000 + (AT or 0) end
date = date or os.date
UnitName = function() return "Demisette" end
UnitFactionGroup = function() return SIDE or "Alliance" end
local HERE = { map = 37, x = 0.5, y = 0.25 }
local function Point(x, y) return { GetXY = function() return x, y end } end
C_Map = { GetBestMapForUnit = function() return HERE.map end, GetPlayerMapPosition = function() return Point(HERE.x, HERE.y) end,
    GetMapInfo = function(map) return { name = map == 37 and "Elwynn Forest" or "Durotar" } end,
    GetWorldPosFromMapPos = function(map, spot) local x, y = spot:GetXY(); return map == 37 and 0 or 1, Point(x * 1000, y * 1000) end,
    SetUserWaypoint = function(point) PIN = point end }
CreateVector2D = Point
UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { map = map, x = x, y = y } end }
C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) TRACKED = on end }
C_TooltipInfo = { GetUnit = function() return { lines = { { leftText = "Demisette" }, { leftText = TITLE or "Warlock Trainer" } } } end }
C_Spell.GetSpellName = function(id) for name, spell in pairs(SPELL_IDS) do if spell == id then return name end end end
GetNumTrainerServices = function() return #SERVICES end
GetTrainerServiceInfo = function(i) local s = SERVICES[i]; return s[1], s[2], 136000 + i, s[3], s[4] end
GetTrainerServiceCost = function(i) return SERVICES[i][5] end
GetTrainerServiceDescription = function(i) return "What " .. SERVICES[i][1] .. "\ndoes." end
GetTrainerServiceNumAbilityReq = function(i) return SERVICES[i][6] and 1 or 0 end
GetTrainerServiceAbilityReq = function(i) return SERVICES[i][6], false end
GetTrainerServiceTypeFilter = function() return true end
IsTradeskillTrainer = function() return TRADE or false end

CLASS, SPEC = "WARLOCK", nil
CLASS_NAMES.WARLOCK = "Warlock"
RAID_CLASS_COLORS.WARLOCK = { r = 0.5, g = 0.5, b = 0.9 }
Learn("Shadow Bolt", "Immolate", "Corruption")
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local T = ns.Training
Fire("ADDON_LOADED", "MacroKit")
ns.char.auto = false; ns.db.howToDue = nil

check(T.Plan() == nil and T.Place() == nil, "training: nothing is claimed before a visit")
ns.ToggleWindow()
local win = ns.WindowParts().window
local function Open() if not T.page:IsShown() then win.train.__scripts.OnClick(win.train) end; T.page.__scripts.OnShow(T.page) end
Open()
check(T.page.list.empty:IsShown() and T.page.list.empty:GetText():find("Talk to your class trainer once", 1, true), "training: it says how to start")
check(not T.page.way:IsShown(), "training: no way there is offered yet")

SERVICES = {
    { "Demon Skin", "available", 10, "Rank 2", 300 }, { "Drain Soul", "available", 10, "Rank 1", 300 }, { "Immolate", "available", 10, "Rank 2", 300 },
    { "Create Healthstone", "unavailable", 10, "Rank 1", 300, "Drain Soul" },
    { "Curse of Weakness", "unavailable", 12, "Rank 2", 800 }, { "Shadow Bolt", "unavailable", 12, "Rank 3", 800 },
    { "Fear", "unavailable", 30, "Rank 2", 90000 }, { "Shadowburn", "unavailable", 60, "Rank 5", 10000 }, { "Bane", "used", 4, "Rank 1", 1 },
}
local function Visit() Fire("TRAINER_SHOW"); RunAfters(); Fire("TRAINER_UPDATE"); RunAfters() end
ACTIONS[3] = { kind = "macro", id = 900, text = "Bolt" }
CreateMacro("Bolt", 1, "/cast Shadow Bolt", true)
ACTIONS[1] = { kind = "spell", id = SPELL_IDS["Immolate"] }
Visit()
local plan = T.Plan(nil, MONEY)
check(#plan.now == 3 and #plan.blocked == 1 and #plan.levels == 1 and plan.levels[1].level == 12 and plan.later.count == 2, "training: sorted into now, not yet, the next levels and later")
check(plan.now[1].spell.name == "Immolate" and plan.now[1].why == "On your bars", "training: what is on your bars comes first")
check(plan.levels[1].spells[1].spell.name == "Shadow Bolt" and plan.levels[1].spells[1].why == "In your Bolt macro", "training: a spell in a macro on your bars counts too")
check(T.NowWords(plan, MONEY) == "Learn now: 3 spells, 9s. You have 6s: enough for the first 2.", "training: " .. T.NowWords(plan, MONEY))
check(plan.now[2].affordable and not plan.now[3].affordable, "training: marked down to where the money ends")
check(T.NowWords(T.Plan(nil, 5000), 5000):find("You have enough.", 1, true) and T.NowWords(T.Plan(nil, 0), 0):find("no money: not enough yet", 1, true), "training: with plenty, and with none")
Open()
local texts = {}
for _, head in ipairs(T.page.list.heads) do if head:IsShown() then texts[#texts + 1] = head.text:GetText() end end
check(texts[2] == "Not yet: something else first" and texts[3] == "Level 12: 2 spells, 16s" and texts[4] == "Later levels: 2 spells, 10g in all", "training: the headings: " .. table.concat(texts, " / "))
local rows = T.page.list.rows
check(rows[3].status:GetText():find("save up", 1, true) and rows[4].desc:GetText() == "Learn Drain Soul first", "training: says to save up, and what is missing")
check(not rows[1].add:IsShown() and win.padFirst() == rows[1] and ns.PadHints.Words(rows[1]) == "Back", "training: the cursor starts on the first; no button that does nothing")
win.SmartNavigationOnSelect(win, rows[1])
check(T.page.says:GetText():find("What Immolate does.", 1, true), "training: what the spell under the cursor does, on one line")

-- The way there.
check(T.page.way:IsShown() and T.page.where:GetText() == "Demisette in Elwynn Forest", "training: who and where")
local said = T.ShowWay()
check(PIN and PIN.map == 37 and PIN.x == 0.5 and TRACKED and said == "On your map now: Demisette in Elwynn Forest.", "training: a pin on the map: " .. said)
SIDE = "Horde"
check(T.Place() == nil, "training: not the other faction's trainer")
SIDE = nil

-- Bought one: the list follows.
table.remove(SERVICES, 3); Fire("TRAINER_UPDATE"); RunAfters()
check(#T.Plan(nil, MONEY).now == 2, "training: what you buy leaves the list")
Fire("TRAINER_CLOSED")

-- Someone else's trainer.
TITLE = "Demon Trainer"; SERVICES = { { "Firebolt", "available", 8, "Rank 2", 100 }, { "Torment", "available", 10, "Rank 1", 100 } }
Visit(); Fire("TRAINER_CLOSED")
check(#T.Plan(nil, MONEY).now == 2 and #ns.db.trainers.WARLOCK == 1, "training: a demon trainer doesn't take its place")
TRADE = true; Visit(); Fire("TRAINER_CLOSED"); TRADE = false
check(#T.Plan(nil, MONEY).now == 2, "training: nor a profession trainer")

-- A level up.
local before = #PRINTED
Fire("PLAYER_LEVEL_UP", 11); check(#PRINTED == before, "training: a level with nothing new says nothing")
Fire("PLAYER_LEVEL_UP", 12)
check(PRINTED[#PRINTED]:find("Level 12: 2 spells to learn at your trainer, 16s. Demisette in Elwynn Forest.", 1, true), "training: a level with new spells says so: " .. PRINTED[#PRINTED])
LEVEL = 12
check(#T.Plan(nil, 0).now == 4, "training: and they move to Learn now")

-- The Toolkit's list, when it is the newer one.
BizzalsForeverToolkitCharDB = { trainer = { level = 12, when = time() + 5000, list = { { name = "Fear", rank = "Rank 1", level = 8, now = true, cost = 100 } } } }
check(#T.Plan(nil, 0).now == 1, "training: a newer list from the Toolkit is used")
T.Refresh()
check(rows[1].train.spell.name == "Fear" and rows[1].icon ~= nil, "training: and can be shown without its picture and words")
BizzalsForeverToolkitCharDB = "broken"
check(#T.Plan(nil, 0).now == 4, "training: anything odd there is passed over")

-- Every opening.
for time = 1, 3 do
    ns.ToggleWindow()
    if win.__scripts.OnHide then win.__scripts.OnHide(win) end
    ns.ToggleWindow()
    assert(not T.page:IsShown(), "a fresh start each time")
end
check(true, "training: closed with the window")
SlashCmdList.MACROKIT("training")
check(T.page:IsShown() and win.padHints().close == "Back" and win.padBack() == true and not T.page:IsShown(), "training: /macrokit training, and B goes back")
