local addonName, ns = ...

-- The rotation macros (Ret Rotation, Prot Rotation) try Judgement and the
-- like on every press, so the game says "Spell is not ready yet" on almost
-- every one. That red text is cleared: from every button while the option
-- "Hide not-ready messages" is on (it starts on), else only from a press of
-- a rotation macro. Other errors are always left alone.
--
-- The macro's name comes from GetActionText: the rotation log showed that
-- GetActionInfo's id for a macro button is not its macro index in Forever,
-- so 0.20.4's GetMacroInfo(id) found no name and nothing was cleared.

local MACROS = { ["Ret Rotation"] = true, ["Prot Rotation"] = true }
local WINDOW = 0.3   -- seconds between the press and the error

-- The game's "not ready" messages, by its own text where it has it.
local function NotReady(message)
    if type(message) ~= "string" then return false end
    for _, key in ipairs({ "ERR_SPELL_COOLDOWN", "ERR_ABILITY_COOLDOWN", "SPELL_FAILED_NOT_READY", "ERR_ITEM_COOLDOWN" }) do
        if _G[key] and message == _G[key] then return true end
    end
    return message == "Spell is not ready yet." or message == "Ability is not ready yet."
        or message:find("^You can't do that yet") ~= nil
end

local lastPress, lastError = -100, -100

local function Clear()
    if UIErrorsFrame and UIErrorsFrame.Clear then pcall(UIErrorsFrame.Clear, UIErrorsFrame) end
end

-- The press and its error come in either order in the same moment; whichever
-- comes second clears it (a frame later, once the text has been shown).
local function Check()
    if math.abs(lastPress - lastError) <= WINDOW then
        lastError = -100
        if C_Timer and C_Timer.After then C_Timer.After(0, Clear) else Clear() end
    end
end

function ns.QuietAll() return ns.db and ns.db.quietNotReady ~= false end

function ns.RotationPressed(slot)
    local ok, kind = pcall(GetActionInfo, slot)
    if not ok or kind ~= "macro" then return end
    local okName, name = pcall(GetActionText, slot)
    if okName and MACROS[name] then
        lastPress = GetTime()
        Check()
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, _, message)
    if event == "PLAYER_LOGIN" then
        pcall(self.RegisterEvent, self, "UI_ERROR_MESSAGE")
        if hooksecurefunc then pcall(hooksecurefunc, "UseAction", function(slot) pcall(ns.RotationPressed, slot) end) end
        return
    end
    if NotReady(message) then
        if ns.QuietAll() then
            -- Now (the game's error frame has usually shown it already) and
            -- again a moment later, in case it hadn't.
            Clear()
            if C_Timer and C_Timer.After then C_Timer.After(0, Clear) end
            return
        end
        lastError = GetTime()
        Check()
    end
end)
