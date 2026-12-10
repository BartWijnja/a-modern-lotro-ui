-- Pure bag logic (no UI): search matching, quality colours and the sorted
-- *view*. Sorting never moves items: the game's own slot order stays as it
-- is (Backpack:PerformItemDrop exists, but moving many items from a plugin is
-- risky, so it isn't used).

local A = AModernLotroUI
local Call = A.SafeCall

local BagLogic = {}
A.BagLogic = BagLogic

-- ItemQuality enum name -> theme colour key, and a rank for sorting.
BagLogic.QUALITY = {
    Legendary = { color = "qualityLegendary", rank = 5 },
    Incomparable = { color = "qualityIncomparable", rank = 4 },
    Rare = { color = "qualityRare", rank = 3 },
    Uncommon = { color = "qualityUncommon", rank = 2 },
    Common = { color = "qualityCommon", rank = 1 },
}

function BagLogic.QualityName(item)
    local info = Call(item, "GetItemInfo")
    local value = Call(info, "GetQuality")
    local enum = Turbine.Gameplay ~= nil and Turbine.Gameplay.ItemQuality or nil
    if value == nil or enum == nil then return nil end
    for name, v in pairs(enum) do
        if v == value then return name end
    end
    return nil
end

function BagLogic.Quality(item)
    return BagLogic.QUALITY[BagLogic.QualityName(item) or ""]
end

function BagLogic.Name(item)
    return Call(item, "GetName") or Call(Call(item, "GetItemInfo"), "GetName") or ""
end

-- Case-insensitive substring search on the (localized) item name. Lua's
-- lower() only folds ASCII letters, which covers most names.
function BagLogic.Matches(item, query)
    if query == nil or query == "" then return true end
    if item == nil then return false end
    return BagLogic.Name(item):lower():find(query:lower(), 1, true) ~= nil
end

-- Returns the order in which to show the slots: a list of backpack indices.
-- mode: "none" (game order), "quality" (best first) or "name". Empty slots
-- go last in sorted views.
function BagLogic.Order(items, size, mode)
    local order = {}
    for i = 1, size do order[i] = i end
    if mode ~= "quality" and mode ~= "name" then return order end
    local function Key(i)
        local item = items[i]
        if item == nil then return nil end
        local q = BagLogic.Quality(item)
        return { rank = q and q.rank or 0, name = BagLogic.Name(item):lower() }
    end
    local keys = {}
    for i = 1, size do keys[i] = Key(i) end
    table.sort(order, function(a, b)
        local ka, kb = keys[a], keys[b]
        if ka == nil or kb == nil then
            if ka == nil and kb == nil then return a < b end
            return kb == nil
        end
        if mode == "quality" and ka.rank ~= kb.rank then return ka.rank > kb.rank end
        if ka.name ~= kb.name then return ka.name < kb.name end
        return a < b
    end)
    return order
end

function BagLogic.FreeSlots(items, size)
    local free = 0
    for i = 1, size do
        if items[i] == nil then free = free + 1 end
    end
    return free
end
