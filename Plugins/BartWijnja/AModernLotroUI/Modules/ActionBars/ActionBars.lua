-- Action bars module: up to MAX bars, each configured in settings.bars[i]
-- (enabled, slots, columns, size, spacing, visibility, scale, opacity,
-- position, shortcuts). Bars 1 and 2 are on by default.

local A = AModernLotroUI
local L = A.L
local Callbacks = A.Callbacks
local Call = A.SafeCall

local OWNER = "ActionBars"

local ActionBars = { MAX = 6, bars = {} }
A.Modules.ActionBars = ActionBars

function ActionBars:Sync()
    if not self.enabled then return end
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    local inCombat = Call(player, "IsInCombat") == true
    for i = 1, ActionBars.MAX do
        local cfg = self.settings.bars[i]
        local bar = self.bars[i]
        if cfg ~= nil and cfg.enabled then
            if bar == nil then
                bar = A.ActionBar.New(i, L.Format("ActionBarName", i))
                self.bars[i] = bar
            end
            bar.inCombat = inCombat
            bar:Apply(cfg)
        elseif bar ~= nil then
            bar:Destroy()
            self.bars[i] = nil
        end
    end
end

-- Clears every slot of one bar (Options > Action bars, two clicks).
function ActionBars:ClearBar(i)
    local cfg = self.settings.bars[i]
    if cfg == nil then return end
    cfg.shortcuts = {}
    if self.bars[i] ~= nil then self.bars[i]:Apply(cfg) end
end

-- Module contract ----------------------------------------------------------

function ActionBars:ApplySettings(settings)
    self.settings = settings
    if self.enabled and settings ~= nil then self:Sync() end
end

function ActionBars:Enable()
    if self.enabled then return end
    self.enabled = true
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    Callbacks.Add(player, "InCombatChanged", function()
        local inCombat = Call(player, "IsInCombat") == true
        for _, bar in pairs(self.bars) do bar:SetInCombat(inCombat) end
    end, OWNER)
    self:Sync()
end

function ActionBars:Disable()
    Callbacks.RemoveAll(OWNER)
    for i, bar in pairs(self.bars) do
        bar:Destroy()
        self.bars[i] = nil
    end
    self.enabled = false
end

function ActionBars:Destroy()
    self:Disable()
end
