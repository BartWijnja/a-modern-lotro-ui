-- Movable themed frame. Three styles (DESIGN.md §6):
--   "window": floating windows. Soft shadow (SHADOW px, outside the frame) >
--             2 px trim with a bevel > dark panel with subtle grain > content.
--   "plain":  combat frames, the plainest part of the UI: 1 px bronze trim on
--             an ink-brown surface; no shadow, bevel or grain.
--   "bare":   no container at all (action bars): only the content.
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

-- Idle fade (contextual visibility): when a module reports "idle", the frame
-- waits FADE_HOLD seconds, then fades to settings.idleOpacity over FADE_OUT.
-- Becoming active again restores full opacity instantly: critical info must
-- never lag behind.
local FADE_HOLD, FADE_OUT = 2, 0.5

local function Now()
    return Turbine.Engine.GetGameTime()
end

local Frame = {}
Frame.__index = Frame

local STYLES = {
    window = { shadow = Theme.SHADOW, trim = Theme.TRIM, bevel = true, grain = true, back = "background" },
    plain = { shadow = 0, trim = 1, bevel = false, grain = false, back = "background" },
    bare = { shadow = 0, trim = 0, bevel = false, grain = false, back = nil },
}
Widgets.FRAME_STYLES = STYLES

local function BuildShadow(self, w)
    if self.S == 0 then return end
    self.shadow = {}
    for _, side in ipairs({ "top", "bottom", "left", "right", "tl", "tr", "bl", "br" }) do
        self.shadow[side] = Widgets.Overlay(w, "shadow_" .. side)
    end
end

local function BuildTrim(self, w)
    if self.T == 0 then return end
    self.trim = {}
    for _, side in ipairs({ "top", "bottom", "left", "right" }) do
        local edge = Widgets.Box(w, "border")
        self.trim[side] = { edge = edge, bevel = self.bevel and Widgets.Overlay(edge, "trim_" .. side) or nil }
    end
end

-- name: owner id for callbacks and anchors; title: localized label for unlock mode.
-- opts.interactive: the frame takes mouse clicks while locked (e.g. clicking a
-- fellowship member to target them); other frames let clicks pass through.
-- opts.style: "window" (default), "plain" or "bare".
function Widgets.Frame(name, title, opts)
    local self = setmetatable({}, Frame)
    local style = STYLES[opts ~= nil and opts.style or "window"] or STYLES.window
    self.S, self.T, self.bevel = style.shadow, style.trim, style.bevel
    self.name = name
    self.interactive = opts ~= nil and opts.interactive == true
    self.shown = false
    self.unlocked = false
    self.trimColor = "border"

    local w = Turbine.UI.Window()
    w:SetMouseVisible(self.interactive)
    self.window = w
    BuildShadow(self, w)
    BuildTrim(self, w)
    self.content = Widgets.Box(w, style.back)
    self.grain = style.grain and Widgets.Overlay(self.content, "panel_grain") or nil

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
        local S = self.S
        w:SetPosition(Layout.Snap(w:GetLeft() + S) - S, Layout.Snap(w:GetTop() + S) - S)
        if self.settings ~= nil then
            -- false, not nil: nil would be refilled from the defaults on load.
            self.settings.anchor = false
            self:StorePosition()
        end
        Layout.NotifyMoved(self.name)
    end, name)

    Callbacks.Add(w, "Update", function() self:UpdateFade() end, name)

    -- Start hidden explicitly; modules call SetShown(true) when they have data.
    self:UpdateVisibility()
    Layout.RegisterMovable(self)
    return self
end

function Frame:Resize(width, height)
    local S, T = self.S, self.T
    local w = self.window
    w:SetSize(width + 2 * S, height + 2 * S)
    self:LayoutShadow(width, height)
    self:LayoutTrim(width, height)
    self.content:SetPosition(S + T, S + T)
    self.content:SetSize(width - 2 * T, height - 2 * T)
    if self.grain ~= nil then self.grain:SetSize(width - 2 * T, height - 2 * T) end
    self.handle:SetPosition(S, S)
    self.handle:SetSize(width, height)
    self.handleLabel:SetSize(width, height)
