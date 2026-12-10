-- A short "ready!" flash on a glow box: full brightness, easing back to its
-- resting alpha in DURATION seconds. Kept under 300 ms: long UI animations
-- distract and can cause motion discomfort. Driven by the owner's Update
-- handler only while running (Step returns false when done).

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme

local DURATION = 0.25

local Flash = {}
Flash.__index = Flash

function Widgets.Flash(box, colorName, restAlpha)
    return setmetatable({ box = box, colorName = colorName, rest = restAlpha }, Flash)
end

local function Paint(self, alpha)
    -- Quantised so Theme.Color's cache stays small.
    alpha = math.floor(alpha * 20 + 0.5) / 20
    self.box:SetBackColor(Theme.Color(self.colorName, alpha))
end

function Flash:Start(now)
    self.startedAt = now
    Paint(self, 1)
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
    Paint(self, 1 - t * (1 - self.rest))
    return true
end
