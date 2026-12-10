-- One fellowship/raid member: name, level, morale, power, a leader marker and
-- dead/offline state. Two styles:
--   "party": name row + morale bar with numbers + thin power bar
--   "raid":  compact; the name sits on the morale bar, power is a thin line
-- Clicking targets the member when the client has Lotro.EntityControl
-- (SetEntity); otherwise the cell is display-only.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Format = A.Format
local Call = A.SafeCall

local PAD = 4
local NAME_H = 16
local MARK = 8

local MemberCell = {}
MemberCell.__index = MemberCell
A.MemberCell = MemberCell

MemberCell.PARTY_HEIGHT = PAD + NAME_H + 2 + 18 + 2 + 8 + PAD

function MemberCell.New(parent, style, owner)
    local self = setmetatable({ style = style, owner = owner }, MemberCell)
    self.root = Widgets.Box(parent, nil)
    self.root:SetMouseVisible(true)
    if style == "party" then
        self.name = Widgets.Label(self.root, "body", "text", "MiddleLeft")
        self.level = Widgets.Label(self.root, "numberSmall", "textDim", "MiddleRight")
        self.morale = Widgets.StatusBar(self.root, "morale", "numberSmall")
        self.power = Widgets.StatusBar(self.root, "power", "numberSmall")
    else
        self.morale = Widgets.StatusBar(self.root, "morale", "small")
        self.power = Widgets.StatusBar(self.root, "power", "small")
    end
    self.leader = Widgets.Box(self.root, "barBorder")
    self.leaderFill = Widgets.Box(self.leader, "accent")
    self.leader:SetVisible(false)

    -- Click-to-target: an EntityControl on top, if this client has one.
    local EntityControl = Turbine.UI.Lotro.EntityControl
    if EntityControl ~= nil then
        local ok, ec = pcall(EntityControl)
        if ok and ec ~= nil and ec.SetEntity ~= nil then
            ec:SetParent(self.root)
            ec:SetMouseVisible(true)
            self.entityControl = ec
        end
    end
    self.root:SetVisible(false)
    return self
end

function MemberCell:SetBounds(x, y, w, h)
    self.root:SetPosition(x, y)
    self.root:SetSize(w, h)
    if self.style == "party" then
        self.leader:SetPosition(PAD, PAD + (NAME_H - MARK) / 2)
        self.name:SetPosition(PAD + MARK + PAD, PAD)
        self.name:SetSize(w - 3 * PAD - MARK - 36, NAME_H)
        self.level:SetPosition(w - PAD - 36, PAD)
        self.level:SetSize(36, NAME_H)
        local y2 = PAD + NAME_H + 2
        self.morale:SetBounds(PAD, y2, w - 2 * PAD, 18)
        self.power:SetBounds(PAD, y2 + 20, w - 2 * PAD, 8)
    else
        self.morale:SetBounds(0, 0, w, h - 6)
        self.power:SetBounds(0, h - 5, w, 5)
        self.leader:SetPosition(2, 2)
    end
    self.leader:SetSize(MARK, MARK)
    self.leaderFill:SetPosition(1, 1)
    self.leaderFill:SetSize(MARK - 2, MARK - 2)
    if self.entityControl ~= nil then
        self.entityControl:SetPosition(0, 0)
        self.entityControl:SetSize(w, h)
    end
end

function MemberCell:Refresh()
    local m = self.member
    if m == nil then return end
    local morale, maxMorale = Call(m, "GetMorale"), Call(m, "GetMaxMorale")
    local power, maxPower = Call(m, "GetPower"), Call(m, "GetMaxPower")
    local offline = Call(m, "IsLinkDead") == true
    local dead = type(morale) == "number" and morale <= 0
    local name = Call(m, "GetName") or "?"

    self.morale:SetValue(morale, maxMorale)
    self.power:SetValue(power, maxPower)
    -- State is shown with text as well as colour.
    local stateText = offline and L["Offline"] or (dead and L["Dead"] or nil)
    self.morale:SetColor((offline or dead) and "conGrey" or "morale")
    if self.style == "party" then
        self.name:SetText(name)
        Widgets.SetLabelColor(self.name, (offline or dead) and "textDim" or "text")
        local level = Call(m, "GetLevel")
        self.level:SetText(type(level) == "number" and string.format("%d", level) or "")
        self.morale:SetText(stateText or Format.Bar(morale, maxMorale, self.textFormat))
    else
        self.morale:SetText(stateText ~= nil and (name .. " " .. stateText) or name)
    end
end

function MemberCell:Bind(member, isLeader, textFormat)
    if member ~= self.member then
        self:Unbind()
        self.member = member
        local function On(event)
            Callbacks.Add(member, event, function() self:Refresh() end, self.owner)
        end
        for _, event in ipairs({ "MoraleChanged", "MaxMoraleChanged", "PowerChanged",
                                 "MaxPowerChanged", "LevelChanged", "NameChanged" }) do
            On(event)
        end
        if self.entityControl ~= nil then
            pcall(self.entityControl.SetEntity, self.entityControl, member)
        end
    end
    self.textFormat = textFormat
    self.leader:SetVisible(isLeader == true)
    self.root:SetVisible(true)
    self:Refresh()
end

function MemberCell:Unbind()
    Callbacks.RemoveAll(self.owner)
    if self.entityControl ~= nil and self.member ~= nil then
        pcall(self.entityControl.SetEntity, self.entityControl, nil)
    end
    self.member = nil
    self.root:SetVisible(false)
end
