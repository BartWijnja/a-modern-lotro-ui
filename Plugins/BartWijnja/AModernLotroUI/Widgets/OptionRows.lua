-- Option rows for the options window: header, toggle, choice, range and text.
-- (Colour, button and input rows are in OptionRowsExtra.lua.)
-- Each builder returns { control = <root control>, Refresh = fn }. Refresh
-- pulls the current value from A.Options, so rows stay right after a profile
-- switch. A `refreshing` flag stops Refresh from writing the value back.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Options = A.Options

local Rows = {
    HEIGHT = 24,
    LABEL_W = 180,
    builders = {},
}
Widgets.OptionRows = Rows

local function Root(width, height)
    local c = Turbine.UI.Control()
    c:SetSize(width, height or Rows.HEIGHT)
    c:SetMouseVisible(true)
    return c
end

local function RowLabel(parent, text)
    local l = Widgets.Label(parent, "body", "text", "MiddleLeft")
    l:SetPosition(0, 0)
    l:SetSize(Rows.LABEL_W - 8, Rows.HEIGHT)
    l:SetText(text)
    return l
end

-- Shown value of a choice: its locale key, or the raw value for literal lists.
local function ChoiceText(row, value)
    local values = type(row.values) == "function" and row.values() or row.values
    for i, v in ipairs(values) do
        if v == value then
            local key = row.labels ~= nil and row.labels[i] or nil
            return key ~= nil and L[key] or tostring(v)
        end
    end
    return value ~= nil and tostring(value) or "-"
end
Rows.ChoiceText = ChoiceText

function Rows.builders.header(row, width)
    local root = Root(width, 32)
    local label = Widgets.Label(root, "title", "accent", "BottomLeft")
    label:SetPosition(0, 0)
    label:SetSize(width, 26)
    label:SetText(L[row.label])
    local line = Widgets.Box(root, "border", 0.6)
    line:SetPosition(0, 28)
    line:SetSize(width, 1)
    return { control = root, Refresh = function() end }
end

function Rows.builders.text(row, width)
    local height = row.height or Rows.HEIGHT
    local root = Root(width, height)
    local label = Widgets.Label(root, "body", row.color or "textDim", "TopLeft")
    label:SetMultiline(true)
    label:SetPosition(0, 2)
    label:SetSize(width, height - 2)
    local function Refresh()
        label:SetText(type(row.text) == "function" and row.text() or L[row.label])
    end
    return { control = root, Refresh = Refresh }
end

function Rows.builders.toggle(row, width, owner)
    local root = Root(width)
    local box = Turbine.UI.Lotro.CheckBox()
    box:SetParent(root)
    box:SetPosition(0, 2)
    box:SetSize(width, Rows.HEIGHT - 4)
    box:SetText(" " .. L[row.label])
    local state = { refreshing = false }
    Callbacks.Add(box, "CheckedChanged", function()
        if not state.refreshing then
            Options.Set(row, box:IsChecked())
        end
    end, owner)
    local function Refresh()
        state.refreshing = true
        box:SetChecked(Options.Get(row) == true)
        state.refreshing = false
    end
    return { control = root, Refresh = Refresh }
end

-- A button showing the current value. Clicking opens a context menu of the
-- choices; if this client has no ContextMenu, it cycles to the next value.
function Rows.builders.choice(row, width, owner)
    local root = Root(width)
    RowLabel(root, L[row.label])
    local button = Turbine.UI.Lotro.Button()
    button:SetParent(root)
    button:SetPosition(Rows.LABEL_W, 2)
    button:SetSize(math.min(200, width - Rows.LABEL_W), Rows.HEIGHT - 4)

    local function Refresh()
        button:SetText(ChoiceText(row, Options.Get(row)))
    end
    local function Choose(value)
        Options.Set(row, value)
        Refresh()
    end
    Callbacks.Add(button, "Click", function()
        local values = type(row.values) == "function" and row.values() or row.values
        if #values == 0 then return end
        local current = Options.Get(row)
        if Turbine.UI.ContextMenu ~= nil and Turbine.UI.MenuItem ~= nil then
            local menu = Turbine.UI.ContextMenu()
            local items = menu:GetItems()
            for _, v in ipairs(values) do
                local item = Turbine.UI.MenuItem(ChoiceText(row, v), v == current, true)
                item.Click = function() Choose(v) end
                items:Add(item)
            end
            menu:ShowMenu()
        else
            local nextIndex = 1
            for i, v in ipairs(values) do
                if v == current then nextIndex = i % #values + 1 end
            end
            Choose(values[nextIndex])
        end
    end, owner)
    return { control = root, Refresh = Refresh }
end

-- A horizontal scroll bar used as a slider, with the value shown on the right.
function Rows.builders.range(row, width, owner)
    local root = Root(width)
    RowLabel(root, L[row.label])
    local valueW = 56
    local bar = Turbine.UI.Lotro.ScrollBar()
    bar:SetParent(root)
    bar:SetOrientation(Turbine.UI.Orientation.Horizontal)
    bar:SetPosition(Rows.LABEL_W, 6)
    bar:SetSize(width - Rows.LABEL_W - valueW - 8, 12)
    bar:SetMinimum(0)
    bar:SetMaximum(Options.RangeSteps(row))
    local value = Widgets.Label(root, "numberSmall", "text", "MiddleRight")
    value:SetPosition(width - valueW, 0)
    value:SetSize(valueW, Rows.HEIGHT)

    local state = { refreshing = false }
    local function Show(v)
        value:SetText(row.format ~= nil and row.format(v) or A.Format.Decimal(v, row.decimals or 0))
    end
    Callbacks.Add(bar, "ValueChanged", function()
        if state.refreshing then return end
        local v = Options.StepToRange(row, bar:GetValue())
        Show(v)
        Options.Set(row, v)
    end, owner)
    local function Refresh()
        local v = Options.Get(row) or row.min
        state.refreshing = true
        bar:SetValue(Options.RangeToStep(row, v))
        state.refreshing = false
        Show(v)
    end
    return { control = root, Refresh = Refresh }
end

function Rows.Build(row, width, owner)
    local builder = Rows.builders[row.type]
    if builder == nil then
        A.Log.Warn("Options", "unknown row type " .. tostring(row.type))
        return nil
    end
    return builder(row, width, owner)
end
