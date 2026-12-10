-- Stance label text shared by class handlers.
--
-- GetStance() returns a number, and we don't know yet which number means
-- which stance for each class. Until the author has mapped them with
-- /amlu probe, the label shows "Stance N"; add known values to STANCE_KEYS
-- (class -> number -> locale key) as they are confirmed in-game.

local A = AModernLotroUI
local L = A.L

local Stance = {}
A.ClassResources = A.ClassResources or { handlers = {} }
A.ClassResources.Stance = Stance

local STANCE_KEYS = {
    Champion = {},
    Guardian = {},
}
Stance.KEYS = STANCE_KEYS

function Stance.Text(className, value)
    if type(value) ~= "number" then
        return ""
    end
    local keys = STANCE_KEYS[className]
    local key = keys ~= nil and keys[value] or nil
    if key ~= nil then
        return L[key]
    end
    return L.Format("StanceN", value)
end
