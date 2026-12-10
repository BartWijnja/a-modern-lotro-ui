-- Wallet section of the bag window: the currencies the player picked
-- (Options > Bags), with their small icon and quantity, in two columns.
-- API: LocalPlayer:GetWallet() -> GetSize(), GetItem(i) -> WalletItem
-- (GetName, GetQuantity, GetMaxQuantity, GetSmallImage). No change events are
-- listed, so the bag window refreshes this while it is open.

local A = AModernLotroUI
local L = A.L
local Widgets = A.Widgets
local Call = A.SafeCall

local ROW_H = 20
local ICON = 16

local WalletView = {}
WalletView.__index = WalletView
A.WalletView = WalletView

-- All wallet items, sorted by name: { name, item }.
function WalletView.Items()
    local wallet = Call(Turbine.Gameplay.LocalPlayer.GetInstance(), "GetWallet")
    local out = {}
    for i = 1, Call(wallet, "GetSize") or 0 do
        local item = Call(wallet, "GetItem", i)
        local name = Call(item, "GetName")
        if name ~= nil then out[#out + 1] = { name = name, item = item } end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

function WalletView.New(parent)
    local self = setmetatable({ rows = {} }, WalletView)
    self.parent = parent
    self.header = Widgets.Label(parent, "title", "accent", "BottomLeft")
    self.header:SetText(L["WalletTitle"])
    self.hint = Widgets.Label(parent, "small", "textDim", "MiddleLeft")
    self.hint:SetText(L["WalletHint"])
    return self
end

-- Lays out at (x, y) with the given width; returns the height used.
function WalletView:Refresh(x, y, width, picked)
    local shown = {}
    for _, w in ipairs(WalletView.Items()) do
        if picked[w.name] then shown[#shown + 1] = w end
    end
    self.header:SetPosition(x, y)
    self.header:SetSize(width, 22)
    local top = y + 24
    self.hint:SetVisible(#shown == 0)
    if #shown == 0 then
        self.hint:SetPosition(x, top)
        self.hint:SetSize(width, ROW_H)
    end
    local colW = math.floor(width / 2)
    for i = 1, math.max(#shown, #self.rows) do
        local row = self.rows[i]
        local w = shown[i]
        if w ~= nil and row == nil then
            row = { icon = Widgets.Box(self.parent, nil),
                    name = Widgets.Label(self.parent, "small", "text", "MiddleLeft"),
                    qty = Widgets.Label(self.parent, "numberSmall", "accent", "MiddleRight") }
            self.rows[i] = row
        end
        if row ~= nil then
            local visible = w ~= nil
            row.icon:SetVisible(visible)
            row.name:SetVisible(visible)
            row.qty:SetVisible(visible)
            if visible then
                local cx = x + ((i - 1) % 2) * colW
                local cy = top + math.floor((i - 1) / 2) * ROW_H
                row.icon:SetPosition(cx, cy + 2)
                row.icon:SetSize(ICON, ICON)
                local image = Call(w.item, "GetSmallImage")
                if image ~= nil and image ~= row.image then
                    row.image = image
                    Widgets.Try(row.icon, "SetBackground", image)
                end
                row.name:SetPosition(cx + ICON + 4, cy)
                row.name:SetSize(colW - ICON - 70, ROW_H)
                row.name:SetText(w.name)
                row.qty:SetPosition(cx + colW - 70, cy)
                row.qty:SetSize(62, ROW_H)
                local qty = Call(w.item, "GetQuantity")
                row.qty:SetText(type(qty) == "number" and A.Format.Short(qty) or "")
            end
        end
    end
    local rowsUsed = math.max(1, math.ceil(#shown / 2))
    return 24 + rowsUsed * ROW_H
end
