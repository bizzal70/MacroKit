local addonName, ns = ...

-- Lights up a button when its spell's moment comes (0.37.0): spells that can
-- only be used for a short while or at the right time, like Overpower after
-- a dodge or Execute on a nearly dead enemy. A glowing ring round the button,
-- on the controller's round buttons and the ordinary bars, for as long as
-- the spell can be used.
--
-- Whether it can be used is the game's own answer (C_Spell.IsSpellUsable,
-- readable in a fight); nothing is worked out from health or the combat log.
-- Where the game lights the button up itself, this stays out of the way.
-- Only a ring of our own is drawn: the button is not touched.

local M = {}
ns.Moment = M

local SPELLS = {
    WARRIOR = { "Overpower", "Revenge", "Execute", "Victory Rush" },
    PALADIN = { "Hammer of Wrath" },
    ROGUE = { "Riposte" },
    HUNTER = { "Mongoose Bite", "Counterattack" },
}
local EVERY = 0.2          -- seconds between looks while there is an enemy
local AFTER_CAST = 1.6     -- just used: the shared wait hides its own cooldown
local PREVIEW = 10         -- seconds it shows what it looks like
local LOG_MAX = 120

local watched, names = nil, {}   -- [name in the game] = name in the list; by spell id
local rings, lit, quiet = {}, {}, {}
local previewUntil = 0

local function Usable(value) return value ~= nil and not (issecretvalue and issecretvalue(value)) end
local function Now() return GetTime and GetTime() or 0 end
local function On() return ns.db ~= nil and ns.db.moments ~= false end
M.On = On

-- The list for this class, or nil: the other classes have no such spell.
function M.Mine()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and SPELLS[class] or nil
end

local function Watched()
    if not watched then
        watched = {}
        for _, name in ipairs(M.Mine() or {}) do watched[(ns.GameName and ns.GameName(name)) or name] = name end
    end
    return watched
end

local function NameOf(id)
    if names[id] == nil then
        local ok, name = pcall(C_Spell.GetSpellName, id)
        if not (ok and Usable(name)) then return nil end
        names[id] = name
    end
    return names[id]
end

