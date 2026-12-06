local addonName, ns = ...

-- A test log for the rotation macros (Ret Rotation, Prot Rotation): what
-- was cast, what failed and why, target and combat changes, the seal on you,
-- the judgement on the target, and which step each rotation macro will cast
-- next. Kept in MacroKitDB.rotLog (the last MAX lines), so it can be read
-- from the saved data after a /reload or logout. /macrokit log turns it on
-- or off (off unless turned on). Every look at the game is wrapped in pcall: in a fight Forever may
-- refuse some of them, and the log must never get in the way.

local MAX = 1500
local DumpBodies, HookSaves
local MACROS = { "Ret Rotation", "Prot Rotation" }

local start = GetTime and GetTime() or 0

local function On() return ns.db and ns.db.rotLogging == true end

local function SpellName(id)
    if type(id) ~= "number" then return tostring(id) end
    if C_Spell and C_Spell.GetSpellName then
        local ok, name = pcall(C_Spell.GetSpellName, id)
        if ok and name then return name end
    end
    if GetSpellInfo then
        local ok, name = pcall(GetSpellInfo, id)
        if ok and name then return name end
    end
    return "spell " .. id
end

-- Auras on a unit whose name has one of the words, as "A, B".
local function Auras(unit, filter, words)
    local found = {}
    pcall(function()
        for index = 1, 40 do
            local aura = C_UnitAuras.GetAuraDataByIndex(unit, index, filter)
            if not aura then break end
            local name = tostring(aura.name)
            for _, word in ipairs(words) do
                if name:find(word, 1, true) then
                    local left = ""
                    if type(aura.expirationTime) == "number" and aura.expirationTime > 0 then
                        left = (" %.0fs"):format(aura.expirationTime - GetTime())
                    end
                    found[#found + 1] = name .. left
                    break
                end
            end
        end
    end)
    return #found > 0 and table.concat(found, ", ") or "none"
end

-- What each rotation macro will cast next.
local function NextSteps()
    local parts = {}
    for _, name in ipairs(MACROS) do
        pcall(function()
            local index = GetMacroIndexByName(name)
            if index and index > 0 then
                local id = GetMacroSpell(index)
                parts[#parts + 1] = name:gsub(" Rotation", "") .. " next: " .. (id and (SpellName(id) .. " #" .. id) or "?")
            end
        end)
    end
    return table.concat(parts, "; ")
end

local function TargetText()
    local text = "no target"
    pcall(function()
        if UnitExists("target") then
            text = tostring(UnitName("target"))
            if UnitIsDead("target") then text = text .. " (dead)" end
        end
    end)
    return text
end

local function Write(what)
    if not On() or not ns.db then return end
    local log = ns.db.rotLog
    if type(log) ~= "table" then log = {}; ns.db.rotLog = log end
    local fighting = InCombatLockdown() and "fight" or "calm"
    local line = ("%8.2f %s | %s | seal: %s | target: %s, judged: %s | %s"):format(
        GetTime() - start, what, fighting, Auras("player", "HELPFUL", { "Seal" }), TargetText(),
        Auras("target", "HARMFUL", { "Judgement" }), NextSteps())
    log[#log + 1] = line
    while #log > MAX do table.remove(log, 1) end
end
ns.RotationLogWrite = Write

-- Presses of an action button holding one of the rotation macros.
local function HookPresses()
    if not hooksecurefunc then return end
    pcall(hooksecurefunc, "UseAction", function(slot)
        if not On() then return end
        pcall(function()
            local kind, id = GetActionInfo(slot)
            if kind == "macro" then
                local name = GetActionText(slot) or GetMacroInfo(id)
                Write("PRESS " .. tostring(name) .. " (button " .. tostring(slot) .. ")")
            end
        end)
    end)
end

-- Each rotation macro's text, when it differs from what was last logged
-- (always at login): shows whether anything rewrote it.
local lastBody = {}
DumpBodies = function(why)
    for _, name in ipairs(MACROS) do
        pcall(function()
            local index = GetMacroIndexByName(name)
            if not index or index == 0 then return end
            local _, _, body = GetMacroInfo(index)
            body = tostring(body)
            if why == "AT LOGIN" or body ~= lastBody[name] then
                lastBody[name] = body
                Write("TEXT " .. why .. " " .. name .. ": " .. body:gsub("%c+", " || "))
            end
        end)
    end
end

-- MacroKit (or anything) saving or making a rotation macro.
HookSaves = function()
    if not hooksecurefunc then return end
    pcall(hooksecurefunc, "EditMacro", function(index, _, _, body)
        if not On() then return end
        pcall(function()
            local name = type(index) == "number" and GetMacroInfo(index) or tostring(index)
            for _, wanted in ipairs(MACROS) do
                if name == wanted then Write("SAVED " .. name .. (body and "" or " (no text given)")) end
            end
        end)
    end)
    pcall(hooksecurefunc, "CreateMacro", function(name)
        if not On() then return end
        for _, wanted in ipairs(MACROS) do
            if name == wanted then Write("MADE " .. name) end
        end
    end)
end

local lastSeal
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        -- The 0.20.0 test builds kept it on by default under another name:
        -- that and its lines go.
        if ns.db and ns.db.rotLogOn ~= nil then ns.db.rotLogOn, ns.db.rotLog = nil, nil end
        for _, name in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_FAILED",
                "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED", "UI_ERROR_MESSAGE",
                "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_AURA",
                "LEARNED_SPELL_IN_TAB", "LEARNED_SPELL_IN_SKILL_LINE", "TRAINER_CLOSED", "PLAYER_LEVEL_UP", "UPDATE_MACROS" }) do
            -- Unit events only for you (in a group they come for everyone).
            local ok = name:find("^UNIT_") and self.RegisterUnitEvent
                and pcall(self.RegisterUnitEvent, self, name, "player")
            if not ok then pcall(self.RegisterEvent, self, name) end
        end
        HookPresses()
        HookSaves()
        if On() then
            Write("LOGIN (MacroKit " .. tostring(C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version")) .. ")")
            ns.Print("Recording a rotation test log. /reload to save it; /macrokit log turns it off.")
            DumpBodies("AT LOGIN")
        end
        return
    end
    if not On() then return end
    local a, b, c, d = ...
    if event == "UNIT_SPELLCAST_SENT" then
        if a == "player" then Write("SENT " .. SpellName(d) .. " #" .. tostring(d)) end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a == "player" then
            local name = SpellName(c)
            -- Seal and judgement auras land a moment later.
            Write("CAST " .. name .. " #" .. tostring(c))
            if C_Timer then C_Timer.After(0.3, function() Write("  after " .. name) end) end
        end
    elseif event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_FAILED_QUIET" or event == "UNIT_SPELLCAST_INTERRUPTED" then
        if a == "player" then Write(event:gsub("UNIT_SPELLCAST_", "") .. " " .. SpellName(c) .. " #" .. tostring(c)) end
    elseif event == "UI_ERROR_MESSAGE" then
        Write("ERROR " .. tostring(b))
    elseif event == "PLAYER_TARGET_CHANGED" then
        Write("TARGET -> " .. TargetText())
    elseif event == "PLAYER_REGEN_DISABLED" then
        Write("FIGHT STARTS")
    elseif event == "PLAYER_REGEN_ENABLED" then
        Write("FIGHT ENDS")
    elseif event == "LEARNED_SPELL_IN_TAB" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
        Write("LEARNED " .. SpellName(a) .. " #" .. tostring(a))
    elseif event == "TRAINER_CLOSED" or event == "PLAYER_LEVEL_UP" then
        Write(event .. (a and (" " .. tostring(a)) or ""))
    elseif event == "UPDATE_MACROS" then
        DumpBodies("MACROS CHANGED")
    elseif event == "UNIT_AURA" and a == "player" then
        local seal = Auras("player", "HELPFUL", { "Seal" }):gsub(" %d+s", "")
        if seal ~= lastSeal then
            lastSeal = seal
            Write("SEAL NOW " .. seal)
        end
    end
end)

-- /macrokit log: on or off; /macrokit log clear: empties it.
function ns.RotationLogCommand(rest)
    if rest == "clear" then
        ns.db.rotLog = {}
        ns.Print("Rotation test log cleared.")
        return
    end
    ns.db.rotLogging = not On()
    ns.Print(On() and "Recording the rotation test log. /reload to save it." or "Rotation test log off.")
end
