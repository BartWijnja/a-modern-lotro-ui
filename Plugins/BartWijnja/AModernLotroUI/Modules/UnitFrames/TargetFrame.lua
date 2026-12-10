-- Target frame: follows LocalPlayer.TargetChanged. Each new target gets its
-- own event handlers (owner TARGET_OWNER), removed again when the target
-- changes, so we never keep listening to a creature we no longer target.
-- The level is colored by difference to the player's level.

local A = AModernLotroUI
local L = A.L
local Callbacks = A.Callbacks
local Call = A.SafeCall

local OWNER = "TargetFrame"
local TARGET_OWNER = "TargetFrame.target"

local TargetFrame = {}
A.Modules.TargetFrame = TargetFrame

function TargetFrame:RefreshMorale()
    local t = self.target
    self.view:SetMorale(Call(t, "GetMorale"), Call(t, "GetMaxMorale"))
end

function TargetFrame:RefreshPower()
    local t = self.target
    self.view:SetPower(Call(t, "GetPower"), Call(t, "GetMaxPower"))
end

function TargetFrame:RefreshLevel()
    local level = Call(self.target, "GetLevel")
    local mine = Call(self.player, "GetLevel")
    self.view:SetLevel(level, A.Format.ConColorKey(level, mine))
end

function TargetFrame:RefreshAll()
    local t = self.target
    self.view:SetName(Call(t, "GetName"))
    self:RefreshLevel()
    self:RefreshMorale()
    self:RefreshPower()
end

function TargetFrame:SetTarget(target)
    Callbacks.RemoveAll(TARGET_OWNER)
    self.target = target
    if self.view == nil then return end
    if target == nil then
        self.view:SetShown(false)
        return
    end
    local function On(event, fn)
        Callbacks.Add(target, event, fn, TARGET_OWNER)
    end
    -- Not every target is an actor (e.g. some world objects only have a name);
    -- SafeCall returns nil for missing methods and the bars simply stay empty.
    On("MoraleChanged", function() self:RefreshMorale() end)
    On("MaxMoraleChanged", function() self:RefreshMorale() end)
    On("PowerChanged", function() self:RefreshPower() end)
    On("MaxPowerChanged", function() self:RefreshPower() end)
    On("LevelChanged", function() self:RefreshLevel() end)
    On("NameChanged", function() self.view:SetName(Call(target, "GetName")) end)
    self:RefreshAll()
    self.view:SetShown(true)
end

-- Module contract ----------------------------------------------------------

function TargetFrame:ApplySettings(settings)
    self.settings = settings
    if self.view ~= nil and settings ~= nil then
        self.view:ApplySettings(settings)
        if self.target ~= nil then self:RefreshAll() end
    end
end

function TargetFrame:Enable()
    if self.view ~= nil then return end
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.view = A.UnitFrame.New(OWNER, L["TargetFrameName"], { mirror = true })
    self.view:ApplySettings(self.settings)
    Callbacks.Add(self.player, "TargetChanged", function()
        self:SetTarget(Call(self.player, "GetTarget"))
    end, OWNER)
    -- Our level changing re-colors the target's level.
    Callbacks.Add(self.player, "LevelChanged", function()
        if self.target ~= nil then self:RefreshLevel() end
    end, OWNER)
    self:SetTarget(Call(self.player, "GetTarget"))
end

function TargetFrame:Disable()
    Callbacks.RemoveAll(TARGET_OWNER)
    Callbacks.RemoveAll(OWNER)
    self.target = nil
    if self.view ~= nil then
        self.view:Destroy()
        self.view = nil
    end
end

function TargetFrame:Destroy()
    self:Disable()
    self.player = nil
end
