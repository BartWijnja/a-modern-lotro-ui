-- Champion: 5 fervour pips and the current stance.
-- API (third-party reference, verify in-game): ChampionAttributes:GetFervor(),
-- :GetStance(), events FervorChanged and StanceChanged.

local A = AModernLotroUI
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Call = A.SafeCall
local Stance = A.ClassResources.Stance

local PAD = 4
local PIP = 14
local MAX_FERVOUR = 5

local Champion = {}
Champion.__index = Champion
A.ClassResources.handlers.Champion = Champion

function Champion.New(parent, attrs, width, owner)
    local self = setmetatable({}, Champion)
    self.attrs = attrs
    self.owner = owner .. ".Champion"
    self.pips = Widgets.Pips(parent, MAX_FERVOUR, "fervour")
    local pipsW = self.pips:SetBounds(PAD, PAD, PIP, PAD)
    self.stance = Widgets.Label(parent, "small", "textDim", "MiddleRight")
    self.stance:SetPosition(PAD + pipsW + PAD, PAD)
    self.stance:SetSize(width - pipsW - 3 * PAD, PIP)
    self.fervour = 0
    return self
end

function Champion.Height()
    return PAD + PIP + PAD
end

function Champion:Refresh()
    local f = Call(self.attrs, "GetFervor")
    if type(f) == "number" then
        self.fervour = f
        self.pips:SetFilled(f)
    end
    local s = Call(self.attrs, "GetStance")
    if s ~= self.lastStance then
        self.lastStance = s
        self.stance:SetText(Stance.Text("Champion", s))
        A.Log.Debug("Champion", "stance = " .. tostring(s))
    end
end

-- Fervour decays out of combat; keep polling while any pip is lit.
function Champion:IsActive()
    return self.fervour > 0
end

function Champion:Subscribe(onChange)
    local function Changed()
        self:Refresh()
        onChange()
    end
    Callbacks.Add(self.attrs, "FervorChanged", Changed, self.owner)
    Callbacks.Add(self.attrs, "StanceChanged", Changed, self.owner)
end

function Champion:Destroy()
    Callbacks.RemoveAll(self.owner)
    self.pips:SetVisible(false)
    self.stance:SetVisible(false)
end