end

function Frame:LayoutShadow(width, height)
    local sh, S = self.shadow, self.S
    if sh == nil then return end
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
end

function Frame:LayoutTrim(width, height)
    local tr, S, T = self.trim, self.S, self.T
    if tr == nil then return end
    local rects = {
        top = { S, S, width, T },
        bottom = { S, S + height - T, width, T },
        left = { S, S + T, T, height - 2 * T },
        right = { S + width - T, S + T, T, height - 2 * T },
    }
    for side, r in pairs(rects) do
        tr[side].edge:SetPosition(r[1], r[2])
        tr[side].edge:SetSize(r[3], r[4])
        if tr[side].bevel ~= nil then tr[side].bevel:SetSize(r[3], r[4]) end
    end
end

-- Visible frame rectangle on screen (without the shadow), including scale.
function Frame:GetRect()
    local w, S = self.window, self.S
    local k = self.scale or 1
    return w:GetLeft() + S * k, w:GetTop() + S * k, (w:GetWidth() - 2 * S) * k, (w:GetHeight() - 2 * S) * k
end

-- Scale (Window:SetScale, from the global UI scaling update) and opacity
-- (settings.opacity, times the idle fade).
-- Scaling is anchored at the top-left so the saved position stays put.
function Frame:ApplyLook(scale)
    local w = self.window
    self.scale = 1
    if scale ~= nil and w.SetScale ~= nil then
        Widgets.Try(w, "SetScalingOriginPoint", 0, 0)
        w:SetScale(scale)
        self.scale = scale
    end
    self:ApplyOpacity()
end

function Frame:ApplyOpacity()
    local base = self.settings ~= nil and self.settings.opacity or 1
    local factor = self.unlocked and 1 or (self.fadeFactor or 1)
    Widgets.Try(self.window, "SetOpacity", base * factor)
end

-- idle: what the module says (out of combat, nothing to watch).
function Frame:SetIdle(idle)
    local s = self.settings
    idle = idle and s ~= nil and s.fadeIdle == true
    if idle == self.idle then return end
    self.idle = idle
    if idle then
        self.fadeStart = Now() + FADE_HOLD
        self:SetWantsUpdates(true, "fade")
    else
        self.fadeStart = nil
        self.fadeFactor = 1
        self:ApplyOpacity()
        self:SetWantsUpdates(false, "fade")
    end
end

function Frame:UpdateFade()
    if self.fadeStart == nil then return end
    local t = Now() - self.fadeStart
    if t < 0 then return end
    local target = self.settings ~= nil and self.settings.idleOpacity or 1
    local f = math.min(t / FADE_OUT, 1)
    self.fadeFactor = 1 - f * (1 - target)
    self:ApplyOpacity()
    if f >= 1 then
        self.fadeStart = nil
        self:SetWantsUpdates(false, "fade")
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
        local S = self.S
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
    if not settings.fadeIdle then self:SetIdle(false) end
    local sw, sh = Layout.GetScreenSize()
    self:Resize(math.min(settings.width, sw), math.min(settings.height, sh))
    self:ApplyLook(settings.scale)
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
    for _, t in pairs(self.trim or {}) do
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
    self.window:SetMouseVisible(unlocked or self.interactive)
    self:UpdateVisibility()
    self:ApplyOpacity()
    if self.onUnlockChanged ~= nil then self.onUnlockChanged(unlocked) end
end

-- Several users (the module, the fade) can want per-frame updates; they
-- stay on while any of them does. key defaults to "module".
function Frame:SetWantsUpdates(on, key)
    self.updateKeys = self.updateKeys or {}
    self.updateKeys[key or "module"] = on and true or nil
    self.window:SetWantsUpdates(next(self.updateKeys) ~= nil)
end

function Frame:Destroy()
    Layout.UnregisterMovable(self)
    Callbacks.RemoveAll(self.name)
    self.window:SetWantsUpdates(false)
    self.window:SetVisible(false)
end
