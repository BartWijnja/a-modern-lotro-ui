-- Fellowship frames: up to 6 members stacked vertically. Hidden when you're
-- not in a fellowship, and (by default) when the group grows into a raid,
-- where the raid frames take over. Offline state has no event, so it is
-- re-checked every 2 s while in a group.

local A = AModernLotroUI
local L = A.L
local Group = A.Group
local MemberCell = A.MemberCell

local OWNER = "PartyFrames"
local MAX = 6
local GAP = 4
local OFFLINE_CHECK = 2

local PartyFrames = {}
A.Modules.PartyFrames = PartyFrames

local function Now()
    return Turbine.Engine.GetGameTime()
end

function PartyFrames:Layout(count)
    local s = self.settings
    local rows = math.max(count, 1)
    s.height = rows * MemberCell.PARTY_HEIGHT + (rows - 1) * GAP + 2 * A.Theme.TRIM
    self.frame:ApplySettings(s)
    local w = self.frame:GetContentSize()
    for i, cell in ipairs(self.cells) do
        cell:SetBounds(0, (i - 1) * (MemberCell.PARTY_HEIGHT + GAP), w, MemberCell.PARTY_HEIGHT)
    end
end

function PartyFrames:Update(members, leader)
    if self.frame == nil then return end
    local s = self.settings
    local list = {}
    for _, m in ipairs(members) do
        if s.showSelf or not Group.IsSelf(self.player, m) then list[#list + 1] = m end
    end
    local inRaid = #members > MAX
    if inRaid and s.hideInRaid then list = {} end

    local n = math.min(#list, MAX)
    self:Layout(n)
    for i, cell in ipairs(self.cells) do
        if i <= n then
            cell:Bind(list[i], list[i] == leader, s.textFormat)
        else
            cell:Unbind()
        end
    end
    self.count = n
    self.frame:SetShown(n > 0)
    self.frame:SetWantsUpdates(n > 0)
end

function PartyFrames:OnUpdate()
    if Now() - (self.lastCheck or 0) < OFFLINE_CHECK then return end
    self.lastCheck = Now()
    for i = 1, self.count or 0 do self.cells[i]:Refresh() end
end

-- Module contract ----------------------------------------------------------

function PartyFrames:ApplySettings(settings)
    self.settings = settings
    if self.frame ~= nil and settings ~= nil then
        self:Update(Group.Members(self.player))
    end
end

function PartyFrames:Enable()
    if self.frame ~= nil then return end
    self.frame = A.Widgets.Frame(OWNER, L["PartyFramesName"], { interactive = true })
    self.cells = {}
    for i = 1, MAX do
        self.cells[i] = MemberCell.New(self.frame.content, "party", OWNER .. ".cell" .. i)
    end
    A.Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, OWNER)
    self.player = Group.Watch(OWNER, function(members, leader) self:Update(members, leader) end)
end

function PartyFrames:Disable()
    Group.Unwatch(OWNER)
    if self.cells ~= nil then
        for _, cell in ipairs(self.cells) do cell:Unbind() end
    end
    if self.frame ~= nil then
        self.frame:Destroy()
        self.frame = nil
    end
    self.cells = nil
end

function PartyFrames:Destroy()
    self:Disable()
end
