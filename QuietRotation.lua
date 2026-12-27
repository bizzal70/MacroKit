local addonName, ns = ...

-- The rotation macros (every "<Class> Rotation") try spells that aren't ready, and the
-- like on every press, so the game says "Spell is not ready yet" on almost
-- every one. That red text is cleared (other messages showing are put back): from every button while the option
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

-- The error frame can only be cleared as a whole, so the other messages it
-- is showing ("Out of range.", "Kobolds slain: 5/8") are noted as they come
-- and put back after a clear.
local SHOWN_FOR = 4   -- seconds a message is noted for (about how long it shows)
local shown = {}      -- { text, r, g, b, id, at }, oldest first
local replaying = false

local function Note(_, text, r, g, b, _, id)
    if replaying or type(text) ~= "string" or NotReady(text) then return end
    local now = GetTime()
    local keep = {}
    for _, entry in ipairs(shown) do
        if now - entry.at < SHOWN_FOR and entry.text ~= text then keep[#keep + 1] = entry end
    end
    keep[#keep + 1] = { text = text, r = r, g = g, b = b, id = id, at = now }
    while #keep > 5 do table.remove(keep, 1) end
    shown = keep
end
ns.NoteErrorText = Note

local function Clear()
    if not (UIErrorsFrame and UIErrorsFrame.Clear) then return end
    pcall(UIErrorsFrame.Clear, UIErrorsFrame)
    if not UIErrorsFrame.AddMessage then return end
    local now = GetTime()
    replaying = true
    for _, entry in ipairs(shown) do
        if now - entry.at < SHOWN_FOR then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, entry.text, entry.r, entry.g, entry.b, 1, entry.id)
        end
    end
    replaying = false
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
    if okName and (MACROS[name] or (type(name) == "string" and name:find(" Rotation$"))) then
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
        if hooksecurefunc and UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(hooksecurefunc, UIErrorsFrame, "AddMessage", function(...) pcall(Note, ...) end)
        end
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
