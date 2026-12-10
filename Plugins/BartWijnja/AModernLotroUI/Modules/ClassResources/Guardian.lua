-- Guardian (DESIGN.md §8, approved mockup): three slots labelled B / P / E for
-- the block, parry and evade responses, plus the stance as short text.
-- Inactive: dim outline and muted letter. Active: lit in the response's own
-- colour with a short pop-in (the shared 150 ms flash). The letter is the
-- second cue besides colour.
--
-- API (confirmed by /amlu probe): GuardianAttributes:GetStance(),
-- IsBlockTier1..3Available(), IsParryTier1..3Available(); events StanceChanged
-- and both IsXTierNAvailableChanged / IsXTierNChanged spellings. A slot is lit
-- when any tier of its response is available. There is no evade API: E stays
-- dimmed unless a matching method appears.

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme
local Callbacks = A.Callbacks
local Call = A.SafeCall
local Stance = A.ClassResources.Stance

local PAD = 4
local SLOT = 22
local TIERS = 3
local RESPONSES = {
    { name = "Block", letter = "B", color = "blockResponse" },
    { name = "Parry", letter = "P", color = "parryResponse" },
    { name = "Evade", letter = "E", color = "evadeResponse" },
}

local Guardian = {}
Guardian.__index = Guardian
A.ClassResources.handlers.Guardian = Guardian

function Guardian.New(parent, attrs, width, owner)
    local self = setmetatable({}, Guardian)
    self.attrs = attrs
    self.owner = owner .. ".Guardian"
    self.active = false
    self.slots = {}
    for i, r in ipairs(RESPONSES) do
        local rim = Widgets.Box(parent, "pipBorder")
        rim:SetPosition(PAD + (i - 1) * (SLOT + PAD), PAD)
        rim:SetSize(SLOT, SLOT)
        local fill = Widgets.Box(rim, "background")
        fill:SetPosition(1, 1)
        fill:SetSize(SLOT - 2, SLOT - 2)
        local letter = Widgets.Label(rim, "numberSmall", "textMuted", "MiddleCenter")
        letter:SetSize(SLOT, SLOT)
        letter:SetText(r.letter)
        -- Evade has no API: shown dimmed so the B/P/E layout stays stable.
        local supported = r.name ~= "Evade" or (attrs ~= nil and attrs.IsEvadeTier1Available ~= nil)
        if not supported then Widgets.Try(rim, "SetOpacity", 0.35) end
        self.slots[i] = { r = r, rim = rim, fill = fill, letter = letter, supported = supported,
                          flash = Widgets.Flash(fill, r.color, 1, 0.3) }
    end
    local slotsW = #RESPONSES * (SLOT + PAD)
    self.stance = Widgets.Label(parent, "small", "textDim", "MiddleRight")
    self.stance:SetPosition(PAD + slotsW, PAD)
    self.stance:SetSize(width - slotsW - 2 * PAD, SLOT)
    return self
end

function Guardian.Height()
    return PAD + SLOT + PAD
end

local function Available(attrs, response)
    for tier = 1, TIERS do
        if Call(attrs, "Is" .. response .. "Tier" .. tier .. "Available") == true then return true end
    end
    return false
end

function Guardian:Refresh()
    local anyActive = false
    for _, s in ipairs(self.slots) do
        local on = s.supported and Available(self.attrs, s.r.name)
        if on ~= s.lit then
            s.lit = on
            s.rim:SetBackColor(Theme.Color(on and s.r.color or "pipBorder"))
            s.fill:SetBackColor(Theme.Color(on and s.r.color or "background"))
            Widgets.SetLabelColor(s.letter, on and "shadow" or "textMuted")
            if on then s.flash:Start(Turbine.Engine.GetGameTime()) end
        end
        anyActive = anyActive or on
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
    for _, s in ipairs(self.slots) do
        if s.flash:IsRunning() then return true end
    end
    return false
end

function Guardian:Animate(now)
    for _, s in ipairs(self.slots) do s.flash:Step(now) end
end

function Guardian:Subscribe(onChange)
    local function Changed()
        self:Refresh()
        onChange()
    end
    Callbacks.Add(self.attrs, "StanceChanged", Changed, self.owner)
    for _, r in ipairs(RESPONSES) do
        for tier = 1, TIERS do
            local base = "Is" .. r.name .. "Tier" .. tier
            Callbacks.Add(self.attrs, base .. "AvailableChanged", Changed, self.owner)
            Callbacks.Add(self.attrs, base .. "Changed", Changed, self.owner)
        end
    end
end

function Guardian:Destroy()
    Callbacks.RemoveAll(self.owner)
    for _, s in ipairs(self.slots) do s.rim:SetVisible(false) end
    self.stance:SetVisible(false)
end
