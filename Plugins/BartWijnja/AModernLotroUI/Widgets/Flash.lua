-- A short "ready!" pop-in on a glow box: full brightness, easing back to its
-- resting alpha in DURATION seconds. 150 ms, as DESIGN.md §8/§9 asks for small
-- state changes; long UI animations distract. Driven by the owner's Update
-- handler only while running (Step returns false when done).

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local DURATION = 0.15

local Flash = {}
Flash.__index = Flash

-- fromAlpha (default 1): where the animation starts. 1 = a flash that settles
-- down to restAlpha; below restAlpha = a pop-in that settles up to it.
function Widgets.Flash(box, colorName, restAlpha, fromAlpha)
    return setmetatable({ box = box, colorName = colorName, rest = restAlpha, from = fromAlpha or 1 }, Flash)
end

local function Paint(self, alpha)
    -- Quantised so Theme.Color's cache stays small.
    alpha = math.floor(alpha * 20 + 0.5) / 20
    self.box:SetBackColor(Theme.Color(self.colorName, alpha))
end

function Flash:Start(now)
    self.startedAt = now
    Paint(self, self.from)
end

function Flash:IsRunning()
    return self.startedAt ~= nil
end

function Flash:Step(now)
    if self.startedAt == nil then return false end
    local t = (now - self.startedAt) / DURATION
    if t >= 1 then
        self.startedAt = nil
        Paint(self, self.rest)
        return false
    end
    Paint(self, self.from + t * (self.rest - self.from))
    return true
end
