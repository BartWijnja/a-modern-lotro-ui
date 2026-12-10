-- Tiny OOP helper compatible with Turbine's control classes.
-- Usage:
--   local MyWindow = A.Class(Turbine.UI.Window)
--   function MyWindow:Constructor(...) Turbine.UI.Window.Constructor(self); ... end
--   local w = MyWindow(...)
-- Methods resolve through the base via __index, so Turbine methods keep working.

local A = AModernLotroUI

local function IsA(obj, klass)
    local c = getmetatable(obj)
    while c ~= nil do
        if c == klass then
            return true
        end
        c = c.base
    end
    return false
end

function A.Class(base)
    local c = {}
    c.__index = c
    c.base = base
    c.IsA = IsA
    setmetatable(c, {
        __index = base,
        __call = function(klass, ...)
            local obj = {}
            setmetatable(obj, klass)
            if klass.Constructor ~= nil then
                klass.Constructor(obj, ...)
            end
            return obj
        end,
    })
    return c
end
