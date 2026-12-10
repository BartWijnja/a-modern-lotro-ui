-- Themed status bar: 1 px bronze trim, dark track, colored fill with a faint
-- top highlight, and centered value text.

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local StatusBar = {}
StatusBar.__index = StatusBar

function Widgets.StatusBar(parent, colorName, fontRole)
    local self = setmetatable({}, StatusBar)
    self.colorName = colorName
    self.fraction = 0
    self.border = Widgets.Box(parent, "border")
    self.track = Widgets.Box(self.border, "track")
    self.fill = Widgets.Box(self.track, colorName)
    self.highlight = Widgets.Box(self.fill, "highlight")
    self.text = Widgets.Label(self.track, fontRole or "number", "text", "MiddleCenter")
    return self
end

function StatusBar:SetBounds(x, y, width, height)
    self.width, self.height = width, height
    self.border:SetPosition(x, y)
    self.border:SetSize(width, height)
    self.track:SetPosition(1, 1)
    self.track:SetSize(width - 2, height - 2)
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
    self.highlight:SetSize(math.max(w, 1), math.max(math.floor(innerH / 3), 1))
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

function StatusBar:SetText(text)
    self.text:SetText(text or "")
end

function StatusBar:SetColor(colorName)
    if colorName ~= self.colorName then
        self.colorName = colorName
        self.fill:SetBackColor(Theme.Color(colorName))
    end
end

function StatusBar:SetVisible(visible)
    self.border:SetVisible(visible)
end
