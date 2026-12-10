-- Guardian: current stance, plus block and parry "response" tiers 1-3.
-- When any tier of a response is available, its group glows gold so the
-- reactive skills it unlocks are hard to miss.
--
-- API (third-party reference, verify in-game): GuardianAttributes:GetStance(),
-- IsBlockTier1..3Available(), IsParryTier1..3Available(); events StanceChanged
-- and IsBlockTierNAvailableChanged / IsParryTierNAvailableChanged. Other classes
-- in that reference use "IsXTierNChanged" instead, so both spellings are hooked
-- (hooking an event that doesn't exist is harmless). No evade API is listed.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Call = A.SafeCall
local Stance = A.ClassResources.Stance

local PAD = 4
local ROW_H = 18
local PIP = 14
local LABEL_W = 60
local TIERS = 3
local RESPONSES = { "Block", "Parry" }
-- Each response has its own colour (DESIGN.md §5: block steel, parry gold).
local RESPONSE_COLOR = { Block = "blockResponse", Parry = "parryResponse" }

local Guardian = {}
Guardian.__index = Guardian
A.ClassResources.handlers.Guardian = Guardian

function Guardian.New(parent, attrs, width, owner)
    local self = setmetatable({}, Guardian)
    self.attrs = attrs
    self.owner = owner .. ".Guardian"
    self.active = false
    self.controls = {}

    self.stance = Widgets.Label(parent, "small", "textDim", "MiddleLeft")
    self.stance:SetPosition(PAD, PAD)
    self.stance:SetSize(width - 2 * PAD, ROW_H)
    table.insert(self.controls, self.stance)

    self.groups = {}
    local groupW = math.floor((width - 3 * PAD) / 2)
    local y = PAD + ROW_H + PAD
    for i, response in ipairs(RESPONSES) do
        local x = PAD + (i - 1) * (groupW + PAD)
        local glow = Widgets.Box(parent, "responseGlow")
        glow:SetPosition(x, y)
        glow:SetSize(groupW, ROW_H)
        glow:SetVisible(false)
        local label = Widgets.Label(parent, "small", "textDim", "MiddleLeft")
        label:SetPosition(x + PAD, y)
        label:SetSize(LABEL_W, ROW_H)
        label:SetText(L[response])
        local pips = Widgets.Pips(parent, TIERS, RESPONSE_COLOR[response])
        pips:SetBounds(x + PAD + LABEL_W, y + (ROW_H - PIP) / 2, PIP, PAD)
        self.groups[i] = { name = response, glow = glow, label = label, pips = pips, states = {},
            flash = Widgets.Flash(glow, "responseGlow", A.Theme.colors.responseGlow[4]) }
        table.insert(self.controls, glow)
        table.insert(self.controls, label)
    end
    return self
end

function Guardian.Height()
    return PAD + ROW_H + PAD + ROW_H + PAD
end

function Guardian:Refresh()
    local anyActive = false
    for _, g in ipairs(self.groups) do
        local any = false
        for tier = 1, TIERS do
            local on = Call(self.attrs, "Is" .. g.name .. "Tier" .. tier .. "Available") == true
            g.states[tier] = on
            any = any or on
        end
        g.pips:SetStates(g.states)
        if any ~= g.lit then
            g.lit = any
            g.glow:SetVisible(any)
            if any then g.flash:Start(Turbine.Engine.GetGameTime()) end
            Widgets.SetLabelColor(g.label, any and RESPONSE_COLOR[g.name] or "textDim")
        end
        anyActive = anyActive or any
    end
    self.active = anyActive

    local s = Call(self.attrs, "GetStance")
    if s ~= self.lastStance then
        self.lastStance = s
        self.stance:SetText(Stance.Text("Guardian", s))
        A.Log.Debug("Guardian", "stance = " .. tostring(s))
    end
end

function Guardian:IsActive()
    return self.active
end

function Guardian:IsAnimating()
    for _, g in ipairs(self.groups) do
        if g.flash:IsRunning() then return true end
    end
    return false
end

function Guardian:Animate(now)
    for _, g in ipairs(self.groups) do g.flash:Step(now) end
end

function Guardian:Subscribe(onChange)
    local function Changed()
        self:Refresh()
        onChange()
    end
    Callbacks.Add(self.attrs, "StanceChanged", Changed, self.owner)
    for _, response in ipairs(RESPONSES) do
        for tier = 1, TIERS do
            local base = "Is" .. response .. "Tier" .. tier
            Callbacks.Add(self.attrs, base .. "AvailableChanged", Changed, self.owner)
            Callbacks.Add(self.attrs, base .. "Changed", Changed, self.owner)
        end
    end
end

function Guardian:Destroy()
    Callbacks.RemoveAll(self.owner)
    for _, c in ipairs(self.controls) do
        c:SetVisible(false)
    end
    for _, g in ipairs(self.groups) do
        g.pips:SetVisible(false)
    end
end
