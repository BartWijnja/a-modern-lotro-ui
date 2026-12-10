local tests = {}

-- In-memory replacement for Turbine.PluginData.
local function FakeStorage(A, initial)
    local data = initial or {}
    A.Settings.storage = {
        Load = function(scope, key) return data[scope .. "/" .. key] end,
        Save = function(scope, key, value) data[scope .. "/" .. key] = value end,
        AccountScope = function() return "account" end,
        CharacterScope = function() return "character" end,
    }
    return data
end

function tests.first_load_creates_character_profile(T, A)
    FakeStorage(A)
    local p = A.Settings.Load("Thorin")
    T.eq(A.Settings.GetProfileName(), "Thorin")
    T.eq(p.general.language, "auto")
    T.eq(p.modules.Debug.width, 520)
end

function tests.save_and_reload_round_trip(T, A)
    local data = FakeStorage(A)
    local p = A.Settings.Load("Thorin")
    p.modules.Debug.x = 0.123
    p.general.verbose = true
    A.Settings.Save()

    -- Saved numbers are strings, never raw numbers.
    local raw = data["account/" .. A.Settings.ACCOUNT_KEY]
    T.eq(type(raw.version), "string")

    A.Settings.store = nil
    local p2 = A.Settings.Load("Thorin")
    T.eq(p2.modules.Debug.x, 0.123)
    T.eq(p2.general.verbose, true)
end

function tests.name_clash_gets_unique_profile(T, A)
    local data = FakeStorage(A)
    A.Settings.Load("Thorin")
    A.Settings.Save()
    -- Same name, but this character has no record yet (e.g. another server).
    data["character/" .. A.Settings.CHARACTER_KEY] = nil
    A.Settings.store = nil
    A.Settings.Load("Thorin")
    T.eq(A.Settings.GetProfileName(), "Thorin (2)")
end

function tests.missing_defaults_are_filled_without_overwriting(T, A)
    local target = { general = { verbose = true } }
    A.Settings.MergeDefaults(target, A.Settings.defaults)
    T.eq(target.general.verbose, true)
    T.eq(target.general.language, "auto")
    T.ok(target.modules.Debug ~= nil)
end

function tests.migrations_run_in_order_from_saved_version(T, A)
    local order = {}
    A.Settings.CURRENT_VERSION = 3
    A.Settings.migrations = {
        [1] = function() order[#order + 1] = 1 end,
        [2] = function(p) order[#order + 1] = 2; p.renamed = p.old; p.old = nil end,
        [3] = function() order[#order + 1] = 3 end,
    }
    local store = { version = 1, profiles = { A = { old = "x" } } }
    A.Settings.Migrate(store)
    T.eq(#order, 2)
    T.eq(order[1], 2)
    T.eq(order[2], 3)
    T.eq(store.version, 3)
    T.eq(store.profiles.A.renamed, "x")
end

function tests.failing_migration_keeps_profile(T, A)
    A.Settings.CURRENT_VERSION = 2
    A.Settings.migrations = { [2] = function() error("boom") end }
    local store = { version = 1, profiles = { A = { keep = 1 } } }
    A.Settings.Migrate(store)
    T.eq(store.profiles.A.keep, 1)
    T.eq(store.version, 2)
end

function tests.copy_profile_is_deep(T, A)
    FakeStorage(A)
    local p = A.Settings.Load("Thorin")
    p.modules.Debug.x = 0.5
    T.ok(A.Settings.CopyProfile("Thorin", "Raid"))
    A.Settings.store.profiles.Raid.modules.Debug.x = 0.9
    T.eq(p.modules.Debug.x, 0.5)
    T.eq(A.Settings.CopyProfile("Nobody", "X"), false)
end

function tests.cannot_delete_active_profile(T, A)
    FakeStorage(A)
    A.Settings.Load("Thorin")
    A.Settings.CopyProfile("Thorin", "Other")
    T.eq(A.Settings.DeleteProfile("Thorin"), false)
    T.eq(A.Settings.DeleteProfile("Other"), true)
    T.eq(#A.Settings.GetProfileNames(), 1)
end

function tests.corrupt_data_falls_back_to_defaults(T, A)
    FakeStorage(A, { ["account/AModernLotroUI_Profiles"] = "not a table" })
    local p = A.Settings.Load("Thorin")
    T.eq(p.general.language, "auto")
end

function tests.create_and_rename_profiles(T, A)
    FakeStorage(A)
    A.Settings.Load("Thorin")
    T.eq(A.Settings.CreateProfile("  Raid  "), "Raid", "trimmed")
    local name, err = A.Settings.CreateProfile("Raid")
    T.eq(name, nil)
    T.eq(err, "exists")
    T.eq(select(2, A.Settings.CreateProfile("")), "invalid")
    T.eq(select(2, A.Settings.CreateProfile(string.rep("x", 41))), "invalid")
    T.eq(A.Settings.RenameProfile("Thorin", "Main"), "Main")
    T.eq(A.Settings.GetProfileName(), "Main", "active profile follows the rename")
    T.eq(select(2, A.Settings.RenameProfile("Main", "Raid")), "exists")
end

return tests
