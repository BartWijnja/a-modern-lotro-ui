-- Phase 7: hiding the game's own vitals/target/fellowship windows.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function Setup()
    local state = Fake.Install({ attrs = { GetFervor = function() return 0 end, GetStance = function() return 0 end } })
    state.ui = {}
    Turbine.UI.Lotro.LotroUI = { SetEnabled = function(e, on) state.ui[e] = on end }
    Turbine.UI.Lotro.LotroUIElement = { Vitals = "V", Target = "T", Party = "P",
        Backpack1 = 1, Backpack2 = 2, Backpack3 = 3, Backpack4 = 4, Backpack5 = 5, Backpack6 = 6 }
    return state
end

local function SetOption(A, key, value)
    for _, row in ipairs(A.Options.GetTab("general").rows) do
        if row.key == key then A.Options.Set(row, value) end
    end
end

function tests.nothing_hidden_by_default(T)
    local state = Setup()
    Fake.LoadPlugin()
    T.eq(next(state.ui), nil, "no game windows touched")
end

function tests.hide_and_restore(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    SetOption(A, "hideVitals", true)
    SetOption(A, "hideTarget", true)
    T.eq(state.ui.V, false)
    T.eq(state.ui.T, false)
    T.eq(state.ui.P, nil, "fellowship untouched")
    SetOption(A, "hideTarget", false)
    T.eq(state.ui.T, true, "target window back")
    Fake.Fire(plugin, "Unload")
    T.eq(state.ui.V, true, "vitals restored on unload")
end

function tests.missing_api_is_harmless(T)
    Setup()
    Turbine.UI.Lotro.LotroUI = nil
    local A = Fake.LoadPlugin()
    SetOption(A, "hideParty", true)
    T.eq(#Fake.ErrorLines(A), 0)
end

function tests.skin_definition_is_well_formed(T)
    local f = io.open("ui/skins/AModernLotroUI/SkinDefinition.xml", "r")
    T.ok(f ~= nil, "SkinDefinition.xml exists")
    local xml = f:read("*a")
    f:close()
    T.ok(xml:find("<opt>", 1, true) and xml:find("</opt>", 1, true), "root element")
    local _, names = xml:gsub("<SkinName ", "")
    T.eq(names, 1, "exactly one SkinName")
    local mappings = 0
    for id, file in xml:gmatch('<Mapping ArtAssetID="([^"]+)" FileName="([^"]+)"></Mapping>') do
        mappings = mappings + 1
        T.eq(file, id .. ".tga")
    end
    T.ok(mappings >= 20, "mappings: " .. mappings)
end

return tests
