-- Our own dropdown list for choice rows. The game's ContextMenu opened in-game
-- but clicking an item did nothing, so this uses only controls already proven
-- to work: a top-level Window with Labels and MouseClick.
--
-- One popup is reused. It opens below the clicked button and closes on a
-- choice, on Escape, when its window loses focus, or when opened again.

local A = AModernLotroUI
local Widgets = A.Widgets
local Theme = A.Theme
local Callbacks = A.Callbacks

local OWNER = "Dropdown"
local ITEM_H = 22
local PAD = 2

local Dropdown = {}
Widgets.Dropdown = Dropdown

local function ScreenPosition(control)
    -- PointToScreen is in the reference but unverified; fall back to the mouse.
    if control.PointToScreen ~= nil then
        local ok, x, y = pcall(control.PointToScreen, control, 0, control:GetHeight())
        if ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
    end
    local display = Turbine.UI.Display
    return display.GetMouseX() - 10, display.GetMouseY() + 8
end

function Dropdown.Close()
    local d = Dropdown.current
    if d == nil then return end
    Dropdown.current = nil
    Callbacks.RemoveAll(OWNER)
    d.window:SetWantsKeyEvents(false)
    d.window:SetVisible(false)
end

local function AddItem(d, index, text, selected, width, onPick)
    local row = Widgets.Box(d.content, selected and "panel" or nil)
    row:SetMouseVisible(true)
    row:SetPosition(0, (index - 1) * ITEM_H)
    row:SetSize(width, ITEM_H)
    local label = Widgets.Label(row, "body", selected and "accent" or "text", "MiddleLeft")
    label:SetPosition(8, 0)
    label:SetSize(width - 16, ITEM_H)
    label:SetText(text)
    -- Hover highlight, so the item under the mouse is obvious.
    Callbacks.Add(row, "MouseEnter", function() row:SetBackColor(Theme.Color("accent", 0.25)) end, OWNER)
    Callbacks.Add(row, "MouseLeave", function()
        row:SetBackColor(selected and Theme.Color("panel") or Theme.Color("background", 0))
    end, OWNER)
    Callbacks.Add(row, "MouseClick", onPick, OWNER)
end

-- anchor: the clicked control; items: { { text = ..., value = ... }, ... }
function Dropdown.Open(anchor, items, current, onSelect, width)
    Dropdown.Close()
    width = math.max(width or anchor:GetWidth(), 120)
    local w = Turbine.UI.Window()
    w:SetBackColor(Theme.Color("border"))
    local height = #items * ITEM_H + 2 * PAD
    w:SetSize(width + 2 * PAD, height)
    local x, y = ScreenPosition(anchor)
    local sw, sh = A.Layout.GetScreenSize()
    if y + height > sh then y = math.max(0, y - height - anchor:GetHeight()) end
    w:SetPosition(math.min(math.max(0, x), sw - width - 2 * PAD), y)
    Widgets.Try(w, "SetZOrder", 1000)

    local d = { window = w }
    d.content = Widgets.Box(w, "background")
    d.content:SetMouseVisible(true)
    d.content:SetPosition(PAD, PAD)
    d.content:SetSize(width, height - 2 * PAD)
    for i, item in ipairs(items) do
        AddItem(d, i, item.text, item.value == current, width, function()
            Dropdown.Close()
            onSelect(item.value)
        end)
    end

    local actions = Turbine.UI.Lotro.Action
    local escape = actions ~= nil and (actions.EscapeKey or actions.Escape) or nil
    if escape ~= nil then
        w:SetWantsKeyEvents(true)
        Callbacks.Add(w, "KeyDown", function(_, args)
            if args ~= nil and args.Action == escape then Dropdown.Close() end
        end, OWNER)
    end
    -- Clicking anywhere else deactivates the popup window: close it then. The
    -- first moments are ignored, in case the opening click hands focus back to
    -- the options window right after we activate the popup.
    local openedAt = Turbine.Engine.GetGameTime()
    Callbacks.Add(w, "Deactivated", function()
        if Turbine.Engine.GetGameTime() - openedAt > 0.3 then Dropdown.Close() end
    end, OWNER)

    Dropdown.current = d
    w:SetVisible(true)
    w:Activate()
end

function Dropdown.IsOpen()
    return Dropdown.current ~= nil
end
