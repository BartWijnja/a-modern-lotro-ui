-- Raid frames: up to 24 compact cells in a grid (columns configurable).
-- Shown when the group has at least settings.minMembers members (default 7,
-- i.e. larger than a fellowship). Cells are created once and reused.

local A = AModernLotroUI
local L = A.L
local Group = A.Group
local MemberCell = A.MemberCell

local OWNER = "RaidFrames"
local MAX = 24
local GAP = 2
local OFFLINE_CHECK = 2

local RaidFrames = {}
A.Modules.RaidFrames = RaidFrames

local function Now()
    return Turbine.Engine.GetGameTime()
end

function RaidFrames:Layout(count)
    local s = self.settings
    local cols = math.max(1, math.min(s.columns or 6, MAX))
    local shownCols = math.max(1, math.min(cols, count))
    local rows = math.max(1, math.ceil(count / cols))
    local T = A.Theme.TRIM
    s.width = shownCols * s.cellWidth + (shownCols - 1) * GAP + 2 * T + 2 * GAP
    s.height = rows * s.cellHeight + (rows - 1) * GAP + 2 * T + 2 * GAP
    self.frame:ApplySettings(s)
    for i, cell in ipairs(self.cells) do
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        cell:SetBounds(GAP + c * (s.cellWidth + GAP), GAP + r * (s.cellHeight + GAP), s.cellWidth, s.cellHeight)
    end
end

function RaidFrames:Update(members, leader)
    if self.frame == nil then return end
    local s = self.settings
    local list = #members >= (s.minMembers or 7) and members or {}
    local n = math.min(#list, MAX)
    self:Layout(n)
    for i, cell in ipairs(self.cells) do
        if i <= n then
            cell:Bind(list[i], list[i] == leader)
        else
            cell:Unbind()
        end
    end
    self.count = n
    self.frame:SetShown(n > 0)
    self.frame:SetWantsUpdates(n > 0)
end

function RaidFrames:OnUpdate()
    if Now() - (self.lastCheck or 0) < OFFLINE_CHECK then return end
    self.lastCheck = Now()
    for i = 1, self.count or 0 do self.cells[i]:Refresh() end
end

-- Module contract ----------------------------------------------------------

function RaidFrames:ApplySettings(settings)
    self.settings = settings
    if self.frame ~= nil and settings ~= nil then
        self:Update(Group.Members(self.player))
    end
end

function RaidFrames:Enable()
    if self.frame ~= nil then return end
    self.frame = A.Widgets.Frame(OWNER, L["RaidFramesName"], { interactive = true })
    self.cells = {}
    for i = 1, MAX do
        self.cells[i] = MemberCell.New(self.frame.content, "raid", OWNER .. ".cell" .. i)
    end
    A.Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, OWNER)
    self.player = Group.Watch(OWNER, function(members, leader) self:Update(members, leader) end)
end

function RaidFrames:Disable()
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

function RaidFrames:Destroy()
    self:Disable()
end