-- The watched spell on a button now (a macro's: the one it will cast).
function M.SpellOn(slot)
    if not slot then return nil end
    local ok, kind, id, sub = pcall(GetActionInfo, slot)
    if not (ok and Usable(kind) and Usable(id)) or type(id) ~= "number" then return nil end
    if kind ~= "spell" and not (kind == "macro" and Usable(sub) and sub == "spell") then return nil end
    local name = NameOf(id)
    if name and Watched()[name] then return name, id end
end

-- A living enemy in your sights. What the game won't say counts as yes: it
-- then answers "can't be used" itself.
local function Enemy()
    local function Ask(check, ...)
        local ok, answer = pcall(check, ...)
        if ok and Usable(answer) then return answer and true or false end
    end
    if Ask(UnitExists, "target") == false then return false end
    if Ask(UnitCanAttack, "player", "target") == false then return false end
    return Ask(UnitIsDead, "target") ~= true
end

-- true, or false and why not.
function M.Ready(name, id)
    local ok, usable, poor = pcall(C_Spell.IsSpellUsable, id)
    if not (ok and Usable(usable)) then return false, "hidden" end
    if not usable then return false, Usable(poor) and poor and "power" or "not now" end
    if quiet[name] and Now() < quiet[name] then return false, "just used" end
    local okCool, cool = pcall(C_Spell.GetSpellCooldown, id)
    if okCool and type(cool) == "table" and Usable(cool.isActive) and cool.isActive
        and not (Usable(cool.isOnGCD) and cool.isOnGCD) then return false, "cooldown" end
    return true
end

-- The game's own glow is on it already.
local function GameGlows(id)
    if not (C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed) then return false end
    local ok, on = pcall(C_SpellActivationOverlay.IsSpellOverlayed, id)
    return ok and Usable(on) and on and true or false
end

---------------------------------------------------------------------------
-- The ring
---------------------------------------------------------------------------

local function Round(button)
    local ok, round = pcall(function() return button.CircleMask and button.CircleMask:IsShown() end)
    return ok and round and true or false
end

local function Ring(button)
    local ring = rings[button]
    if not ring then
        ring = CreateFrame("Frame", nil, button)
        ring:SetPoint("TOPLEFT", -5, 5)
        ring:SetPoint("BOTTOMRIGHT", 5, -5)
        ring:SetFrameLevel((button:GetFrameLevel() or 1) + 8)
        ring:EnableMouse(false)
        ring.parts = {}
        for index = 1, 2 do
            local part = ring:CreateTexture(nil, "OVERLAY", nil, index)
            part:SetAllPoints()
            part:SetBlendMode("ADD")
            part:SetVertexColor(1, 0.85, 0.3)
            ring.parts[index] = part
        end
        local pulse = ring:CreateAnimationGroup()
        pulse:SetLooping("BOUNCE")
        local fade = pulse:CreateAnimation("Alpha")
        fade:SetFromAlpha(1)
        fade:SetToAlpha(0.45)
        fade:SetDuration(0.45)
        ring.pulse = pulse
        ring:Hide()
        rings[button] = ring
    end
    -- The controller's buttons can change shape: the art follows.
    local shape = Round(button) and "circle" or "square"
    if ring.shape ~= shape then
        ring.shape = shape
        ring.parts[1]:SetAtlas("gamepad-actionbar-" .. shape .. "slot-border-selected")
        ring.parts[2]:SetAtlas("gamepad-actionbar-" .. shape .. "slot-casting")
    end
    return ring
end

local function Light(button, on)
    if on then
        local ring = Ring(button)
        if not ring:IsShown() then ring:Show(); ring.pulse:Play() end
    elseif rings[button] and rings[button]:IsShown() then
        rings[button].pulse:Stop()
        rings[button]:Hide()
    end
end

M.Light = Light      -- Dim.lua: Missing Buff while a buff is missing

---------------------------------------------------------------------------
-- Looking
---------------------------------------------------------------------------

-- What was lit and when, to check against the fight (ns.char.momentLog):
-- only while the test log is on (/macrokit log).
local function Note(name, on, why)
    if lit[name] == (on and "lit" or why) then return end
    lit[name] = on and "lit" or why
    if not ns.char or ns.db.rotLogging ~= true then return end
    local log = type(ns.char.momentLog) == "table" and ns.char.momentLog or {}
    ns.char.momentLog = log
    log[#log + 1] = ("%s %.1f %s: %s"):format(date and date("%H:%M:%S") or "", Now() % 1000, name, on and "LIT" or why)
    while #log > LOG_MAX do table.remove(log, 1) end
end

function M.Look()
    if not M.Mine() then return end
    local preview = Now() < previewUntil
    local enemy = On() and Enemy()
    local answers, any = {}, false
    for _, entry in ipairs(ns.ActionButtons or {}) do
        local button, show = entry.button, false
        if (preview or enemy) and button:IsVisible() then
            local name, id = M.SpellOn(ns.ActionSlot(button))
            if name then
                any = true
                if preview then show = true
                else
                    if answers[name] == nil then
                        local ready, why = M.Ready(name, id)
                        if ready and GameGlows(id) then ready, why = false, "the game glows" end
                        answers[name] = ready
                        Note(name, ready, why)
                    end
                    show = answers[name]
                end
            end
        end
        Light(button, show or ns.BuffGlows(button))
    end
    if not enemy then for name in pairs(lit) do Note(name, false, "no enemy") end end
    return any, preview or enemy
end

local frame = CreateFrame("Frame")
frame:Hide()
local since = 0
frame:SetScript("OnUpdate", function(self, elapsed)
    since = since + (elapsed or 0)
    if since < EVERY then return end
    since = 0
    local busy
    ns.Try("light up", function() busy = select(2, M.Look()) end)
    -- Nothing to look at until there is an enemy again (or it went wrong:
    -- noted once in the error log, tried again at the next event).
    if not busy then self:Hide() end
end)
M.frame = frame

local function Wake()
    if not M.Mine() then return end
    since = EVERY       -- at the next frame, once, however many events came
    frame:Show()
end

-- The watched spells on any button, on screen or not.
function M.Elsewhere()
    local found, seen = {}, {}
    for slot = 1, 500 do
        local name = M.SpellOn(slot)
        if name and not seen[name] then seen[name] = true; found[#found + 1] = name end
    end
    return found
end

-- /macrokit light, and the tick in Options: turned on, the buttons show at
-- once what it looks like, no fight needed.
function M.Command()
    if not ns.db then return end
    local mine = M.Mine()
    if not mine then
        ns.Print("Your class has no spell that waits for its moment, like Overpower after a dodge, so there is nothing to light up.")
        return
    end
    ns.db.moments = not On()
    if not On() then
        previewUntil = 0
        M.Look()
        ns.Print("Spells no longer light up when their moment comes.")
        return
    end
    previewUntil = Now() + PREVIEW
    local any = M.Look()
    Wake()
    if any then
        ns.Print("Lit now to show you: this is how they look when their moment comes.")
        return
    end
    -- Not on screen: maybe on another page or bar (a warrior's Victory Rush
    -- on the second page was called "not on your bars", 30 Dec 2026).
    local away = M.Elsewhere()
    if #away > 0 then
        ns.Print(("On. %s is on another page of your buttons: turn to it now and it's lit for a few seconds, to show you."):format(table.concat(away, ", ")))
    else
        ns.Print("On. None of these is on your bars yet: " .. table.concat(mine, ", ") .. ". Once one is, it lights up when you can use it.")
    end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, unit, _, id)
    if event == "PLAYER_LOGIN" then
        -- The 0.37.0 test builds kept it on by default: its lines go.
        if ns.char and ns.db.rotLogging ~= true then ns.char.momentLog = nil end
        if not M.Mine() then return end
        for _, name in ipairs({ "SPELL_UPDATE_USABLE", "SPELL_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED",
                "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED" }) do
            pcall(self.RegisterEvent, self, name)
        end
        pcall(self.RegisterUnitEvent, self, "UNIT_SPELLCAST_SUCCEEDED", "player")
        return
    elseif event == "SPELLS_CHANGED" then
        watched = nil
        return
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local name = unit == "player" and Usable(id) and type(id) == "number" and NameOf(id)
        if not (name and Watched()[name]) then return end
        quiet[name] = Now() + AFTER_CAST
    end
    if On() then Wake() end
end)
