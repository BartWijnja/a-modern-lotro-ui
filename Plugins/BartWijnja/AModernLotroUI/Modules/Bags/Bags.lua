-- Combined bag window (/amlu bags): every backpack slot as a real
-- Lotro.ItemControl (tooltip, use, drag), with a quality-coloured rim, a
-- search box (non-matching items dim), a sorted view and a free-slot count,
-- plus the wallet section. Optionally replaces the game's bags: hides them
-- with LotroUI.SetEnabled and opens this window on the "toggle bags" key.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Callbacks = A.Callbacks
local BagLogic = A.BagLogic
local Call = A.SafeCall

local OWNER = "Bags"
local GAP, TOP_H = 2, 26
local REFRESH_INTERVAL = 0.1
local WALLET_INTERVAL = 2
local SORTS = { "none", "quality", "name" }

local Bags = { slots = {} }
A.Modules.Bags = Bags

local function Now()
    return Turbine.Engine.GetGameTime()
end

local function NewSlot(self, parent)
    local slot = { border = Widgets.Box(parent, "barBorder") }
    slot.bg = Widgets.Box(slot.border, "track")
    local ok, control = pcall(Turbine.UI.Lotro.ItemControl)
    if ok and control ~= nil then
        control:SetParent(slot.border)
        slot.control = control
    end
    -- Dropping onto an empty slot (only in game order, where view index = slot).
    slot.bg:SetMouseVisible(true)
    Widgets.Try(slot.bg, "SetAllowDrop", true)
    Callbacks.Add(slot.bg, "DragDrop", function(_, args)
        local sc = Call(args ~= nil and args.DragDropInfo or nil, "GetShortcut")
        if sc ~= nil and slot.index ~= nil and self.settings.sort == "none" then
            pcall(self.backpack.PerformShortcutDrop, self.backpack, slot.index, sc)
        end
    end, OWNER)
    return slot
end

