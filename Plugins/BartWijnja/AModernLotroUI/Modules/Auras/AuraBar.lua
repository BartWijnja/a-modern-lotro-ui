-- A movable row/grid of aura icons for one EffectList (player or target).
-- Icons are Lotro.EffectDisplay controls (native icon + tooltip) in a pool
-- that is reused; under each icon a readable countdown. Debuffs get a border
-- in their category colour plus a category letter. Shift + right-click on an
-- icon hides that aura (adds it to the blacklist).
--
-- AuraBar.Define{ name, title, kind = "buffs"|"debuffs", source = "player"|"target" }
-- returns a module following the Enable/Disable/ApplySettings/Destroy contract.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local AuraFilter = A.AuraFilter
local Call = A.SafeCall

local GAP = 4
local TIMER_H = 16
local MAX_ICONS = 40
local TIMER_INTERVAL = 0.2

local AuraBar = {}
AuraBar.__index = AuraBar
A.AuraBar = AuraBar

local function Now()
    return Turbine.Engine.GetGameTime()
end

local function NewSlot(self, parent)
    local slot = {}
    slot.border = Widgets.Box(parent, "barBorder")
    local ok, display = pcall(Turbine.UI.Lotro.EffectDisplay)
    if ok and display ~= nil then
        display:SetParent(slot.border)
        slot.display = display
        Callbacks.Add(display, "MouseClick", function(_, args)
            local right = args ~= nil and Turbine.UI.MouseButton ~= nil and args.Button == Turbine.UI.MouseButton.Right
            local shift = Turbine.UI.Control.IsShiftKeyDown ~= nil and Turbine.UI.Control.IsShiftKeyDown()
            if right and shift and slot.effect ~= nil then self:HideAura(Call(slot.effect, "GetName")) end
        end, self.name)
    end
    slot.tag = Widgets.Label(slot.border, "small", "text", "TopLeft")
    slot.timer = Widgets.Label(parent, "numberSmall", "text", "TopCenter")
    slot.stacks = Widgets.Label(slot.border, "numberSmall", "text", "BottomRight")
    slot.border:SetVisible(false)
    slot.timer:SetVisible(false)
    return slot
end

function AuraBar:HideAura(name)
    if name == nil or name == "" then return end
    local auras = A.Settings.Get().auras
    auras.blacklist[name] = true
    A.Print(L.Format("AuraHidden", name))
    self:Refresh()
end

-- DESIGN.md §8: a cap on icons, with a "+N" indicator for the rest.
local MORE_W = 28

function AuraBar:LayoutSlots(count, overflow)
    local s = self.settings
    local size, cols = s.iconSize, math.max(1, s.columns)
    local shownCols = math.max(1, math.min(cols, count))
    local rows = math.max(1, math.ceil(count / cols))
    local T = self.frame.T
    s.width = shownCols * size + (shownCols - 1) * GAP + 2 * GAP + 2 * T + (overflow > 0 and MORE_W or 0)
    s.height = rows * (size + TIMER_H) + (rows - 1) * GAP + 2 * GAP + 2 * T
    self.frame:ApplySettings(s)
    for i = 1, count do
        local slot = self.slots[i]
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        local x, y = GAP + c * (size + GAP), GAP + r * (size + TIMER_H + GAP)
        slot.border:SetPosition(x, y)
        slot.border:SetSize(size, size)
        if slot.display ~= nil then
            slot.display:SetPosition(2, 2)
            slot.display:SetSize(size - 4, size - 4)
        end
        slot.tag:SetPosition(3, 1)
        slot.tag:SetSize(size, 16)
        slot.stacks:SetPosition(0, 0)
        slot.stacks:SetSize(size - 3, size - 1)
        slot.timer:SetPosition(x - 4, y + size)
        slot.timer:SetSize(size + 8, TIMER_H)
    end
    self.more:SetVisible(overflow > 0)
    if overflow > 0 then
        self.more:SetPosition(GAP + shownCols * (size + GAP), GAP)
        self.more:SetSize(MORE_W, size)
        self.more:SetText("+" .. string.format("%d", overflow))
    end
end

