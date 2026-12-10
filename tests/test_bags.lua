-- Phase 6: bag logic, the bag window, wallet and replacing the game's bags.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local Q = { Common = 1, Uncommon = 2, Rare = 3, Incomparable = 4, Legendary = 5 }

local function Item(name, quality)
    return { GetName = function() return name end,
             GetItemInfo = function() return { GetQuality = function() return Q[quality] end } end }
end

local function Setup(items, size)
    local state = Fake.Install({ attrs = { GetFervor = function() return 0 end, GetStance = function() return 0 end } })
    local bp = { items = items, size = size }
    bp.GetSize = function(self) return self.size end
    bp.GetItem = function(self, i) return self.items[i] end
    state.player.GetBackpack = function() return bp end
    local wallet = { list = {
        { GetName = function() return "Marks" end, GetQuantity = function() return 12345 end },
        { GetName = function() return "Shards" end, GetQuantity = function() return 7 end },
    } }
    wallet.GetSize = function(self) return #self.list end
    wallet.GetItem = function(self, i) return self.list[i] end
    state.player.GetWallet = function() return wallet end
    state.lotroUI = {}
    Turbine.UI.Lotro.LotroUI = { SetEnabled = function(e, on) state.lotroUI[e] = on end }
    Turbine.UI.Lotro.LotroUIElement = { Backpack1 = 1, Backpack2 = 2, Backpack3 = 3, Backpack4 = 4,
                                        Backpack5 = 5, Backpack6 = 6, Vitals = 7, Target = 8, Party = 9 }
    Turbine.UI.Lotro.Action.ToggleBags = 268435604
    return state, bp
end

function tests.order_matches_and_free(T)
    Setup({}, 0)
    local A = Fake.LoadPlugin()
    local B = A.BagLogic
    local items = { Item("zebra", "Common"), nil, Item("Apple", "Legendary"), Item("pear", "Rare") }
    local o = B.Order(items, 4, "quality")
    T.eq(table.concat(o, ","), "3,4,1,2", "best quality first, empty last")
    o = B.Order(items, 4, "name")
    T.eq(table.concat(o, ","), "3,4,1,2", "apple, pear, zebra, empty")
    T.eq(table.concat(B.Order(items, 4, "none"), ","), "1,2,3,4")
    T.ok(B.Matches(items[3], "APP"), "case-insensitive")
    T.eq(B.Matches(items[1], "app"), false)
    T.eq(B.Matches(nil, "x"), false)
    T.ok(B.Matches(nil, ""), "empty query matches all")
    T.eq(B.FreeSlots(items, 4), 1)
end

function tests.bag_window_opens_and_shows_items(T)
    local state = Setup({ Item("Sword", "Rare"), nil, Item("Bread", "Common") }, 3)
    local A = Fake.LoadPlugin()
    local bags = A.Modules.Bags
    T.eq(bags.frame.window:IsVisible(), false, "closed until opened")
    state.commands["amlu;modernui"]:Execute("amlu", "bags")
    T.eq(bags.frame.window:IsVisible(), true)
    T.eq(bags.free:GetText(), "1 / 3 free")
    T.eq(bags.slots[1].border:GetBackColor(), A.Theme.Color("qualityRare"), "rare rim")
    T.eq(bags.slots[2].control:IsVisible(), false, "empty slot has no item control")
    NoErrors(T, A)
end

function tests.search_dims_non_matching(T)
    local state = Setup({ Item("Sword", "Rare"), Item("Bread", "Common") }, 2)
    local A = Fake.LoadPlugin()
    local bags = A.Modules.Bags
    bags:SetOpen(true)
    bags.search:SetText("bre")
    Fake.Fire(bags.search, "TextChanged")
    state.time = state.time + 0.2
    Fake.Fire(bags.frame.window, "Update")
    T.eq(bags.slots[1].border:GetOpacity(), 0.25, "sword dimmed")
    T.eq(bags.slots[2].border:GetOpacity(), 1, "bread bright")
    NoErrors(T, A)
end

function tests.sorted_view_and_backpack_events(T)
    local state, bp = Setup({ Item("b", "Common"), Item("a", "Legendary") }, 3)
    local A = Fake.LoadPlugin()
    local bags = A.Modules.Bags
    A.Settings.Get().modules.Bags.sort = "quality"
    bags:SetOpen(true)
    T.eq(bags.slots[1].index, 2, "legendary shown first")
    bp.items[3] = Item("c", "Rare")
    Fake.Fire(bp, "ItemAdded")
    state.time = state.time + 0.2
    Fake.Fire(bags.frame.window, "Update")
    T.eq(bags.slots[2].index, 3, "new rare item second")
    T.eq(bags.free:GetText(), "0 / 3 free")
    NoErrors(T, A)
end

function tests.wallet_shows_picked_currencies(T)
    Setup({}, 0)
    local A = Fake.LoadPlugin()
    local bags = A.Modules.Bags
    bags:SetOpen(true)
    T.eq(bags.wallet.hint:IsVisible(), true, "hint when nothing picked")
    for _, row in ipairs(A.Options.GetTab("bags").rows()) do
        if row.caption == "Marks" then A.Options.Set(row, true) end
    end
    T.eq(bags.wallet.hint:IsVisible(), false)
    T.eq(bags.wallet.rows[1].name:GetText(), "Marks")
    T.eq(bags.wallet.rows[1].qty:GetText(), "12.3k")
    NoErrors(T, A)
end

function tests.replace_default_bags_and_restore_on_unload(T)
    local state = Setup({}, 0)
    local A = Fake.LoadPlugin()
    for _, row in ipairs(A.Options.GetTab("bags").rows()) do
        if row.key == "replaceDefault" then A.Options.Set(row, true) end
    end
    for i = 1, 6 do T.eq(state.lotroUI[i], false, "game bag " .. i .. " hidden") end
    Fake.Fire(A.Modules.Bags.frame.window, "KeyDown", { Action = Turbine.UI.Lotro.Action.ToggleBags })
    T.eq(A.Modules.Bags.open, true, "bag key opens our window")
    Fake.Fire(plugin, "Unload")
    for i = 1, 6 do T.eq(state.lotroUI[i], true, "game bag " .. i .. " restored") end
end

return tests
