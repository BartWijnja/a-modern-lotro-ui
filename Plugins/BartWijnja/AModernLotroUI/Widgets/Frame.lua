-- Movable themed frame, built in layers (outside in):
--   soft shadow (SHADOW px, outside the frame) > 2 px gold trim with a bevel >
--   dark panel with parchment grain > content.
-- The window is bigger than the visible frame by the shadow on every side;
-- settings.width/height are the visible frame size.
--
-- Position: either fractions of the screen (settings.x/y), or attached below
-- another frame (settings.anchor = its name), so stacked frames keep an even
-- gap at any resolution. Dragging an attached frame detaches it.
--
-- In unlock mode a gold, labeled handle covers the frame; dragging moves it,
-- releasing snaps it to the 4 px grid.

local A = AModernLotroUI
local Widgets = A.Widgets
local Layout = A.Layout
local Theme = A.Theme
local Callbacks = A.Callbacks

local S, T = Theme.SHADOW, Theme.TRIM

local Frame = {}
Frame.__index = Frame

local function BuildShadow(self, w)
    self.shadow = {}
    for _, side in ipairs({ "top", "bottom", "left", "right", "tl", "tr", "bl", "br" }) do
        self.shadow[side] = Widgets.Overlay(w, "shadow_" .. side)
    end
end

local function BuildTrim(self, w)
    self.trim = {}
    for _, side in ipairs({ "top", "bottom", "left", "right" }) do
        local edge = Widgets.Box(w, "border")
        self.trim[side] = { edge = edge, bevel = Widgets.Overlay(edge, "trim_" .. side) }
    end
end

-- name: owner id for callbacks and anchors; title: localized label for unlock mode.
function Widgets.Frame(name, title)
    local self = setmetatable({}, Frame)
    self.name = name
    self.shown = false
    self.unlocked = false
    self.trimColor = "border"

    local w = Turbine.UI.Window()
    w:SetMouseVisible(false)
    self.window = w
    BuildShadow(self, w)
    BuildTrim(self, w)
    self.content = Widgets.Box(w, "background")
    self.grain = Widgets.Overlay(self.content, "panel_grain")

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
            Layout.NotifyMoved(self.name)
        end
    end, name)
    Callbacks.Add(handle, "MouseUp", function()
        if not self.dragging then return end
        self.dragging = false
        -- Snap the visible frame (not the shadow) to the grid.
        w:SetPosition(Layout.Snap(w:GetLeft() + S) - S, Layout.Snap(w:GetTop() + S) - S)
        if self.settings ~= nil then
            -- false, not nil: nil would be refilled from the defaults on load.
            self.settings.anchor = false
            self:StorePosition()
        end
        Layout.NotifyMoved(self.name)
    end, name)

    -- Start hidden explicitly; modules call SetShown(true) when they have data.
    self:UpdateVisibility()
    Layout.RegisterMovable(self)
    return self
end

function Frame:Resize(width, height)
    local w = self.window
    w:SetSize(width + 2 * S, height + 2 * S)
    local sh = self.shadow
    sh.tl:SetPosition(0, 0)
    sh.tr:SetPosition(S + width, 0)
    sh.bl:SetPosition(0, S + height)
    sh.br:SetPosition(S + width, S + height)
    for _, c in ipairs({ sh.tl, sh.tr, sh.bl, sh.br }) do c:SetSize(S, S) end
    sh.top:SetPosition(S, 0)
    sh.top:SetSize(width, S)
    sh.bottom:SetPosition(S, S + height)
    sh.bottom:SetSize(width, S)
    sh.left:SetPosition(0, S)
    sh.left:SetSize(S, height)
    sh.right:SetPosition(S + width, S)
    sh.right:SetSize(S, height)

    local tr = self.trim
    local rects = {
        top = { S, S, width, T },
        bottom = { S, S + height - T, width, T },
        left = { S, S + T, T, height - 2 * T },
        right = { S + width - T, S + T, T, height - 2 * T },
    }
    for side, r in pairs(rects) do
        tr[side].edge:SetPosition(r[1], r[2])
        tr[side].edge:SetSize(r[3], r[4])
        tr[side].bevel:SetSize(r[3], r[4])
    end

    self.content:SetPosition(S + T, S + T)
    self.content:SetSize(width - 2 * T, height - 2 * T)
    self.grain:SetSize(width - 2 * T, height - 2 * T)
    self.handle:SetPosition(S, S)
    self.handle:SetSize(width, height)
    self.handleLabel:SetSize(width, height)
end

-- Visible frame rectangle on screen (without the shadow), including scale.
function Frame:GetRect()
    local w = self.window
    local k = self.scale or 1
    return w:GetLeft() + S * k, w:GetTop() + S * k, (w:GetWidth() - 2 * S) * k, (w:GetHeight() - 2 * S) * k
end

-- Scale (Window:SetScale, from the global UI scaling update) and opacity.
-- Scaling is anchored at the top-left so the saved position stays put.
function Frame:ApplyLook(scale, opacity)
    local w = self.window
    self.scale = 1
    if scale ~= nil and w.SetScale ~= nil then
        Widgets.Try(w, "SetScalingOriginPoint", 0, 0)
        w:SetScale(scale)
        self.scale = scale
    end
    if opacity ~= nil then
        Widgets.Try(w, "SetOpacity", opacity)
    end
end

function Frame:StorePosition()
    local sw, sh = Layout.GetScreenSize()
    local w = self.window
    local k = self.scale or 1
    self.settings.x = Layout.ToFraction(w:GetLeft(), w:GetWidth() * k, sw)
    self.settings.y = Layout.ToFraction(w:GetTop(), w:GetHeight() * k, sh)
end

-- Places the window from settings: below the anchor frame if it exists and
-- is shown, otherwise from the saved screen fractions.
function Frame:Reposition()
    local s = self.settings
    if s == nil then return end
    local w = self.window
    local anchor = s.anchor and Layout.GetFrame(s.anchor) or nil
    if anchor ~= nil and anchor ~= self then
        local left, top, _, height = anchor:GetRect()
        local k = self.scale or 1
        w:SetPosition(math.floor(left - S * k + 0.5), math.floor(top + height + Theme.GRID - S * k + 0.5))
        return
    end
    -- Use the scaled size so a scaled-up frame still fits on screen.
    local k = self.scale or 1
    local sw, sh = Layout.GetScreenSize()
    w:SetPosition(Layout.ToPixels(s.x, w:GetWidth() * k, sw), Layout.ToPixels(s.y, w:GetHeight() * k, sh))
end

-- Applies size and position from settings ({ x, y, width, height, anchor }).
function Frame:ApplySettings(settings)
    self.settings = settings
    local sw, sh = Layout.GetScreenSize()
    self:Resize(math.min(settings.width, sw), math.min(settings.height, sh))
    self:ApplyLook(settings.scale, settings.opacity)
    self:Reposition()
    Layout.NotifyMoved(self.name)
end

function Frame:GetContentSize()
    return self.content:GetWidth(), self.content:GetHeight()
end

-- Trim colour by theme key (the player frame turns it red in combat).
function Frame:SetTrimColor(colorName)
    if colorName == self.trimColor then return end
    self.trimColor = colorName
    local color = Theme.Color(colorName)
    for _, t in pairs(self.trim) do
        t.edge:SetBackColor(color)
    end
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

function Frame:SetWantsUpdates(on)
    self.window:SetWantsUpdates(on)
end

function Frame:Destroy()
    Layout.UnregisterMovable(self)
    Callbacks.RemoveAll(self.name)
    self.window:SetWantsUpdates(false)
    self.window:SetVisible(false)
end
