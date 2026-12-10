-- Offline test runner. From the repository root:  lua5.1 tests/run.lua
-- Loads the real Core files through a stubbed `import`, with minimal Turbine stubs.

local TEST_FILES = {
    "tests/test_serialize.lua",
    "tests/test_settings.lua",
    "tests/test_layout.lua",
    "tests/test_locale.lua",
    "tests/test_callbacks.lua",
    "tests/test_log.lua",
    "tests/test_format.lua",
    "tests/test_smoke.lua",
    "tests/test_options.lua",
    "tests/test_lookfeel.lua",
    "tests/test_group.lua",
    "tests/test_auras.lua",
    "tests/test_actionbars.lua",
    "tests/test_bags.lua",
    "tests/test_defaultui.lua",
}

local CORE = {
    "Core.Class", "Core.Log", "Core.Callbacks", "Core.Serialize", "Core.Locale",
    "Locale.en", "Locale.de", "Locale.fr", "Core.Theme", "Core.Layout", "Core.Settings", "Core.Format", "Core.Probe",
}

-- Turbine stubs ------------------------------------------------------------

local function InstallStubs()
    local chat = {}
    local gameTime = 100
    Turbine = {
        Engine = {
            GetGameTime = function() return gameTime end,
            GetLanguage = function() return Turbine.Language.English end,
        },
        Language = { English = 2, EnglishGB = 268435457, French = 268435459, German = 268435460 },
        Shell = { WriteLine = function(s) chat[#chat + 1] = s end },
        UI = {
            Color = function(a, r, g, b) return { A = a, R = r, G = g, B = b } end,
            Display = { GetWidth = function() return 1920 end, GetHeight = function() return 1080 end },
            Lotro = { Font = { Verdana12 = "V12", Verdana14 = "V14", Verdana16 = "V16" } },
        },
        DataScope = { Account = "account", Character = "character", Server = "server" },
    }
    plugin = nil
    import = function(path)
        if path:match("^Turbine") then
            return
        end
        local file = "Plugins/" .. path:gsub("%.", "/") .. ".lua"
        local chunk = assert(loadfile(file))
        chunk()
    end
    return {
        chat = chat,
        setTime = function(t) gameTime = t end,
    }
end

local function LoadCore()
    AModernLotroUI = { VERSION = "test", Modules = {} }
    for _, name in ipairs(CORE) do
        import("BartWijnja.AModernLotroUI." .. name)
    end
    return AModernLotroUI
end

-- Tiny assertion library ----------------------------------------------------

local T = { passed = 0, failed = 0 }

local function Describe(v)
    if type(v) == "string" then return string.format("%q", v) end
    return tostring(v)
end

function T.eq(actual, expected, label)
    if actual ~= expected then
        error((label and (label .. ": ") or "") .. "expected " .. Describe(expected)
            .. ", got " .. Describe(actual), 2)
    end
end

function T.ok(cond, label)
    if not cond then
        error(label or "expected a true value", 2)
    end
end

function T.near(actual, expected, eps, label)
    if type(actual) ~= "number" or math.abs(actual - expected) > (eps or 1e-9) then
        error((label and (label .. ": ") or "") .. "expected ~" .. Describe(expected)
            .. ", got " .. Describe(actual), 2)
    end
end

-- Run -------------------------------------------------------------------------

for _, file in ipairs(TEST_FILES) do
    local tests = assert(loadfile(file))()
    local names = {}
    for name in pairs(tests) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        -- Fresh stubs and Core state for every test.
        local env = InstallStubs()
        local A = LoadCore()
        local ok, err = pcall(tests[name], T, A, env)
        if ok then
            T.passed = T.passed + 1
        else
            T.failed = T.failed + 1
            print("FAIL " .. file .. " :: " .. name .. "\n     " .. tostring(err))
        end
    end
end

print(string.format("%d passed, %d failed", T.passed, T.failed))
if T.failed > 0 then
    os.exit(1)
end
