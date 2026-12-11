-- Shared layout for the player and target frames (DESIGN.md §8, approved
-- mockup design/mockups/combat-zone.html):
--   name ....................... level      (target: mirrored)
--   [ morale bar, 20 px, numbers       ]
--   [ power bar, 8 px, no text         ]
-- A plain combat frame: 1 px bronze trim, bright gold in combat, no ornament.
-- States: low morale (<30%: other colour + rim + marker), dead (grey + "Dead").

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Format = A.Format

local UnitFrame = {}
UnitFrame.__index = UnitFrame
A.UnitFrame = UnitFrame

local PAD = 4          -- one grid unit
local HEADER_H = 18
local MORALE_H = 20
local POWER_H = 8
local LEVEL_W = 44
local MARK_W = 3       -- low-morale marker: a strip beside the bar (shape, not only colour)
local LOW = 0.3

UnitFrame.HEIGHT = PAD + HEADER_H + PAD + MORALE_H + 2 + POWER_H + PAD + 2 * Widgets.FRAME_STYLES.plain.trim

-- opts.mirror: lay out right-to-left (the target frame mirrors the player's).
function UnitFrame.New(name, title, opts)
    local self = setmetatable({}, UnitFrame)
    self.mirror = opts ~= nil and opts.mirror == true
    self.frame = Widgets.Frame(name, title, { style = "plain" })
    local content = self.frame.content
    self.nameLabel = Widgets.Label(content, "name", "text", self.mirror and "MiddleRight" or "MiddleLeft")
    self.levelLabel = Widgets.Label(content, "numberSmall", "textDim", self.mirror and "MiddleLeft" or "MiddleRight")
    self.lowMark = Widgets.Box(content, "moraleLow")
    self.lowMark:SetVisible(false)
    self.morale = Widgets.StatusBar(content, "morale", "number")
    self.morale:SetMirror(self.mirror)
    self.power = Widgets.StatusBar(content, "power", "numberSmall")
    self.power:SetMirror(self.mirror)
    self.combat = false
    return self
end

function UnitFrame:ApplySettings(settings)
    self.settings = settings
    settings.height = UnitFrame.HEIGHT
    self.frame:ApplySettings(settings)
    local w = self.frame:GetContentSize()
    local inner = w - 2 * PAD
    local nameX = self.mirror and PAD + LEVEL_W or PAD
    local levelX = self.mirror and PAD or w - PAD - LEVEL_W
    self.nameLabel:SetPosition(nameX, PAD)
    self.nameLabel:SetSize(inner - LEVEL_W, HEADER_H)
    self.levelLabel:SetPosition(levelX, PAD)
    self.levelLabel:SetSize(LEVEL_W, HEADER_H)
    local y = PAD + HEADER_H + PAD
    self.morale:SetBounds(PAD, y, inner, MORALE_H)
    self.lowMark:SetPosition(self.mirror and w - MARK_W or 0, y)
    self.lowMark:SetSize(MARK_W, MORALE_H)
    self.power:SetBounds(PAD, y + MORALE_H + 2, inner, POWER_H)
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
    local hasMax = type(current) == "number" and type(max) == "number" and max > 0
    local dead = hasMax and current <= 0
    local low = hasMax and not dead and current / max < LOW
    self.morale:SetColor(dead and "textMuted" or (low and "moraleLow" or "morale"))
    self.morale:SetRimColor(low and "moraleLow" or "barBorder")
    self.lowMark:SetVisible(low)
    Widgets.SetLabelColor(self.nameLabel, dead and "textMuted" or "text")
    if dead then
        self.morale:SetValue(1, 1) -- a full grey bar reads as "dead" at a glance
        self.morale:SetText(L["Dead"])
    elseif hasMax then
        self.morale:SetText(Format.Bar(current, max, self.settings and self.settings.textFormat))
    else
        -- No max morale (e.g. a non-combat NPC): show nothing rather than "0 / 0  0%".
        self.morale:SetText("")
    end
end

-- The power bar is 8 px: length and colour only, no text (DESIGN.md §4/§8).
function UnitFrame:SetPower(current, max)
    self.power:SetValue(current, max)
    self.power:SetText("")
end

-- In combat: a thin bright-gold trim (DESIGN.md §8), no flashing.
function UnitFrame:SetCombat(inCombat)
    if inCombat ~= self.combat then
        self.combat = inCombat
        self.frame:SetTrimColor(inCombat and "combat" or "border")
    end
end

function UnitFrame:SetShown(shown)
    self.frame:SetShown(shown)
end

function UnitFrame:Destroy()
    self.frame:Destroy()
end
