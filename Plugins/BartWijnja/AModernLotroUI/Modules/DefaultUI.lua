-- Hides the game's own windows that this plugin replaces: vitals (your
-- morale/power), target and fellowship. Uses Lotro.LotroUI.SetEnabled with
-- the LotroUIElement values the API offers. Each one is an option, off by
-- default, and everything is switched back on when the module is disabled or
-- the plugin unloads, so a broken setup can never leave you without them.
-- (Bags have their own option in the bag window; quickslot bars have no
-- LotroUI element and are left to the skin / game options.)

local A = AModernLotroUI

local DefaultUI = { hidden = {} }
A.Modules.DefaultUI = DefaultUI

-- setting key -> LotroUIElement name
DefaultUI.ELEMENTS = {
    hideVitals = "Vitals",
    hideTarget = "Target",
    hideParty = "Party",
}

local function SetGameElement(elementName, enabled)
    local LotroUI = Turbine.UI.Lotro.LotroUI
    local Element = Turbine.UI.Lotro.LotroUIElement
    if LotroUI == nil or Element == nil or LotroUI.SetEnabled == nil or Element[elementName] == nil then
        return false
    end
    return pcall(LotroUI.SetEnabled, Element[elementName], enabled)
end

function DefaultUI:Apply()
    if not self.enabled or self.settings == nil then return end
    for key, elementName in pairs(DefaultUI.ELEMENTS) do
        local hide = self.settings[key] == true
        if hide ~= (self.hidden[elementName] == true) then
            if SetGameElement(elementName, not hide) then
                self.hidden[elementName] = hide or nil
            end
        end
    end
end

function DefaultUI:RestoreAll()
    for elementName in pairs(self.hidden) do
        SetGameElement(elementName, true)
    end
    self.hidden = {}
end

-- Module contract ----------------------------------------------------------

function DefaultUI:ApplySettings(settings)
    self.settings = settings
    self:Apply()
end

function DefaultUI:Enable()
    self.enabled = true
    self:Apply()
end

function DefaultUI:Disable()
    self:RestoreAll()
    self.enabled = false
end

function DefaultUI:Destroy()
    self:Disable()
end
