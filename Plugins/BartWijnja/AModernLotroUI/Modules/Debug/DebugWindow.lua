-- Debug log window (/amlu debug): a movable, resizable window showing the last
-- Log.MAX_LINES lines (newest first) in a read-only text box the author can copy from.
--
-- Refreshing is throttled: a new log line only marks the window dirty and turns
-- on updates; the Update handler redraws at most every REFRESH_INTERVAL seconds
-- and then turns updates off again, so an idle window costs nothing per frame.

local A = AModernLotroUI
local L = A.L
local Callbacks = A.Callbacks
local Theme = A.Theme
local Layout = A.Layout

local OWNER = "Debug"
local REFRESH_INTERVAL = 0.25
local MIN_WIDTH, MIN_HEIGHT = 320, 200
-- Turbine.UI.Lotro.Window chrome: approximate insets of its content area.
local INSET_LEFT, INSET_TOP, INSET_RIGHT, INSET_BOTTOM = 20, 40, 20, 20
local BUTTON_HEIGHT, BUTTON_WIDTH, SCROLLBAR_WIDTH = 20, 120, 10

local DebugWindow = { settings = nil, window = nil, dirty = false, lastRefresh = 0 }
A.Modules.Debug = DebugWindow

local function Now()
    return Turbine.Engine.GetGameTime()
end

-- Calls control:method(...) only if the client has that method.
local function Try(control, method, ...)
    local fn = control[method]
    if fn ~= nil then
        return fn(control, ...)
    end
end

function DebugWindow:Layout()
    local w = self.window
    if w == nil then return end
    local width, height = w:GetWidth(), w:GetHeight()
    local gap = Theme.Space(2)
    local innerW = width - INSET_LEFT - INSET_RIGHT
    local buttonsTop = height - INSET_BOTTOM - BUTTON_HEIGHT
    local hintTop = buttonsTop - gap - 16
    local boxH = hintTop - gap - INSET_TOP

    self.box:SetPosition(INSET_LEFT, INSET_TOP)
    self.box:SetSize(innerW - SCROLLBAR_WIDTH - Theme.Space(1), math.max(boxH, 20))
    if self.scrollbar ~= nil then
        self.scrollbar:SetPosition(INSET_LEFT + innerW - SCROLLBAR_WIDTH, INSET_TOP)
        self.scrollbar:SetSize(SCROLLBAR_WIDTH, math.max(boxH, 20))
    end
    self.hint:SetPosition(INSET_LEFT, hintTop)
    self.hint:SetSize(innerW, 16)
    self.clearButton:SetPosition(INSET_LEFT, buttonsTop)
    self.saveButton:SetPosition(math.floor((width - BUTTON_WIDTH) / 2), buttonsTop)
    self.closeButton:SetPosition(width - INSET_RIGHT - BUTTON_WIDTH, buttonsTop)
end

