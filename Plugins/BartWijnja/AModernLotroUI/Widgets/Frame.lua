-- Movable themed frame: a top-level window with a 1 px trim and a dark panel.
-- In unlock mode a gold, labeled handle covers the frame; dragging it moves
-- the frame, and releasing snaps to the 4 px grid and stores the position as
-- screen fractions in the frame's settings table.

local A = AModernLotroUI
local Widgets = A.Widgets
local Layout = A.Layout
local Callbacks = A.Callbacks

local Frame = {}
Frame.__index = Frame

-- name: owner id for callbacks; title: localized label shown in unlock mode.
function Widgets.Frame(name, title)
    local self = setmetatable({}, Frame)
    self.name = name
    self.shown = false
    self.unlocked = false

    local w = Turbine.UI.Window()
    w:SetBackColor(A.Theme.Color("border"))
    w:SetMouseVisible(false)
    self.window = w
    self.content = Widgets.Box(w, "background")

    local handle = Widgets.Box(w, "accent", 0.45)
    handle:SetMouseVisible(true)
    handle:SetVisible(false)
    self.handle = handle
    self.handleLabel = Widgets.Label(handle, "small", "text", "MiddleCenter")
    self.handleLabel:SetText(title)

    Callbacks.Add(handle, "MouseDown", function(_, args)
        self.dragging = true
        self.dragX, self.dragY = args.X, args.Y
    end, name)
    Callbacks.Add(handle, "MouseMove", function(_, args)
        if self.dragging then
            w:SetPosition(w:GetLeft() + args.X - self.dragX, w:GetTop() + args.Y - self.dragY)
        end
    end, name)
    Callbacks.Add(handle, "MouseUp", function()
        self.dragging = false
        w:SetPosition(Layout.Snap(w:GetLeft()), Layout.Snap(w:GetTop()))
        if self.settings ~= nil then
            Layout.Store(w, self.settings)
        end
    end, name)

    -- Start hidden explicitly; modules call SetShown(true) when they have data.
    self:UpdateVisibility()
    Layout.RegisterMovable(self)
    return self
end

-- Applies size and position from settings ({ x, y, width, height }).
function Frame:ApplySettings(settings)
    self.settings = settings
    Layout.Apply(self.window, settings)
    self:Resize(settings.width, settings.height)
end

function Frame:Resize(width, height)
    self.window:SetSize(width, height)
    self.content:SetPosition(1, 1)
    self.content:SetSize(width - 2, height - 2)
    self.handle:SetSize(width, height)
    self.handleLabel:SetSize(width, height)
end

function Frame:GetContentSize()
    return self.content:GetWidth(), self.content:GetHeight()
end

function Frame:UpdateVisibility()
    self.window:SetVisible(self.shown or self.unlocked)
end

-- What the module wants (e.g. the target frame hides with no target).
function Frame:SetShown(shown)
    self.shown = shown
    self:UpdateVisibility()
end

-- Called by Layout for every registered frame.
function Frame:SetUnlocked(unlocked)
    self.unlocked = unlocked
    self.dragging = false
    self.handle:SetVisible(unlocked)
    self.window:SetMouseVisible(unlocked)
    self:UpdateVisibility()
end

-- Turns per-frame updates on or off for an owner-supplied Update handler.
function Frame:SetWantsUpdates(on)
    self.window:SetWantsUpdates(on)
end

function Frame:Destroy()
    Layout.UnregisterMovable(self)
    Callbacks.RemoveAll(self.name)
    self.window:SetWantsUpdates(false)
    self.window:SetVisible(false)
end
