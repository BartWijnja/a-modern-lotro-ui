-- One action bar: a movable grid of native Lotro.Quickslot controls (they
-- render the icon and cooldown and fire the skill or item on click; plugins
-- can't act without that click). Shortcuts are saved per profile as
-- { type = ShortcutType, data = string } and restored with Lotro.Shortcut.
--
-- Visibility: "always", "combat" (only in combat) or "hover" (only while the
-- mouse is over the bar; checked at 10 Hz from the mouse position, because
-- the quickslots take the mouse events themselves).

local A = AModernLotroUI
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Call = A.SafeCall

local HOVER_INTERVAL = 0.1

local ActionBar = {}
ActionBar.__index = ActionBar
A.ActionBar = ActionBar

local function Now()
    return Turbine.Engine.GetGameTime()
end

-- Saved shortcut -> Lotro.Shortcut (nil for an empty slot).
function ActionBar.ToShortcut(saved)
    if type(saved) ~= "table" or saved.type == nil or saved.data == nil then return nil end
    local ok, sc = pcall(Turbine.UI.Lotro.Shortcut, saved.type, saved.data)
    if ok then return sc end
    return nil
end

-- Lotro.Shortcut -> saved table (nil for an empty or undefined one).
function ActionBar.FromShortcut(sc)
    local t, data = Call(sc, "GetType"), Call(sc, "GetData")
    local types = Turbine.UI.Lotro.ShortcutType
    if t == nil or data == nil or data == "" or (types ~= nil and t == types.Undefined) then return nil end
    return { type = t, data = data }
end

function ActionBar.New(index, title)
    local self = setmetatable({ index = index, name = "ActionBar" .. index, slots = {} }, ActionBar)
    -- No container (DESIGN.md §8): just the buttons.
    self.frame = Widgets.Frame(self.name, title, { interactive = true, style = "bare" })
    -- Empty slots are invisible, except in unlock mode where they show as
    -- faint outlines to drop skills onto (DESIGN.md §8).
    self.frame.onUnlockChanged = function() self:UpdateWells() end
    Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, self.name)
    return self
end

function ActionBar:NewSlot(i)
    -- A bronze-rimmed well behind each quickslot, so empty slots stay visible.
    -- Created first so the quickslot draws on top of it.
    local well = Widgets.Box(self.frame.content, "pipBorder")
    local wellInner = Widgets.Box(well, "track")
    local qs = Turbine.UI.Lotro.Quickslot()
    qs:SetParent(self.frame.content)
    -- In-game the well covered the quickslot despite being created first, so
    -- the stacking order is set explicitly.
    Widgets.Try(well, "SetZOrder", 0)
    Widgets.Try(qs, "SetZOrder", 10)
    Widgets.Try(qs, "SetAllowDrop", true)
    local slot = { quickslot = qs, well = well, wellInner = wellInner }
    -- A skill/item dropped on the slot: take its shortcut (the native slot may
    -- also do this itself; then ShortcutChanged saves it either way).
    Callbacks.Add(qs, "DragDrop", function(_, args)
        local info = args ~= nil and args.DragDropInfo or nil
        local sc = Call(info, "GetShortcut")
        if sc ~= nil then
            pcall(qs.SetShortcut, qs, sc)
            self:Save(i)
        end
    end, self.name)
    Callbacks.Add(qs, "ShortcutChanged", function() self:Save(i) end, self.name)
    return slot
end

function ActionBar:Save(i)
    local slot = self.slots[i]
    if slot == nil or self.restoring then return end
    self.settings.shortcuts = self.settings.shortcuts or {}
    self.settings.shortcuts[i] = ActionBar.FromShortcut(Call(slot.quickslot, "GetShortcut"))
    self:UpdateWells()
end

function ActionBar:Apply(settings)
    self.settings = settings
    local count = math.max(1, math.min(settings.slots or 12, 48))
    local cols = math.max(1, math.min(settings.columns or count, count))
    local size, gap = settings.size or 36, settings.spacing or 4
    local rows = math.ceil(count / cols)
    local T = self.frame.T
    settings.width = cols * size + (cols - 1) * gap + 2 * gap + 2 * T
    settings.height = rows * size + (rows - 1) * gap + 2 * gap + 2 * T
    self.frame:ApplySettings(settings)

    self.restoring = true
    for i = 1, math.max(count, #self.slots) do
        local slot = self.slots[i]
        if i <= count then
            if slot == nil then
                slot = self:NewSlot(i)
                self.slots[i] = slot
            end
            local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
            local x, y = gap + c * (size + gap), gap + r * (size + gap)
            slot.well:SetPosition(x, y)
            slot.well:SetSize(size, size)
            slot.well:SetVisible(true)
            slot.wellInner:SetPosition(1, 1)
            slot.wellInner:SetSize(size - 2, size - 2)
            slot.quickslot:SetPosition(x, y)
            slot.quickslot:SetSize(size, size)
            slot.quickslot:SetVisible(true)
            local sc = ActionBar.ToShortcut(settings.shortcuts and settings.shortcuts[i])
            if sc ~= nil then
                pcall(slot.quickslot.SetShortcut, slot.quickslot, sc)
            elseif Turbine.UI.Lotro.Shortcut ~= nil then
                -- An empty shortcut clears the slot.
                pcall(slot.quickslot.SetShortcut, slot.quickslot, Turbine.UI.Lotro.Shortcut())
            end
        elseif slot ~= nil then
            slot.quickslot:SetVisible(false)
            slot.well:SetVisible(false)
        end
    end
    self.restoring = false
    self:UpdateWells()
    self:UpdateVisibility()
end

-- Empty slots disappear completely outside unlock mode: the game draws its own
-- grey "empty quickslot" art, which a well can't cover (seen in-game). In
-- unlock mode every slot shows, so skills can be dropped onto empty ones.
function ActionBar:UpdateWells()
    local unlocked = self.frame.unlocked
    local count = math.max(1, math.min(self.settings.slots or 12, 48))
    for i, slot in ipairs(self.slots) do
        local filled = self.settings.shortcuts ~= nil and self.settings.shortcuts[i] ~= nil
        local show = i <= count and (unlocked or filled)
        slot.quickslot:SetVisible(show)
        slot.well:SetVisible(show)
    end
end

function ActionBar:SetInCombat(inCombat)
    self.inCombat = inCombat
    self:UpdateVisibility()
end

function ActionBar:MouseOver()
    local display = Turbine.UI.Display
    local x, y = display.GetMouseX(), display.GetMouseY()
    local left, top, w, h = self.frame:GetRect()
    return x >= left and x < left + w and y >= top and y < top + h
end

function ActionBar:UpdateVisibility()
    local mode = self.settings.visibility or "always"
    local shown = true
    if mode == "combat" then
        shown = self.inCombat == true
    elseif mode == "hover" then
        shown = self.hovered == true
    end
    self.frame:SetShown(shown)
    -- Hover needs the mouse position even while hidden.
    self.frame:SetWantsUpdates(mode == "hover", "hover")
end

function ActionBar:OnUpdate()
    if (self.settings.visibility or "always") ~= "hover" then return end
    local now = Now()
    if now - (self.lastHover or 0) < HOVER_INTERVAL then return end
    self.lastHover = now
    local over = self:MouseOver()
    if over ~= self.hovered then
        self.hovered = over
        self:UpdateVisibility()
    end
end

function ActionBar:Clear()
    self.settings.shortcuts = {}
    self:Apply(self.settings)
end

function ActionBar:Destroy()
    Callbacks.RemoveAll(self.name)
    self.frame:Destroy()
    self.slots = {}
end
