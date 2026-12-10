-- Player frame: name, level, morale, power and in-combat state, all driven by
-- LocalPlayer events (no polling).

local A = AModernLotroUI
local L = A.L
local Callbacks = A.Callbacks

local OWNER = "PlayerFrame"

local PlayerFrame = {}
A.Modules.PlayerFrame = PlayerFrame

local Call = A.SafeCall


-- Idle = out of combat with full morale and power: nothing to watch, so the
-- frame may fade (if the player enabled that).
function PlayerFrame:UpdateIdle()
    local p = self.player
    local function Full(cur, max)
        return type(cur) ~= "number" or type(max) ~= "number" or cur >= max
    end
    local idle = Call(p, "IsInCombat") ~= true
        and Full(Call(p, "GetMorale"), Call(p, "GetMaxMorale"))
        and Full(Call(p, "GetPower"), Call(p, "GetMaxPower"))
    self.view.frame:SetIdle(idle)
end

function PlayerFrame:RefreshMorale()
    local p = self.player
    self.view:SetMorale(Call(p, "GetMorale"), Call(p, "GetMaxMorale"))
    self:UpdateIdle()
end

function PlayerFrame:RefreshPower()
    local p = self.player
    self.view:SetPower(Call(p, "GetPower"), Call(p, "GetMaxPower"))
    self:UpdateIdle()
end

function PlayerFrame:RefreshAll()
    if self.view == nil then return end
    local p = self.player
    self.view:SetName(Call(p, "GetName"))
    self.view:SetLevel(Call(p, "GetLevel"))
    self.view:SetCombat(Call(p, "IsInCombat") == true)
    self:RefreshMorale()
    self:RefreshPower()
end

function PlayerFrame:Subscribe()
    local p = self.player
    local function On(event, fn)
        Callbacks.Add(p, event, fn, OWNER)
    end
    On("MoraleChanged", function() self:RefreshMorale() end)
    On("MaxMoraleChanged", function() self:RefreshMorale() end)
    On("PowerChanged", function() self:RefreshPower() end)
    On("MaxPowerChanged", function() self:RefreshPower() end)
    On("LevelChanged", function() self.view:SetLevel(Call(p, "GetLevel")) end)
    On("NameChanged", function() self.view:SetName(Call(p, "GetName")) end)
    On("InCombatChanged", function()
        self.view:SetCombat(Call(p, "IsInCombat") == true)
        self:UpdateIdle()
    end)
end

-- Module contract ----------------------------------------------------------

function PlayerFrame:ApplySettings(settings)
    self.settings = settings
    if self.view ~= nil and settings ~= nil then
        self.view:ApplySettings(settings)
        self:RefreshAll()
    end
end

function PlayerFrame:Enable()
    if self.view ~= nil then return end
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.view = A.UnitFrame.New(OWNER, L["PlayerFrameName"])
    self.view:ApplySettings(self.settings)
    self:Subscribe()
    self:RefreshAll()
    self.view:SetShown(true)
end

function PlayerFrame:Disable()
    Callbacks.RemoveAll(OWNER)
    if self.view ~= nil then
        self.view:Destroy()
        self.view = nil
    end
end

function PlayerFrame:Destroy()
    self:Disable()
    self.player = nil
end
