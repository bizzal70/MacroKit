-- Lighting up a spell when its moment comes (Moment.lua).
CLASS = "WARRIOR"; CLASS_NAMES.WARRIOR = "Warrior"
Learn("Overpower", "Revenge", "Execute", "Heroic Strike")
local CAN, POOR, COOL, TARGET, HOSTILE, DEAD, GLOWS = {}, {}, {}, true, true, false, {}
C_Spell.GetSpellName = function(id) for name, spell in pairs(SPELL_IDS) do if spell == id then return name end end end
C_Spell.IsSpellUsable = function(id) return CAN[id] or false, POOR[id] or false end
C_Spell.GetSpellCooldown = function(id) return COOL[id] or { isActive = false } end
C_SpellActivationOverlay = { IsSpellOverlayed = function(id) return GLOWS[id] or false end }
UnitExists = function() return TARGET end
UnitCanAttack = function() return HOSTILE end
UnitIsDead = function() return DEAD end
local TIME = 100
GetTime = function() return TIME end
local OVER, REV, EXE = SPELL_IDS["Overpower"], SPELL_IDS["Revenge"], SPELL_IDS["Execute"]
ACTIONS[1] = { kind = "spell", id = OVER }
ACTIONS[2] = { kind = "macro", id = REV, sub = "spell", text = "Prot Rotation" }
ACTIONS[3] = { kind = "spell", id = SPELL_IDS["Heroic Strike"] }
GetActionInfo = function(slot) local a = ACTIONS[slot]; if a then return a.kind, a.id, a.sub end end
for i = 1, 3 do
    local b = CreateFrame("CheckButton", "ActionButton" .. i)
    b.action = i; b.icon = CreateFrame("Frame"):CreateTexture()
    b.IsVisible = function() return not b.gone end