function Bags:BuildTopBar(content)
    local search = Turbine.UI.Lotro.TextBox()
    search:SetParent(content)
    search:SetMultiline(false)
    local font = A.Theme.Font("body")
    if font ~= nil then search:SetFont(font) end
    Callbacks.Add(search, "TextChanged", function()
        self.query = search:GetText()
        self:MarkDirty()
    end, OWNER)
    self.search = search
    self.sortButton = Turbine.UI.Lotro.Button()
    self.sortButton:SetParent(content)
    Callbacks.Add(self.sortButton, "Click", function()
        local items = {}
        for _, v in ipairs(SORTS) do items[#items + 1] = { text = L["Sort_" .. v], value = v } end
        Widgets.Dropdown.Open(self.sortButton, items, self.settings.sort, function(v)
            self.settings.sort = v
            self:Refresh()
        end)
    end, OWNER)
    self.free = Widgets.Label(content, "numberSmall", "textDim", "MiddleRight")
    self.searchHint = Widgets.Label(content, "small", "textDim", "MiddleLeft")
    self.searchHint:SetText(L["BagSearch"])
end

function Bags:Refresh()
    if self.frame == nil then return end
    self.dirty = false
    local s = self.settings
    local size = Call(self.backpack, "GetSize") or 0
    local items = {}
    for i = 1, size do items[i] = Call(self.backpack, "GetItem", i) end
    local order = BagLogic.Order(items, size, s.sort)
    local cols, slotSize = math.max(1, s.columns), s.slotSize
    local rows = math.max(1, math.ceil(size / cols))
    local gridW = cols * slotSize + (cols - 1) * GAP

    for i = #self.slots + 1, size do self.slots[i] = NewSlot(self, self.frame.content) end
    for v, slot in ipairs(self.slots) do
        local index = order[v]
        local item = index ~= nil and items[index] or nil
        slot.border:SetVisible(v <= size)
        if v <= size then
            local c, r = (v - 1) % cols, math.floor((v - 1) / cols)
            slot.border:SetPosition(GAP + c * (slotSize + GAP), TOP_H + GAP + r * (slotSize + GAP))
            slot.border:SetSize(slotSize, slotSize)
            slot.bg:SetPosition(1, 1)
            slot.bg:SetSize(slotSize - 2, slotSize - 2)
            slot.index = index
            if slot.control ~= nil then
                slot.control:SetPosition(2, 2)
                slot.control:SetSize(slotSize - 4, slotSize - 4)
                slot.control:SetVisible(item ~= nil)
                if item ~= slot.item then pcall(slot.control.SetItem, slot.control, item) end
            end
            slot.item = item
            local q = item ~= nil and BagLogic.Quality(item) or nil
            -- Empty and plain slots get a bronze rim so the grid stays readable.
            slot.border:SetBackColor(A.Theme.Color(q and q.color or "pipBorder"))
            -- Search: matching items stay bright, the rest dim.
            Widgets.Try(slot.border, "SetOpacity", BagLogic.Matches(item, self.query) and 1 or 0.25)
        end
    end

    -- Top bar: search box, sort button, free slots.
    self.search:SetPosition(GAP, 2)
    self.search:SetSize(math.min(200, gridW - 220), TOP_H - 4)
    self.searchHint:SetPosition(GAP + 4, 2)
    self.searchHint:SetSize(160, TOP_H - 4)
    self.searchHint:SetVisible((self.query or "") == "")
    self.sortButton:SetPosition(GAP + math.min(200, gridW - 220) + 6, 2)
    self.sortButton:SetSize(110, TOP_H - 4)
    self.sortButton:SetText(L["Sort_" .. (s.sort or "none")])
    self.free:SetPosition(gridW - 100, 2)
    self.free:SetSize(100, TOP_H - 4)
    self.free:SetText(L.Format("BagFree", BagLogic.FreeSlots(items, size), size))

    local gridBottom = TOP_H + GAP + rows * (slotSize + GAP)
    local walletH = self.wallet:Refresh(GAP, gridBottom + 4, gridW, s.wallet or {})
    local T = A.Theme.TRIM
    s.width = gridW + 2 * GAP + 2 * T
    s.height = gridBottom + 4 + walletH + GAP + 2 * T
    self.frame:ApplySettings(s)
    self.lastWallet = Now()
end

-- Backpack events can come in bursts (e.g. looting): refresh once per tick.
function Bags:MarkDirty()
    self.dirty = true
    if self.frame ~= nil and self.open then self.frame:SetWantsUpdates(true) end
end

function Bags:OnUpdate()
    local now = Now()
    if self.dirty and now - (self.lastRefresh or 0) >= REFRESH_INTERVAL then
        self.lastRefresh = now
        self:Refresh()
    elseif self.open and now - (self.lastWallet or 0) >= WALLET_INTERVAL then
        self:Refresh()
    end
    self.frame:SetWantsUpdates(self.open)
end

function Bags:SetOpen(open)
    if self.frame == nil then return end
    self.open = open
    if open then self:Refresh() end
    self.frame:SetShown(open)
    self.frame:SetWantsUpdates(open)
end

function Bags:Toggle()
    self:SetOpen(not self.open)
end

-- Hides or restores the game's own bag windows (Backpack1..6).
function Bags:ReplaceDefault(replace)
    local LotroUI, Element = Turbine.UI.Lotro.LotroUI, Turbine.UI.Lotro.LotroUIElement
    if LotroUI == nil or Element == nil or LotroUI.SetEnabled == nil then return end
    for i = 1, 6 do
        local element = Element["Backpack" .. i]
        if element ~= nil then pcall(LotroUI.SetEnabled, element, not replace) end
    end
    self.replacing = replace
end

-- Module contract ----------------------------------------------------------

function Bags:ApplySettings(settings)
    self.settings = settings
    if self.frame == nil or settings == nil then return end
    if (settings.replaceDefault == true) ~= (self.replacing == true) then
        self:ReplaceDefault(settings.replaceDefault == true)
    end
    self:Refresh()
end

function Bags:Enable()
    if self.frame ~= nil then return end
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    self.backpack = Call(player, "GetBackpack")
    self.frame = Widgets.Frame(OWNER, L["BagsName"], { interactive = true })
    self.slots = {}
    self:BuildTopBar(self.frame.content)
    self.wallet = A.WalletView.New(self.frame.content)
    if self.backpack ~= nil then
        for _, event in ipairs({ "ItemAdded", "ItemRemoved", "ItemMoved", "SizeChanged" }) do
            Callbacks.Add(self.backpack, event, function() self:MarkDirty() end, OWNER)
        end
    end
    Callbacks.Add(self.frame.window, "Update", function() self:OnUpdate() end, OWNER)
    -- The "toggle bags" key opens this window when it replaces the game's bags.
    local actions = Turbine.UI.Lotro.Action
    if actions ~= nil and actions.ToggleBags ~= nil then
        self.frame.window:SetWantsKeyEvents(true)
        Callbacks.Add(self.frame.window, "KeyDown", function(_, args)
            if args == nil then return end
            if args.Action == actions.ToggleBags and self.settings.replaceDefault then self:Toggle()
            elseif args.Action == actions.EscapeKey and self.open then self:SetOpen(false) end
        end, OWNER)
    end
    self.open = false
    self:ApplySettings(self.settings)
    self.frame:SetShown(false)
end

function Bags:Disable()
    if self.replacing then self:ReplaceDefault(false) end
    if self.frame ~= nil then
        self.frame.window:SetWantsKeyEvents(false)
        self.frame:Destroy()
        self.frame = nil
    end
    self.slots = {}
    self.open = false
end

function Bags:Destroy()
    self:Disable()
end