function DebugWindow:Refresh()
    if self.window == nil then return end
    -- Newest line first. A scroll bar bound to a TextBox can't be read or moved
    -- from Lua ("Invalid operation while the scroll bar is bound"), so we can't
    -- auto-scroll to the bottom; putting the newest lines on top keeps fresh
    -- errors visible without scrolling.
    local lines = A.Log.GetLines()
    local reversed = {}
    for i = #lines, 1, -1 do
        reversed[#reversed + 1] = lines[i]
    end
    self.box:SetText(table.concat(reversed, "\n"))
    self.dirty = false
    self.lastRefresh = Now()
end

function DebugWindow:MarkDirty()
    self.dirty = true
    if self.window ~= nil and self.window:IsVisible() then
        self.window:SetWantsUpdates(true)
    end
end

function DebugWindow:SavePosition()
    if self.window ~= nil and self.settings ~= nil then
        Layout.Store(self.window, self.settings)
    end
end

local function MakeButton(parent, text, onClick)
    local b = Turbine.UI.Lotro.Button()
    b:SetParent(parent)
    b:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    b:SetText(text)
    Callbacks.Add(b, "Click", onClick, OWNER)
    return b
end

function DebugWindow:Create()
    local w = Turbine.UI.Lotro.Window()
    self.window = w
    w:SetText(L["DebugTitle"])
    w:SetResizable(true)
    Try(w, "SetMinimumSize", MIN_WIDTH, MIN_HEIGHT)
    w:SetSize(MIN_WIDTH, MIN_HEIGHT)

    local box = Turbine.UI.TextBox()
    box:SetParent(w)
    box:SetMultiline(true)
    -- Not read-only: in-game, selecting and copying from a read-only box did
    -- not work. Anything typed here is simply replaced on the next refresh.
    Try(box, "SetReadOnly", false)
    if Theme.Font("mono") ~= nil then box:SetFont(Theme.Font("mono")) end
    box:SetForeColor(Theme.Color("text"))
    box:SetBackColor(Theme.Color("background"))
    self.box = box

    if Turbine.UI.Lotro.ScrollBar ~= nil and box.SetVerticalScrollBar ~= nil then
        local sb = Turbine.UI.Lotro.ScrollBar()
        sb:SetOrientation(Turbine.UI.Orientation.Vertical)
        sb:SetParent(w)
        box:SetVerticalScrollBar(sb)
        self.scrollbar = sb
    end

    local hint = Turbine.UI.Label()
    hint:SetParent(w)
    if Theme.Font("small") ~= nil then hint:SetFont(Theme.Font("small")) end
    hint:SetForeColor(Theme.Color("textDim"))
    hint:SetText(L["DebugCopyHint"])
    self.hint = hint

    self.clearButton = MakeButton(w, L["DebugClear"], function() A.Log.Clear() end)
    self.saveButton = MakeButton(w, L["DebugSave"], function()
        if A.Log.SaveToFile() then A.Print(L["LogSaved"]) end
    end)
    self.closeButton = MakeButton(w, L["DebugClose"], function() DebugWindow:SetVisible(false) end)

    Callbacks.Add(w, "SizeChanged", function() DebugWindow:Layout() end, OWNER)
    Callbacks.Add(w, "PositionChanged", function() DebugWindow:SavePosition() end, OWNER)
    Callbacks.Add(w, "SizeChanged", function() DebugWindow:SavePosition() end, OWNER)
    Callbacks.Add(w, "VisibleChanged", function()
        if DebugWindow.settings ~= nil then
            DebugWindow.settings.visible = w:IsVisible()
        end
        if w:IsVisible() and DebugWindow.dirty then
            w:SetWantsUpdates(true)
        end
    end, OWNER)
    Callbacks.Add(w, "Update", function()
        if not DebugWindow.dirty then
            w:SetWantsUpdates(false)
        elseif Now() - DebugWindow.lastRefresh >= REFRESH_INTERVAL then
            DebugWindow:Refresh()
            w:SetWantsUpdates(false)
        end
    end, OWNER)

    -- Escape closes the window, like the game's own windows.
    -- The documented member is EscapeKey (145); Escape is kept as a fallback.
    local actions = Turbine.UI.Lotro.Action
    local escape = actions ~= nil and (actions.EscapeKey or actions.Escape) or nil
    if escape ~= nil then
        w:SetWantsKeyEvents(true)
        Callbacks.Add(w, "KeyDown", function(_, args)
            if args ~= nil and args.Action == escape then
                DebugWindow:SetVisible(false)
            end
        end, OWNER)
    end

    self.logListener = function() DebugWindow:MarkDirty() end
    A.Log.AddListener(self.logListener)
end

-- Module contract ----------------------------------------------------------

function DebugWindow:ApplySettings(settings)
    self.settings = settings
    if self.window ~= nil and settings ~= nil then
        Layout.Apply(self.window, settings)
        self:Layout()
    end
end

function DebugWindow:Enable()
    if self.window == nil then
        self:Create()
        self:ApplySettings(self.settings)
    end
    self:SetVisible(self.settings ~= nil and self.settings.visible == true)
end

function DebugWindow:Disable()
    if self.window ~= nil then
        self.window:SetVisible(false)
        self.window:SetWantsUpdates(false)
    end
end

function DebugWindow:Destroy()
    self:SavePosition()
    Callbacks.RemoveAll(OWNER)
    if self.logListener ~= nil then
        A.Log.RemoveListener(self.logListener)
        self.logListener = nil
    end
    if self.window ~= nil then
        self.window:SetWantsUpdates(false)
        self.window:SetVisible(false)
        self.window = nil
    end
end

-- Public helpers -------------------------------------------------------------

function DebugWindow:SetVisible(visible)
    if self.window == nil then
        self:Create()
        self:ApplySettings(self.settings)
    end
    if visible then
        self:Refresh()
    end
    self.window:SetVisible(visible)
    if visible then
        self.window:Activate()
    end
    if self.settings ~= nil then
        self.settings.visible = visible
    end
end

function DebugWindow:Toggle()
    self:SetVisible(not (self.window ~= nil and self.window:IsVisible()))
end
