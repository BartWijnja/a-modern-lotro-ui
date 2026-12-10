-- Options tab "Bags": the bag window's layout, replacing the game's bags,
-- and which wallet currencies to show (a tick list of your wallet).

local A = AModernLotroUI
local Options = A.Options

local function Percent(v) return A.Format.Decimal(v * 100, 0) .. "%" end
local function Times(v) return A.Format.Decimal(v, 2) .. "x" end

local function Row(def)
    def.scope, def.module = "module", "Bags"
    return def
end

local function Rows()
    local s = A.Settings.Get().modules.Bags
    s.wallet = s.wallet or {}
    local rows = {
        { type = "header", label = "OptBags" },
        { type = "button", label = "OptOpenBags", onClick = function() A.Modules.Bags:SetOpen(true) end },
        Row({ type = "toggle", label = "OptReplaceBags", key = "replaceDefault" }),
        { type = "text", label = "OptReplaceBagsHelp", height = 36 },
        Row({ type = "range", label = "OptColumns", key = "columns", min = 4, max = 20, step = 1 }),
        Row({ type = "range", label = "OptSlotSize", key = "slotSize", min = 28, max = 56, step = 2 }),
        Row({ type = "choice", label = "OptSort", key = "sort", values = { "none", "quality", "name" },
             labels = { "Sort_none", "Sort_quality", "Sort_name" } }),
        Row({ type = "range", label = "OptScale", key = "scale", min = 0.5, max = 2, step = 0.05, format = Times }),
        Row({ type = "range", label = "OptOpacity", key = "opacity", min = 0.2, max = 1, step = 0.05,
              format = Percent }),
        { type = "header", label = "WalletTitle" },
        { type = "text", label = "OptWalletHelp", height = 24 },
    }
    local items = A.WalletView.Items()
    if #items == 0 then rows[#rows + 1] = { type = "text", label = "OptNoWallet" } end
    for _, w in ipairs(items) do
        rows[#rows + 1] = { type = "toggle", caption = w.name, module = "Bags",
            get = function() return s.wallet[w.name] == true end,
            set = function(v) s.wallet[w.name] = v or nil end }
    end
    return rows
end

Options.AddTab("bags", "TabBags", Rows, 38)
