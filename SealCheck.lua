local addonName, ns = ...

-- Seal check (0.22.0), paladins only. For each fight: was Seal of the
-- Crusader judged (Judgement cast while it was the seal on you), and if not,
-- why. Forever hides your auras from addons in a fight, so this is worked
-- out from your casts, failed casts and the game's red messages, which it
-- does show:
--   * Judgement refused "not ready": still cooling down (often from the
--     fight before, when you pull again within its cooldown).
--   * Judgement refused "You can't do that yet": it went before the seal
--     was on you (same press as the seal, a moment too early).
--   * another seal cast before any Judgement landed: the Crusader was
--     replaced, so it was never judged.
-- Kept per character in MacroKitCharDB.seals (the newest MAX fights).
-- /macrokit seals shows them; a short chat line after a fight says when the
-- Crusader was missed (/macrokit seals chat turns that off or on).
-- Only fights with a Crusader in them are kept (0.24.1): a Prot paladin, a
-- plain Seal macro or a level too low for the Crusader is not a "miss". The
-- chat line is only for the Ret Rotation macro, whose opener this checks.

local MAX = 40
local CRUSADER = "Seal of the Crusader"
local ROTATION = "Ret Rotation"
-- A Crusader put up out of combat counts for the fight if the pull comes
-- within this long, with no other seal in between (opener, then Judgement).
local PREPULL = 30

local function Now() return GetTime and GetTime() or 0 end

local function NameOf(id)
    if type(id) ~= "number" then return nil end
    local ok, name
    if C_Spell and C_Spell.GetSpellName then ok, name = pcall(C_Spell.GetSpellName, id) end
    if not (ok and type(name) == "string") and GetSpellInfo then ok, name = pcall(GetSpellInfo, id) end
    if ok and type(name) == "string" and not (issecretvalue and issecretvalue(name)) then return name end
    return nil
end

local function IsPaladin()
    if not UnitClass then return false end
    local _, class = UnitClass("player")
    return class == "PALADIN"
end

local function Kind(text)
    if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then return nil end
    local lower = text:lower()
    if lower:find("not ready", 1, true) or text == _G.ERR_SPELL_COOLDOWN or text == _G.SPELL_FAILED_NOT_READY then return "cooling" end
    if lower:find("can't do that yet", 1, true) then return "early" end
    if lower:find("range", 1, true) then return "range" end
    if lower:find("mana", 1, true) then return "mana" end
    if lower:find("target", 1, true) or lower:find("facing", 1, true) or lower:find("front", 1, true) then return "target" end
    return "other"
end

local WHY = {
    cooling = "Judgement was still cooling down",
    early = "Judgement went a moment before the seal was on you (same press), and was refused",
    range = "Judgement was out of range",
    mana = "not enough mana for Judgement",
    target = "Judgement had no target in front of you",
    other = "Judgement was refused",
}

-- The same reasons, short enough for one chat line.
local SHORT = {
    cooling = "Judgement on cooldown",
    early = "Judgement pressed a moment too early",
    range = "Judgement out of range",
    mana = "no mana for Judgement",
    target = "no target for Judgement",
    other = "Judgement refused",
}

local fight, preCrusader, lastJudge, failAt, failKind, errorAt, errorKind

local function Seals()
    local char = ns.char
    if type(char) ~= "table" then return nil end
    if type(char.seals) ~= "table" then char.seals = {} end
    return char.seals
end