end
ActionButton1.CircleMask = { IsShown = function() return true end }
local ns = LoadAddon(ADDON_DIR, "MacroKit")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local M = ns.Moment
Fire("ADDON_LOADED", "MacroKit")
ns.char.momentLog = { "old" }
Fire("PLAYER_LOGIN"); RunAfters()
check(ns.char.momentLog == nil, "moment: the test builds' log is cleared away")
check(#ns.ActionButtons >= 3, "moment: knows the buttons")
local made = {}
local create = CreateFrame
CreateFrame = function(kind, name, parent, ...) local f = create(kind, name, parent, ...); if parent then made[parent] = f end return f end
local function Lit(button) return made[button] ~= nil and made[button]:IsShown() and true or false end
local function Tick() M.frame.__scripts.OnUpdate(M.frame, 1) end

Tick()
check(not Lit(ActionButton1) and not Lit(ActionButton2), "moment: nothing lit while nothing can be used")
CAN[OVER] = true; Tick()
check(Lit(ActionButton1) and not Lit(ActionButton2), "moment: a dodge: Overpower lights, Revenge doesn't")
check(made[ActionButton1].shape == "circle", "moment: a round button gets a round ring")
CAN[OVER] = false; Tick()
check(not Lit(ActionButton1), "moment: the moment is over, the ring goes")
CAN[REV] = true; CAN[SPELL_IDS["Heroic Strike"]] = true; Tick()
check(Lit(ActionButton2) and made[ActionButton2].shape == "square", "moment: a macro that casts Revenge next lights up too")
check(not Lit(ActionButton3), "moment: an ordinary spell never does")
ACTIONS[2].id = SPELL_IDS["Heroic Strike"]; Tick()
check(not Lit(ActionButton2), "moment: the rotation has moved on: no longer")
ACTIONS[2].id = REV; Tick()
CAN[REV], POOR[REV] = false, true; Tick()
check(not Lit(ActionButton2), "moment: not without the Rage for it")
CAN[REV], POOR[REV] = true, false
COOL[REV] = { isActive = true, isOnGCD = false }; Tick()
check(not Lit(ActionButton2), "moment: not while it cools down")
COOL[REV] = { isActive = true, isOnGCD = true }; Tick()
check(Lit(ActionButton2), "moment: the short wait every spell shares doesn't count")
Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", REV); Tick()
check(not Lit(ActionButton2), "moment: used: out at once")
TIME = TIME + 2; COOL[REV] = nil; Tick()
check(Lit(ActionButton2), "moment: and back when it is ready again")
GLOWS[REV] = true; Tick()
check(not Lit(ActionButton2), "moment: where the game glows itself, ours stays out")
GLOWS[REV] = nil

-- What the game hides or refuses never lights a button.
local real, secret = C_Spell.IsSpellUsable, {}
issecretvalue = function(value) return value == secret end
C_Spell.IsSpellUsable = function() return secret, secret end; Tick()
check(not Lit(ActionButton2), "moment: hidden by the game: not lit")
C_Spell.IsSpellUsable = function() error("no") end; Tick()
check(not Lit(ActionButton2), "moment: refused by the game: not lit, no error")
C_Spell.IsSpellUsable = real; Tick()

-- Enemies.
DEAD = true; Tick(); check(not Lit(ActionButton2), "moment: a dead target: out")
check(not M.frame:IsShown(), "moment: with no enemy it stops looking")
DEAD = false; Fire("PLAYER_TARGET_CHANGED"); check(M.frame:IsShown(), "moment: a new target wakes it")
Tick(); check(Lit(ActionButton2), "moment: and it lights again")
HOSTILE = false; Tick(); check(not Lit(ActionButton2), "moment: a friend: out"); HOSTILE = true
ActionButton2.gone = true; Tick(); check(not Lit(ActionButton2), "moment: a hidden button is passed over"); ActionButton2.gone = nil

-- Turning it off and on.
Fire("PLAYER_TARGET_CHANGED"); Tick()
SlashCmdList.MACROKIT("light")
check(not M.On() and not Lit(ActionButton2), "moment: off puts it out")
CAN = {}; TARGET = false
SlashCmdList.MACROKIT("light")
check(M.On() and Lit(ActionButton1) and Lit(ActionButton2) and not Lit(ActionButton3), "moment: turned on, it shows what it looks like, no fight needed")
TIME = TIME + 11; Tick()
check(not Lit(ActionButton1) and not Lit(ActionButton2), "moment: for a few seconds only")
-- On a page that isn't on screen.
local kept = ACTIONS
ACTIONS = { [278] = { kind = "macro", id = REV, sub = "spell", text = "Revenge" } }
SlashCmdList.MACROKIT("light"); SlashCmdList.MACROKIT("light")
check(PRINTED[#PRINTED]:find("Revenge is on another page of your buttons", 1, true), "moment: on another page: it says so, not that it's missing")
ACTIONS[1] = kept[2]; Tick()
check(Lit(ActionButton1), "moment: turn to that page and it is lit")
TIME = TIME + 11; Tick()
ACTIONS = {}
SlashCmdList.MACROKIT("light"); SlashCmdList.MACROKIT("light")
check(PRINTED[#PRINTED]:find("None of these is on your bars yet: Overpower, Revenge, Execute, Victory Rush", 1, true), "moment: with none on the bars it says which")
check(ns.char.momentLog == nil, "moment: no log is kept")
ns.db.rotLogging = true
ACTIONS = { [1] = { kind = "spell", id = OVER } }
TARGET, CAN[OVER] = true, true; Fire("PLAYER_TARGET_CHANGED"); TIME = TIME + 11; Tick()
check(ns.char.momentLog and ns.char.momentLog[#ns.char.momentLog]:find("Overpower: LIT", 1, true), "moment: except with the test log on")
ns.db.rotLogging = false
-- A class with no such spell.
CLASS = "MAGE"
check(M.Mine() == nil and M.Look() == nil, "moment: a mage: no work at all")
SlashCmdList.MACROKIT("light")
check(PRINTED[#PRINTED]:find("Your class has no spell", 1, true), "moment: and it says so")