function AuraBar:Refresh()
    if self.frame == nil then return end
    local now = Now()
    local items = AuraFilter.Collect(self.list, self.kind, self.settings, A.Settings.Get().auras, now)
    local count = math.min(#items, self.settings.maxIcons or MAX_ICONS, MAX_ICONS)
    for i = #self.slots + 1, count do
        self.slots[i] = NewSlot(self, self.frame.content)
    end
    self:LayoutSlots(count, #items - count)
    self.timed = false
    for i, slot in ipairs(self.slots) do
        local item = items[i]
        local visible = i <= count
        slot.border:SetVisible(visible)
        slot.timer:SetVisible(visible)
        if visible then
            slot.effect = item.effect
            if slot.display ~= nil then pcall(slot.display.SetEffect, slot.display, item.effect) end
            local category = self.kind == "debuffs" and AuraFilter.CATEGORY[AuraFilter.CategoryName(item.effect) or ""]
            slot.border:SetBackColor(A.Theme.Color(category and category.color or "barBorder"))
            slot.tag:SetText(category and category.tag or "")
            -- Stack counts only if this client exposes them (not in the reference).
            local stacks = Call(item.effect, "GetStackCount")
            slot.stacks:SetText(type(stacks) == "number" and stacks > 1 and string.format("%d", stacks) or "")
            slot.timer:SetText(A.Format.Timer(item.remaining))
            self.timed = self.timed or item.remaining ~= nil
        else
            slot.effect = nil
        end
    end
    self.count = count
    self.frame:SetShown(count > 0)
    self.frame:SetWantsUpdates(self.timed)
end

function AuraBar:UpdateTimers()
    local now = Now()
    if now - (self.lastTick or 0) < TIMER_INTERVAL then return end
    self.lastTick = now
    for i = 1, self.count or 0 do
        local slot = self.slots[i]
        slot.timer:SetText(A.Format.Timer(AuraFilter.Remaining(slot.effect, now)))
    end
end

-- Points the bar at an EffectList (re-hooked when the target changes).
function AuraBar:Bind(list)
    Callbacks.RemoveAll(self.name .. ".list")
    self.list = list
    if list ~= nil then
        for _, event in ipairs({ "EffectAdded", "EffectRemoved", "EffectsCleared" }) do
            Callbacks.Add(list, event, function() self:Refresh() end, self.name .. ".list")
        end
    end
    self:Refresh()
end

-- Module definition ---------------------------------------------------------

function AuraBar.Define(def)
    local module = setmetatable({ name = def.name, title = def.title, kind = def.kind,
                                  source = def.source, slots = {} }, AuraBar)
    A.Modules[def.name] = module
    return module
end

function AuraBar:ApplySettings(settings)
    self.settings = settings
    if self.frame ~= nil and settings ~= nil then self:Refresh() end
end

function AuraBar:Enable()
    if self.frame ~= nil then return end
    -- No container (DESIGN.md §6/§8): icons with outlined timers, like the mockup.
    self.frame = Widgets.Frame(self.name, L[self.title], { interactive = true, style = "bare" })
    self.more = Widgets.Label(self.frame.content, "numberSmall", "textDim", "MiddleLeft")
    self.more:SetVisible(false)
    self.slots = {}
    Callbacks.Add(self.frame.window, "Update", function() self:UpdateTimers() end, self.name)
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    if self.source == "target" then
        local function Retarget() self:Bind(Call(Call(player, "GetTarget"), "GetEffects")) end
        Callbacks.Add(player, "TargetChanged", Retarget, self.name)
        Retarget()
    else
        self:Bind(Call(player, "GetEffects"))
    end
end

function AuraBar:Disable()
    Callbacks.RemoveAll(self.name .. ".list")
    if self.frame ~= nil then
        self.frame:Destroy()
        self.frame = nil
    end
    self.slots = {}
    self.list = nil
end

function AuraBar:Destroy()
    self:Disable()
end

AuraBar.Define({ name = "PlayerBuffs", title = "PlayerBuffsName", kind = "buffs", source = "player" })
AuraBar.Define({ name = "PlayerDebuffs", title = "PlayerDebuffsName", kind = "debuffs", source = "player" })
AuraBar.Define({ name = "TargetDebuffs", title = "TargetDebuffsName", kind = "debuffs", source = "target" })