-- Ends the Crusader in progress: judged or missed, and why.
local function Settle(missedBecause)
    local c = fight and fight.crusader
    if not c then return end
    fight.crusader = nil
    if c.judged then
        fight.results[#fight.results + 1] = { ok = true, after = math.floor((c.judged - c.at) * 10 + 0.5) / 10 }
        return
    end
    local why, short
    if c.fail then
        why = WHY[c.fail] or WHY.other
        short = SHORT[c.fail] or SHORT.other
        if c.fail == "cooling" and c.sinceJudge then
            why = why .. (" (your last Judgement was %.1fs before the Crusader went up%s)"):format(
                c.sinceJudge, c.judgeOtherFight and ", in the fight before" or "")
            short = short .. (" (used %.1fs before)"):format(c.sinceJudge)
        end
        why = why .. ", then " .. missedBecause
    elseif missedBecause == "the fight ended" then
        why = "Judgement wasn't cast while the Crusader was up before the fight ended"
    else
        why = "Judgement wasn't cast while the Crusader was up, then " .. missedBecause
    end
    short = short or "no Judgement while it was up"
    fight.results[#fight.results + 1] = { ok = false, why = why, short = short, fail = c.fail }
end

-- A new Crusader: how long since the last Judgement, and whether a
-- Judgement was refused in this same press.
local function NewCrusader()
    local c = { at = Now() }
    if lastJudge then
        c.sinceJudge = math.floor((Now() - lastJudge.at) * 10 + 0.5) / 10
        c.judgeOtherFight = lastJudge.fight ~= nil and lastJudge.fight ~= fight
    end
    -- A Judgement refused in this same press, just before the seal landed.
    -- (In game the refusal comes about 0.1s before the seal's cast.)
    if failAt and Now() - failAt <= 0.5 then c.fail = failKind or (errorAt and Now() - errorAt <= 0.5 and errorKind) or "other" end
    return c
end

-- The Crusader that Judgement, a refusal or a red message applies to.
local function OpenCrusader()
    local c = fight and fight.crusader or (not fight and preCrusader)
    if c and not c.judged then return c end
    return nil
end

-- Whether this character has MacroKit's Ret Rotation macro.
local function HasRotation()
    local made = type(ns.char) == "table" and ns.char.made
    if type(made) ~= "table" or not made[ROTATION] then return false end
    return not ns.Exists or ns.Exists(ROTATION)
end

local function Start()
    fight = { start = Now(), results = {}, seals = 0 }
    -- The pull often starts with the Crusader already up: cast just before,
    -- out of combat, and judged as the opener.
    local pre = preCrusader
    preCrusader = nil
    if pre and Now() - pre.at <= PREPULL then
        fight.crusader = pre
        fight.seals = 1
    end
end

local function Stop()
    if not fight then return end
    Settle("the fight ended")
    local list = Seals()
    local f = fight
    fight = nil
    if not list then return end
    local entry = { at = date and date("%m-%d %H:%M:%S") or "", length = math.floor((Now() - f.start) * 10 + 0.5) / 10 }
    -- No Crusader at all: nothing to judge, so nothing is kept. Prot, a plain
    -- Seal macro or a level without the Crusader would otherwise be a "miss"
    -- after every fight.
    if #f.results == 0 then return end
    local first = f.results[1]
    entry.ok, entry.why, entry.after, entry.fail = first.ok, first.why, first.after, first.fail
    if #f.results > 1 then entry.more = #f.results - 1 end
    list[#list + 1] = entry
    while #list > MAX do table.remove(list, 1) end
    -- The chat line is short; the full reason is in /macrokit seals.
    if not entry.ok and ns.char.sealChat ~= false and ns.Print and HasRotation() then
        ns.Print("|cffff8800Crusader not judged:|r " .. (first.short or "no Judgement while it was up") .. ". /macrokit seals for more")
    end
end

-- Out of combat only the Crusader (and what ends it) is remembered, for
-- the pull that may follow.
local function OnCastOutOfCombat(name)
    if name == "Judgement" then
        lastJudge = { at = Now() }
        local c = OpenCrusader()
        if c then c.judged = Now() end
    elseif name == CRUSADER then
        preCrusader = NewCrusader()
    elseif name:find("^Seal of") then
        preCrusader = nil
    end
end

local function OnCast(name)
    if not name then return end
    if not fight then return OnCastOutOfCombat(name) end
    if name == "Judgement" then
        lastJudge = { at = Now(), fight = fight }
        local c = OpenCrusader()
        if c then c.judged = Now() end
        return
    end
    if name:find("^Seal of") then
        fight.seals = fight.seals + 1
        if name == CRUSADER then
            Settle("you cast the Crusader again")
            fight.crusader = NewCrusader()
        elseif fight.crusader then
            Settle(name .. " replaced it")
        end
    end
end

local function OnJudgementFailed()
    failAt, failKind = Now(), (errorAt == Now()) and errorKind or nil
    local c = OpenCrusader()
    if c then c.fail = failKind or c.fail or "other" end
end

local function OnError(text)
    errorAt, errorKind = Now(), Kind(text)
    -- The message can come after the failed cast in the same moment.
    if failAt == Now() and errorKind then
        failKind = errorKind
        local c = OpenCrusader()
        if c then c.fail = errorKind end
    end
end

-- One named handler (no new closure per event); run under pcall so a
-- surprise in the game's data never breaks the frame.
local function Handle(event, a, b, c)
    if event == "PLAYER_REGEN_DISABLED" then
        Start()
    elseif event == "PLAYER_REGEN_ENABLED" then
        Stop()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a == "player" then OnCast(NameOf(c)) end
    elseif event == "UNIT_SPELLCAST_FAILED" then
        if a == "player" and NameOf(c) == "Judgement" then OnJudgementFailed() end
    elseif event == "UI_ERROR_MESSAGE" then
        OnError(b)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, a, b, c)
    if event == "PLAYER_LOGIN" then
        if not IsPaladin() then return end
        for _, name in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UI_ERROR_MESSAGE" }) do
            pcall(self.RegisterEvent, self, name)
        end
        for _, name in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_FAILED" }) do
            local ok = self.RegisterUnitEvent and pcall(self.RegisterUnitEvent, self, name, "player")
            if not ok then pcall(self.RegisterEvent, self, name) end
        end
        return
    end
    pcall(Handle, event, a, b, c)
end)

-- /macrokit seals [chat|clear]
function ns.SealCommand(rest)
    if rest == "chat" then
        ns.char.sealChat = ns.char.sealChat == false
        ns.Print(ns.char.sealChat and "A chat line after a fight when the Crusader wasn't judged: on."
            or "A chat line after a fight when the Crusader wasn't judged: off (/macrokit seals still shows them).")
        return
    end
    local list = Seals() or {}
    if rest == "clear" then
        for i = #list, 1, -1 do list[i] = nil end
        ns.Print("Seal check cleared.")
        return
    end
    if not IsPaladin() then ns.Print("The seal check is for paladins.") return end
    if #list == 0 then ns.Print("No fights checked yet: fight something with your rotation macro, then /macrokit seals.") return end
    local judged, counts = 0, {}
    for _, e in ipairs(list) do
        if e.ok then judged = judged + 1 else
            local key = e.fail or (e.why and e.why:find("no Seal of the Crusader", 1, true) and "none") or "notpressed"
            counts[key] = (counts[key] or 0) + 1
        end
    end
    ns.Print(("Seal of the Crusader judged in %d of the last %d fights."):format(judged, #list))
    local NAMES = { cooling = "Judgement still cooling down", early = "Judgement a moment too early (same press)",
        none = "no Crusader (sequence not at its start)", notpressed = "no Judgement while it was up",
        range = "out of range", mana = "no mana", target = "no target", other = "Judgement refused" }
    for key, n in pairs(counts) do ns.Print(("  missed %d: %s"):format(n, NAMES[key] or key)) end
    ns.Print("Last fights, newest last:")
    for i = math.max(1, #list - 7), #list do
        local e = list[i]
        ns.Print(("  %s  %s"):format(e.at or "", e.ok and ("|cff33ff33judged|r" .. (e.after and (" after %.1fs"):format(e.after) or ""))
            or ("|cffff8800missed|r: " .. tostring(e.why))))
    end
end
