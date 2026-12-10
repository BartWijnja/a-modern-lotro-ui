-- A row of square pips (e.g. Champion fervour, Guardian response tiers).

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local Pips = {}
Pips.__index = Pips

function Widgets.Pips(parent, count, colorName)
    local self = setmetatable({}, Pips)
    self.colorName = colorName
    self.filled = -1
    self.pips = {}
    self.row = Widgets.Box(parent, nil)
    for i = 1, count do
        local border = Widgets.Box(self.row, "pipBorder")
        local inner = Widgets.Box(border, "pipEmpty")
        self.pips[i] = { border = border, inner = inner }
    end
    return self
end

-- size: pip edge in px; gap: space between pips. Returns the row width.
function Pips:SetBounds(x, y, size, gap)
    local n = #self.pips
    local width = n * size + (n - 1) * gap
    self.row:SetPosition(x, y)
    self.row:SetSize(width, size)
    for i, p in ipairs(self.pips) do
        p.border:SetPosition((i - 1) * (size + gap), 0)
        p.border:SetSize(size, size)
        p.inner:SetPosition(1, 1)
        p.inner:SetSize(size - 2, size - 2)
        local glossName = Theme.GlossFor(size - 2)
        if p.gloss == nil and glossName ~= nil then
            p.gloss = Widgets.Overlay(p.inner, glossName)
        end
        if p.gloss ~= nil then
            p.gloss:SetSize(size - 2, size - 2)
        end
    end
    return width
end

-- Lights the first n pips.
function Pips:SetFilled(n)
    n = n or 0
    if n == self.filled then return end
    self.filled = n
    local on, off = Theme.Color(self.colorName), Theme.Color("pipEmpty")
    for i, p in ipairs(self.pips) do
        p.lit = i <= n
        p.inner:SetBackColor(p.lit and on or off)
    end
end

-- Lights pips individually from a list of booleans (only touches changed pips).
function Pips:SetStates(states)
    local on, off = Theme.Color(self.colorName), Theme.Color("pipEmpty")
    for i, p in ipairs(self.pips) do
        local lit = states[i] == true
        if p.lit ~= lit then
            p.lit = lit
            p.inner:SetBackColor(lit and on or off)
        end
    end
    self.filled = -1
end

function Pips:SetVisible(visible)
    self.row:SetVisible(visible)
end
