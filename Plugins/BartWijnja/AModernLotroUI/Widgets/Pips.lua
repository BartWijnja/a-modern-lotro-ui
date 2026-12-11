-- A row of square pips (e.g. Champion fervour, Guardian response tiers).

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local Pips = {}
Pips.__index = Pips

-- opts.outline: empty pips show an outline in the pip colour (DESIGN.md §8)
-- instead of a quiet bronze rim.
function Widgets.Pips(parent, count, colorName, opts)
    local self = setmetatable({}, Pips)
    self.colorName = colorName
    self.emptyName = opts ~= nil and opts.outline and "background" or "pipEmpty"
    self.filled = -1
    self.pips = {}
    self.row = Widgets.Box(parent, nil)
    for i = 1, count do
        local border = Widgets.Box(self.row, opts ~= nil and opts.outline and colorName or "pipBorder")
        local inner = Widgets.Box(border, self.emptyName)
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
    end
    return width
end

-- Lights the first n pips.
function Pips:SetFilled(n)
    n = n or 0
    if n == self.filled then return end
    self.filled = n
    local on, off = Theme.Color(self.colorName), Theme.Color(self.emptyName)
    for i, p in ipairs(self.pips) do
        p.lit = i <= n
        p.inner:SetBackColor(p.lit and on or off)
    end
end

-- Lights pips individually from a list of booleans (only touches changed pips).
function Pips:SetStates(states)
    local on, off = Theme.Color(self.colorName), Theme.Color(self.emptyName)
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
