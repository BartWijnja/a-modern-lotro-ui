-- Cooldown tracker: a small bar with the skills the player picked (Options ->
-- Cooldowns). Each shows its icon, dimmed with a large countdown while on
-- cooldown, and a short flash when it is ready again. By default only skills
-- on cooldown are shown.
--
-- API (third-party reference): LocalPlayer:GetTrainedSkills() -> SkillList
-- (GetCount, GetItem); Skill:GetSkillInfo() -> SkillInfo (GetName,
-- GetIconImageID); ActiveSkill:GetResetTime() ("when the skill comes off
-- cooldown"). No cooldown events are listed, so this polls: 5 Hz while
-- something is cooling, 1 Hz otherwise, and not at all with nothing picked.
-- Skills are remembered by (localized) name.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Call = A.SafeCall

local OWNER = "Cooldowns"
local GAP = 4
local FAST, SLOW = 0.2, 1

local Cooldowns = {}
A.Modules.Cooldowns = Cooldowns

local function Now()
    return Turbine.Engine.GetGameTime()
end

-- All trained skills that have a cooldown, sorted by name: { name, icon, skill }.
function Cooldowns.TrainedSkills()
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    local list = Call(player, "GetTrainedSkills")
    local out, seen = {}, {}
    for i = 1, Call(list, "GetCount") or 0 do
        local skill = Call(list, "GetItem", i)
        local info = Call(skill, "GetSkillInfo")
        local name = Call(info, "GetName")
        if name ~= nil and not seen[name] and skill ~= nil and skill.GetResetTime ~= nil then
            seen[name] = true
            out[#out + 1] = { name = name, icon = Call(info, "GetIconImageID"), skill = skill }
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

local function NewSlot(parent)
    local slot = {}
    slot.border = Widgets.Box(parent, "barBorder")
    slot.icon = Widgets.Box(slot.border, nil)
    slot.dim = Widgets.Box(slot.border, "shadow", 0.55)
    slot.glow = Widgets.Box(slot.border, "accent", 0)
    slot.flash = Widgets.Flash(slot.glow, "accent", 0)
    slot.text = Widgets.Label(slot.border, "number", "text", "MiddleCenter")
    return slot
end

function Cooldowns:Layout(count)
    local s = self.settings
    local size, cols = s.iconSize, math.max(1, s.columns)
    local shownCols = math.max(1, math.min(cols, count))
    local rows = math.max(1, math.ceil(count / cols))
    local T = A.Theme.TRIM
    s.width = shownCols * size + (shownCols - 1) * GAP + 2 * GAP + 2 * T
    s.height = rows * size + (rows - 1) * GAP + 2 * GAP + 2 * T
    self.frame:ApplySettings(s)
    for i = 1, count do
        local slot = self.slots[i]
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        slot.border:SetPosition(GAP + c * (size + GAP), GAP + r * (size + GAP))
        slot.border:SetSize(size, size)
        for _, part in ipairs({ slot.icon, slot.dim, slot.glow, slot.text }) do
            part:SetPosition(1, 1)
            part:SetSize(size - 2, size - 2)
        end
    end
end

function Cooldowns:Tick()
    if self.frame == nil then return end
    local now = Now()
    local visible, cooling = {}, false
    for _, t in ipairs(self.tracked) do
        local reset = Call(t.skill, "GetResetTime")
        local remaining = type(reset) == "number" and reset - now or 0
        local isCooling = remaining > 0
        if t.wasCooling and not isCooling then t.readyAt = now end
        t.wasCooling, t.remaining = isCooling, remaining
        cooling = cooling or isCooling
        if isCooling or not self.settings.onlyCooling then visible[#visible + 1] = t end
    end
    for i = #self.slots + 1, #visible do self.slots[i] = NewSlot(self.frame.content) end
    if #visible ~= self.count then self:Layout(#visible) end
    self.count = #visible
    for i, slot in ipairs(self.slots) do
        local t = visible[i]
        slot.border:SetVisible(t ~= nil)
        if t ~= nil then
            if slot.iconId ~= t.icon and t.icon ~= nil then
                slot.iconId = t.icon
                Widgets.Try(slot.icon, "SetBackground", t.icon)
            end
            slot.dim:SetVisible(t.wasCooling)
            slot.text:SetText(t.wasCooling and A.Format.Timer(t.remaining) or "")
            if t.readyAt == now then slot.flash:Start(now) end
            slot.flash:Step(now)
        end
    end
    self.cooling = cooling
    self.frame:SetShown(#visible > 0)
end

function Cooldowns:OnUpdate()
    local now = Now()
    local animating = false
    for i = 1, self.count or 0 do
        animating = self.slots[i].flash:Step(now) or animating
    end
    local interval = (self.cooling or animating) and FAST or SLOW
    if now - (self.lastTick or 0) >= interval then
        self.lastTick = now
        self:Tick()
    end
end

-- Module contract ----------------------------------------------------------

function Cooldowns:Rescan()
    self.tracked = {}
    local picked = self.settings.skills or {}
    for _, t in ipairs(Cooldowns.TrainedSkills()) do
        if picked[t.name] then self.tracked[#self.tracked + 1] = t end
    end
    if self.frame ~= nil then
        self.count = -1
        self:Tick()
        self.frame:SetWantsUpdates(#self.tracked > 0)
    end
end

function Cooldowns:ApplySettings(settings)
    self.settings = settings
    if self.frame ~= nil and settings ~= nil then self:Rescan() end
end

function Cooldowns:Enable()
    if self.frame ~= nil then return end
    self.frame = Widgets.Frame(OWNER, L["CooldownsName"])
    self.slots = {}
    self.count = -1
    Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, OWNER)
    self:Rescan()
end

function Cooldowns:Disable()
    if self.frame ~= nil then
        self.frame:Destroy()
        self.frame = nil
    end
    self.slots = {}
    self.tracked = {}
end

function Cooldowns:Destroy()
    self:Disable()
end
