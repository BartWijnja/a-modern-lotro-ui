-- Status bar (DESIGN.md §4/§6): 1 px dark rim, a darker "missing" track, a flat
-- coloured fill (no texture on bars) and centred, outlined value text.
-- A mirrored bar (target frame) fills from the right.

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local StatusBar = {}
StatusBar.__index = StatusBar

function Widgets.StatusBar(parent, colorName, fontRole)
    local self = setmetatable({}, StatusBar)
    self.colorName = colorName
    self.rimColor = "barBorder"
    self.fraction = 0
    self.border = Widgets.Box(parent, "barBorder")
    self.track = Widgets.Box(self.border, "track")
    self.fill = Widgets.Box(self.track, colorName)
    -- A black copy 1 px down-right acts as a drop shadow, so the numbers stay
    -- readable over bright fills even if the outline font style is missing.
    self.shadowText = Widgets.Label(self.track, fontRole or "number", "shadow", "MiddleCenter")
    self.text = Widgets.Label(self.track, fontRole or "number", "text", "MiddleCenter")
    return self
end

function StatusBar:SetMirror(mirror)
    self.mirror = mirror == true
    self:Redraw()
end

function StatusBar:SetBounds(x, y, width, height)
    self.width, self.height = width, height
    self.border:SetPosition(x, y)
    self.border:SetSize(width, height)
    self.track:SetPosition(1, 1)
    self.track:SetSize(width - 2, height - 2)
    self.shadowText:SetPosition(1, 1)
    self.shadowText:SetSize(width - 2, height - 2)
    self.text:SetPosition(0, 0)
    self.text:SetSize(width - 2, height - 2)
    self:Redraw()
end

function StatusBar:Redraw()
    if self.width == nil then return end
    local innerW, innerH = self.width - 2, self.height - 2
    local w = math.floor(innerW * self.fraction + 0.5)
    self.fill:SetVisible(w > 0)
    self.fill:SetSize(math.max(w, 1), innerH)
    self.fill:SetPosition(self.mirror and innerW - math.max(w, 1) or 0, 0)
end

-- Sets the fill from current/max; tolerant of nil or zero max (fill empty).
function StatusBar:SetValue(current, max)
    local f = 0
    if type(current) == "number" and type(max) == "number" and max > 0 then
        f = A.Layout.Clamp(current / max, 0, 1)
    end
    if f ~= self.fraction then
        self.fraction = f
        self:Redraw()
    end
end

function StatusBar:GetFraction()
    return self.fraction
end

function StatusBar:SetText(text)
    self.text:SetText(text or "")
    self.shadowText:SetText(text or "")
end

function StatusBar:SetTextColor(colorName)
    self.text:SetForeColor(Theme.Color(colorName))
end

function StatusBar:SetColor(colorName)
    if colorName ~= self.colorName then
        self.colorName = colorName
        self.fill:SetBackColor(Theme.Color(colorName))
    end
end

-- The rim is the second cue for low morale (DESIGN.md §4), besides the colour.
function StatusBar:SetRimColor(colorName)
    if colorName ~= self.rimColor then
        self.rimColor = colorName
        self.border:SetBackColor(Theme.Color(colorName))
    end
end

function StatusBar:SetVisible(visible)
    self.border:SetVisible(visible)
end
