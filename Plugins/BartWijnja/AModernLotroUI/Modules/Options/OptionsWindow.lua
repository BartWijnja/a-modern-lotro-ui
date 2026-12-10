-- Options window (/amlu options): a LOTRO-skinned window with a row of tabs.
-- Each tab is a scrollable ListBox of option rows built from A.Options.
-- Tabs are built when first shown and refreshed every time they are shown, so
-- they always reflect the active profile.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local Theme = A.Theme
local Layout = A.Layout
local Rows = Widgets.OptionRows

local OWNER = "Options"
local INSET_LEFT, INSET_TOP, INSET_RIGHT, INSET_BOTTOM = 20, 40, 20, 20
local TAB_H, TAB_GAP = 24, 4
local MIN_TAB_W = 96 -- narrower than this and the tabs wrap onto another row
local SCROLLBAR_W = 10
local FLUSH_INTERVAL = 0.25

local OptionsWindow = { settings = nil, window = nil, tabs = {}, current = nil }
A.Modules.Options = OptionsWindow

local function Now()
    return Turbine.Engine.GetGameTime()
end

function OptionsWindow:BuildTabButton(index, tab, x, y, width)
    local box = Widgets.Box(self.window, "panel")
    box:SetMouseVisible(true)
    box:SetPosition(x, y)
    box:SetSize(width, TAB_H)
    local label = Widgets.Label(box, "small", "textDim", "MiddleCenter")
    label:SetSize(width, TAB_H - 2)
    label:SetText(L[tab.label])
    local underline = Widgets.Box(box, "accent")
    underline:SetPosition(0, TAB_H - 2)
    underline:SetSize(width, 2)
    underline:SetVisible(false)
    Callbacks.Add(box, "MouseClick", function() self:ShowTab(index) end, OWNER)
    -- Hover state: unselected tabs brighten under the mouse, so they read as clickable.
    Callbacks.Add(box, "MouseEnter", function()
        if self.current ~= index then Widgets.SetLabelColor(label, "text") end
    end, OWNER)
    Callbacks.Add(box, "MouseLeave", function()
        if self.current ~= index then Widgets.SetLabelColor(label, "textDim") end
    end, OWNER)
    return { box = box, label = label, underline = underline }
end

