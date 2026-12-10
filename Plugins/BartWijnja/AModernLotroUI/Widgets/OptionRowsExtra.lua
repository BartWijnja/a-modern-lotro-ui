-- More option rows: colour (swatch + R/G/B sliders), button (with an
-- in-window "click again to confirm" step for destructive actions) and input
-- (text box + button).

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Options = A.Options
local Rows = Widgets.OptionRows

local CONFIRM_SECONDS = 5

local function Root(width)
    local c = Turbine.UI.Control()
    c:SetSize(width, Rows.HEIGHT)
    c:SetMouseVisible(true)
    return c
end

local function Now()
    return Turbine.Engine.GetGameTime()
end

local function RowLabel(parent, text)
    local l = Widgets.Label(parent, "body", "text", "MiddleLeft")
    l:SetSize(Rows.LABEL_W - 8, Rows.HEIGHT)
    l:SetText(text)
    return l
end

function Rows.builders.color(row, width, owner)
    local root = Root(width)
    RowLabel(root, Rows.Caption(row))
    local swatchBorder = Widgets.Box(root, "barBorder")
    swatchBorder:SetPosition(Rows.LABEL_W, 3)
    swatchBorder:SetSize(28, Rows.HEIGHT - 6)
    local swatch = Turbine.UI.Control()
    swatch:SetParent(swatchBorder)
    swatch:SetMouseVisible(false)
    swatch:SetPosition(1, 1)
    swatch:SetSize(26, Rows.HEIGHT - 8)

    local left = Rows.LABEL_W + 36
    local barW = math.floor((width - left - 2 * 6) / 3)
    local bars = {}
    local state = { refreshing = false }

    local function Current()
        local c = Options.Get(row) or { 1, 1, 1, 1 }
        return { c[1], c[2], c[3], c[4] or 1 }
    end
    local function Paint(c)
        swatch:SetBackColor(Turbine.UI.Color(1, c[1], c[2], c[3]))
    end
    for i = 1, 3 do
        local bar = Turbine.UI.Lotro.ScrollBar()
        bar:SetParent(root)
        bar:SetOrientation(Turbine.UI.Orientation.Horizontal)
        bar:SetPosition(left + (i - 1) * (barW + 6), 6)
        bar:SetSize(barW, 12)
        bar:SetMinimum(0)
        bar:SetMaximum(255)
        bars[i] = bar
        Callbacks.Add(bar, "ValueChanged", function()
            if state.refreshing then return end
            local c = Current()
            c[i] = bar:GetValue() / 255
            Paint(c)
            Options.Set(row, c)
        end, owner)
    end
    local function Refresh()
        local c = Current()
        state.refreshing = true
        for i = 1, 3 do
            bars[i]:SetValue(math.floor(c[i] * 255 + 0.5))
        end
        state.refreshing = false
        Paint(c)
    end
    return { control = root, Refresh = Refresh }
end

-- row.onClick(): the action. row.confirm = true: the first click only arms
-- the button ("Click again to confirm"); a second click within 5 s runs it.
function Rows.builders.button(row, width, owner)
    local root = Root(width)
    local button = Turbine.UI.Lotro.Button()
    button:SetParent(root)
    button:SetPosition(row.indent and Rows.LABEL_W or 0, 2)
    button:SetSize(row.width or 220, Rows.HEIGHT - 4)
    local armedAt = nil
    local function Refresh()
        armedAt = nil
        button:SetText(Rows.Caption(row))
    end
    Callbacks.Add(button, "Click", function()
        if row.confirm and (armedAt == nil or Now() - armedAt > CONFIRM_SECONDS) then
            armedAt = Now()
            button:SetText(L["ClickToConfirm"])
            return
        end
        Refresh()
        row.onClick()
    end, owner)
    return { control = root, Refresh = Refresh }
end

-- Text box + button: row.onSubmit(text) returns true to clear the box.
function Rows.builders.input(row, width, owner)
    local root = Root(width)
    RowLabel(root, Rows.Caption(row))
    local buttonW = 100
    local box = Turbine.UI.Lotro.TextBox()
    box:SetParent(root)
    box:SetMultiline(false)
    box:SetPosition(Rows.LABEL_W, 2)
    box:SetSize(width - Rows.LABEL_W - buttonW - 8, Rows.HEIGHT - 4)
    local font = A.Theme.Font("body")
    if font ~= nil then box:SetFont(font) end
    local button = Turbine.UI.Lotro.Button()
    button:SetParent(root)
    button:SetPosition(width - buttonW, 2)
    button:SetSize(buttonW, Rows.HEIGHT - 4)
    button:SetText(L[row.button])
    Callbacks.Add(button, "Click", function()
        if row.onSubmit(box:GetText() or "") then
            box:SetText("")
        end
    end, owner)
    return { control = root, Refresh = function() end }
end
