-- Shared layout for the player and target frames:
--   name ........................ level
--   [ morale bar with numbers        ]
--   [ power bar                      ]
-- Only draws; the modules decide what data goes in.

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme
local Format = A.Format

local UnitFrame = {}
UnitFrame.__index = UnitFrame
A.UnitFrame = UnitFrame

local PAD = 4          -- one grid unit
local HEADER_H = 18
local MORALE_H = 22    -- inner 20: 16 px numbers, gloss_20
local POWER_H = 16     -- inner 14: 14 px numbers, gloss_14
local LEVEL_W = 40
local MARK = 10        -- combat marker: a shape, so combat is not shown by colour alone

-- Frame height for the layout above (content + trim top and bottom).
UnitFrame.HEIGHT = PAD + HEADER_H + PAD + MORALE_H + PAD + POWER_H + PAD + 2 * Theme.TRIM

function UnitFrame.New(name, title)
    local self = setmetatable({}, UnitFrame)
    self.frame = Widgets.Frame(name, title)
    local content = self.frame.content
    self.nameLabel = Widgets.Label(content, "name", "text", "MiddleLeft")
    self.levelLabel = Widgets.Label(content, "numberSmall", "textDim", "MiddleRight")
    self.combatMark = Widgets.Box(content, "barBorder")
    self.combatFill = Widgets.Box(self.combatMark, "combat")
    self.combatMark:SetVisible(false)
    self.morale = Widgets.StatusBar(content, "morale", "number")
    self.power = Widgets.StatusBar(content, "power", "numberSmall")
    self.combat = false
    return self
end

function UnitFrame:ApplySettings(settings)
    self.settings = settings
    settings.height = UnitFrame.HEIGHT
    self.frame:ApplySettings(settings)
    local w = self.frame:GetContentSize()
    local inner = w - 2 * PAD
    self.nameLabel:SetPosition(PAD, PAD)
    self.nameLabel:SetSize(inner - LEVEL_W - MARK - PAD, HEADER_H)
    self.combatMark:SetPosition(w - PAD - LEVEL_W - MARK, PAD + math.floor((HEADER_H - MARK) / 2))
    self.combatMark:SetSize(MARK, MARK)
    self.combatFill:SetPosition(1, 1)
    self.combatFill:SetSize(MARK - 2, MARK - 2)
    self.levelLabel:SetPosition(w - PAD - LEVEL_W, PAD)
    self.levelLabel:SetSize(LEVEL_W, HEADER_H)
    local y = PAD + HEADER_H + PAD
    self.morale:SetBounds(PAD, y, inner, MORALE_H)
    y = y + MORALE_H + PAD
    self.power:SetBounds(PAD, y, inner, POWER_H)
end

function UnitFrame:SetName(name)
    self.nameLabel:SetText(name or "")
end

function UnitFrame:SetLevel(level, colorKey)
    if type(level) == "number" then
        self.levelLabel:SetText(string.format("%d", level))
    else
        self.levelLabel:SetText("")
    end
    Widgets.SetLabelColor(self.levelLabel, colorKey or "textDim")
end

function UnitFrame:SetMorale(current, max)
    self.morale:SetValue(current, max)
    -- No max morale (e.g. a non-combat NPC): show nothing rather than "0 / 0  0%".
    if type(current) == "number" and type(max) == "number" and max > 0 then
        self.morale:SetText(Format.Bar(current, max, self.settings and self.settings.textFormat))
    else
        self.morale:SetText("")
    end
end

function UnitFrame:SetPower(current, max)
    self.power:SetValue(current, max)
    if type(current) == "number" and type(max) == "number" and max > 0 then
        self.power:SetText(Format.Bar(current, max, self.settings and self.settings.powerFormat))
    else
        self.power:SetText("")
    end
end

-- In combat the trim turns red and a small red square appears by the level:
-- visible at a glance, and not by colour alone.
function UnitFrame:SetCombat(inCombat)
    if inCombat ~= self.combat then
        self.combat = inCombat
        self.frame:SetTrimColor(inCombat and "combat" or "border")
        self.combatMark:SetVisible(inCombat)
    end
end

function UnitFrame:SetShown(shown)
    self.frame:SetShown(shown)
end

function UnitFrame:Destroy()
    self.frame:Destroy()
end
