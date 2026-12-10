-- Class resource frame (below the player frame by default).
--
-- Picks a handler for the player's class from A.ClassResources.handlers; for a
-- class without a handler it shows nothing (except a placeholder in unlock
-- mode). Handlers react to class-attribute events, but the documentation we
-- have is a third-party summary, so as a safety net the module also re-reads
-- the values at 5 Hz while in combat or while the handler reports activity
-- (lit pips). Out of combat and idle, updates are off.

local A = AModernLotroUI
local L = A.L
local Callbacks = A.Callbacks
local Call = A.SafeCall

local OWNER = "ClassResources"
local POLL_INTERVAL = 0.2
local ATTRS_RETRY_INTERVAL = 1
local ATTRS_RETRY_LIMIT = 60
local PLACEHOLDER_HEIGHT = 26

A.ClassResources = A.ClassResources or { handlers = {} }

local ClassResources = {}
A.Modules.ClassResources = ClassResources

-- Name of the player's class in Turbine.Gameplay.Class ("Champion", ...).
function ClassResources.GetClassName(player)
    local value = Call(player, "GetClass")
    local classes = Turbine.Gameplay.Class
    if value == nil or classes == nil then return nil end
    for name, v in pairs(classes) do
        if v == value then return name end
    end
    return nil
end

local function Now()
    return Turbine.Engine.GetGameTime()
end

function ClassResources:WantsUpdates()
    if self.attrs == nil then
        return self.retries ~= nil and self.retries < ATTRS_RETRY_LIMIT
    end
    if self.handler == nil then return false end
    return self.inCombat or self.handler:IsActive() or self.handler:IsAnimating()
end

function ClassResources:UpdateLoop()
    if self.frame ~= nil then
        self.frame:SetWantsUpdates(self:WantsUpdates())
        local active = self.handler ~= nil and self.handler:IsActive()
        self.frame:SetIdle(not self.inCombat and not active)
    end
end

function ClassResources:OnUpdate()
    local now = Now()
    if self.attrs == nil then
        if now - (self.lastTry or 0) >= ATTRS_RETRY_INTERVAL then
            self.lastTry = now
            self.retries = (self.retries or 0) + 1
            self:TryAttach()
        end
    else
        if now - (self.lastPoll or 0) >= POLL_INTERVAL then
            self.lastPoll = now
            self.handler:Refresh()
        end
        -- Flashes run every frame, but only for their ~0.25 s.
        if self.handler:IsAnimating() then
            self.handler:Animate(now)
        end
    end
    self:UpdateLoop()
end

-- Class attributes can be missing right after login or during a loading
-- screen, so attaching is retried for a while.
function ClassResources:TryAttach()
    local factory = A.ClassResources.handlers[self.className or ""]
    if factory == nil then return end
    local attrs = Call(self.player, "GetClassAttributes")
    if attrs == nil then return end
    self.attrs = attrs
    local width = self.frame:GetContentSize()
    self.handler = factory.New(self.frame.content, attrs, width, OWNER)
    self.settings.height = self.handler:Height() + 2 * A.Theme.TRIM
    self.frame:ApplySettings(self.settings)
    self.handler:Subscribe(function() self:UpdateLoop() end)
    self.handler:Refresh()
    self.frame:SetShown(true)
    A.Log.Info(OWNER, "attached " .. self.className .. " resources")
end

-- Module contract ----------------------------------------------------------

function ClassResources:ApplySettings(settings)
    self.settings = settings
    if self.frame ~= nil and settings ~= nil then
        self.frame:ApplySettings(settings)
    end
end

function ClassResources:Enable()
    if self.frame ~= nil then return end
    self.player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.className = ClassResources.GetClassName(self.player)
    A.Log.Debug(OWNER, "class: " .. tostring(self.className))

    self.frame = A.Widgets.Frame(OWNER, L["ClassResourcesName"], { style = "plain" })
    self.settings.height = PLACEHOLDER_HEIGHT
    self.frame:ApplySettings(self.settings)
    self.inCombat = Call(self.player, "IsInCombat") == true

    Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, OWNER)
    Callbacks.Add(self.player, "InCombatChanged", function()
        self.inCombat = Call(self.player, "IsInCombat") == true
        self:UpdateLoop()
    end, OWNER)

    if A.ClassResources.handlers[self.className or ""] ~= nil then
        self.retries = 0
        self:TryAttach()
    end
    self:UpdateLoop()
end

function ClassResources:Disable()
    if self.handler ~= nil then
        self.handler:Destroy()
        self.handler = nil
    end
    Callbacks.RemoveAll(OWNER)
    if self.frame ~= nil then
        self.frame:Destroy()
        self.frame = nil
    end
    self.attrs = nil
    self.retries = nil
end

function ClassResources:Destroy()
    self:Disable()
    self.player = nil
end