function OptionsWindow:BuildTabContent(tab)
    local w = self.window
    local top = INSET_TOP + self.tabRows * (TAB_H + TAB_GAP) - TAB_GAP + Theme.Space(2)
    local width = w:GetWidth() - INSET_LEFT - INSET_RIGHT - SCROLLBAR_W - Theme.Space(2)
    local height = w:GetHeight() - top - INSET_BOTTOM

    local list = Turbine.UI.ListBox()
    list:SetParent(w)
    list:SetPosition(INSET_LEFT, top)
    list:SetSize(width, height)
    list:SetMouseVisible(true)
    local sb = Turbine.UI.Lotro.ScrollBar()
    sb:SetOrientation(Turbine.UI.Orientation.Vertical)
    sb:SetParent(w)
    sb:SetPosition(INSET_LEFT + width + Theme.Space(2), top)
    sb:SetSize(SCROLLBAR_W, height)
    Widgets.Try(list, "SetVerticalScrollBar", sb)

    local rows = {}
    local defs = type(tab.rows) == "function" and tab.rows() or tab.rows
    for _, def in ipairs(defs) do
        local row = Rows.Build(def, width, OWNER .. ".tab." .. tab.id)
        if row ~= nil then
            list:AddItem(row.control)
            rows[#rows + 1] = row
        end
    end
    return { list = list, scrollbar = sb, rows = rows }
end

function OptionsWindow:ShowTab(index)
    self.current = index
    for i, tab in ipairs(A.Options.tabs) do
        local button = self.tabButtons[i]
        local selected = i == index
        button.underline:SetVisible(selected)
        Widgets.SetLabelColor(button.label, selected and "accent" or "textDim")
        local content = self.tabs[i]
        if selected and content == nil then
            content = self:BuildTabContent(tab)
            self.tabs[i] = content
        end
        if content ~= nil then
            content.list:SetVisible(selected)
            content.scrollbar:SetVisible(selected)
            if selected then
                for _, row in ipairs(content.rows) do row.Refresh() end
            end
        end
    end
end

-- Profile tab rows depend on the profile list, so that tab is rebuilt on demand.
function OptionsWindow:InvalidateTab(id)
    for i, tab in ipairs(A.Options.tabs) do
        if tab.id == id and self.tabs[i] ~= nil then
            self.tabs[i].list:SetVisible(false)
            self.tabs[i].scrollbar:SetVisible(false)
            Callbacks.RemoveAll(OWNER .. ".tab." .. id)
            self.tabs[i] = nil
        end
    end
    if self.current ~= nil and self.window ~= nil then
        self:ShowTab(self.current)
    end
end

function OptionsWindow:Create()
    local w = Turbine.UI.Lotro.Window()
    self.window = w
    w:SetText(L["OptionsTitle"])
    w:SetSize(self.settings.width, self.settings.height)
    Layout.Apply(w, self.settings)
    self.tabs = {}
    self.tabButtons = {}

    local count = #A.Options.tabs
    local inner = w:GetWidth() - INSET_LEFT - INSET_RIGHT
    local perRow = math.max(1, math.min(count, math.floor((inner + TAB_GAP) / (MIN_TAB_W + TAB_GAP))))
    self.tabRows = math.ceil(count / perRow)
    perRow = math.ceil(count / self.tabRows) -- spread evenly over the rows
    local tabW = math.floor((inner - (perRow - 1) * TAB_GAP) / perRow)
    for i, tab in ipairs(A.Options.tabs) do
        local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
        self.tabButtons[i] = self:BuildTabButton(i, tab, INSET_LEFT + col * (tabW + TAB_GAP),
            INSET_TOP + row * (TAB_H + TAB_GAP), tabW)
    end

    -- Looked up on each move: switching profiles replaces the settings table.
    Callbacks.Add(w, "PositionChanged", function()
        Layout.Store(w, A.Settings.Get().modules.Options)
    end, OWNER)
    -- Batched rebuilds (colour sliders etc.), flushed a few times per second.
    A.Options.onRebuildRequested = function() w:SetWantsUpdates(true) end
    Callbacks.Add(w, "Update", function()
        if Now() - (self.lastFlush or 0) < FLUSH_INTERVAL then return end
        self.lastFlush = Now()
        A.Options.FlushRebuild()
        w:SetWantsUpdates(false)
        if self.relabelPending then
            self.relabelPending = false
            self:Recreate()
        end
    end, OWNER)

    local actions = Turbine.UI.Lotro.Action
    local escape = actions ~= nil and (actions.EscapeKey or actions.Escape) or nil
    if escape ~= nil then
        w:SetWantsKeyEvents(true)
        Callbacks.Add(w, "KeyDown", function(_, args)
            if args ~= nil and args.Action == escape then self:SetVisible(false) end
        end, OWNER)
    end
    self:ShowTab(self.current or 1)
end

-- Language changes need every label redone: rebuild the whole window.
function OptionsWindow:RequestRelabel()
    self.relabelPending = true
    if self.window ~= nil then self.window:SetWantsUpdates(true) end
end

function OptionsWindow:Recreate()
    local visible = self.window ~= nil and self.window:IsVisible()
    self:Destroy()
    if visible then self:SetVisible(true) end
end

-- Module contract (not started by ModuleManager: it opens on demand) -------

function OptionsWindow:ApplySettings(settings)
    self.settings = settings
    if self.window ~= nil and settings ~= nil then
        Layout.Apply(self.window, settings)
    end
end

function OptionsWindow.Enable() end

function OptionsWindow:Disable()
    self:SetVisible(false)
end

function OptionsWindow:Destroy()
    Widgets.Dropdown.Close()
    Callbacks.RemoveAll(OWNER)
    for _, tab in ipairs(A.Options.tabs) do
        Callbacks.RemoveAll(OWNER .. ".tab." .. tab.id)
    end
    A.Options.onRebuildRequested = nil
    if self.window ~= nil then
        self.window:SetWantsUpdates(false)
        self.window:SetVisible(false)
        self.window = nil
    end
    self.tabs = {}
end

function OptionsWindow:SetVisible(visible)
    if visible and self.window == nil then
        local profile = A.Settings.Get()
        self.settings = profile.modules.Options
        self:Create()
    end
    if self.window == nil then return end
    if not visible then Widgets.Dropdown.Close() end
    if visible and self.current ~= nil then
        self:ShowTab(self.current)
    end
    self.window:SetVisible(visible)
    if visible then self.window:Activate() end
end

function OptionsWindow:Toggle()
    self:SetVisible(not (self.window ~= nil and self.window:IsVisible()))
end

function OptionsWindow:OpenTab(id)
    self:SetVisible(true)
    for i, tab in ipairs(A.Options.tabs) do
        if tab.id == id then self:ShowTab(i) end
    end
end
