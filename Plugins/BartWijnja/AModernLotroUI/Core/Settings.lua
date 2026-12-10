-- Settings: defaults, profiles, versioned migrations, save/load.
--
-- Storage layout:
--   account scope   "AModernLotroUI_Profiles"  { version = 1, profiles = { [name] = profile } }
--   character scope "AModernLotroUI_Character" { profile = "<name>" }
-- Profiles are shared across the account; each character remembers which one it
-- uses (by default a profile named after the character). Everything goes
-- through Serialize so numbers survive German/French clients.

local A = AModernLotroUI

local Settings = {
    CURRENT_VERSION = 3,
    ACCOUNT_KEY = "AModernLotroUI_Profiles",
    CHARACTER_KEY = "AModernLotroUI_Character",
    store = nil,       -- decoded account data
    profileName = nil, -- active profile for this character
}
A.Settings = Settings

Settings.defaults = {
    general = {
        language = "auto", -- "auto", "en", "de" or "fr"
        verbose = false,
    },
    theme = {},            -- overrides for Theme.defaults (colors, fonts)
    -- Aura name filters shared by all aura bars (names are localized).
    auras = { blacklist = {}, whitelist = {}, useWhitelist = false },
    modules = {
        Debug = {
            enabled = true,
            visible = false,
            x = 0.65, y = 0.15, width = 520, height = 360,
        },
        -- x/y are fractions of the free screen space (see Layout.ToFraction).
        PlayerFrame = {
            enabled = true,
            -- Combat zone (DESIGN.md §2): left of centre, mirrored by the target.
            x = 0.40, y = 0.68, width = 240, height = 62,
            scale = 1, opacity = 1,
            fadeIdle = true, idleOpacity = 0.4, -- fade when out of combat at full morale/power
            textFormat = "values",  -- "values", "percent", "both" or "current"
            powerFormat = "values",
        },
        TargetFrame = {
            enabled = true,
            x = 0.60, y = 0.68, width = 240, height = 62,
            scale = 1, opacity = 1,
            textFormat = "percent", -- DESIGN.md §4: percent on the target
            powerFormat = "percent",
        },
        PartyFrames = {
            enabled = true,
            x = 0.01, y = 0.38, width = 200, height = 60, -- left side, vertically centred
            scale = 1, opacity = 1,
            showSelf = false,      -- include yourself in the list
            hideInRaid = true,     -- the raid frames take over above 6 members
            textFormat = "percent",
        },
        RaidFrames = {
            enabled = true,
            x = 0.01, y = 0.38, width = 300, height = 100,
            scale = 1, opacity = 1,
            columns = 6, cellWidth = 96, cellHeight = 36,
            minMembers = 7,        -- show from this many members
        },
        PlayerBuffs = {
            enabled = true, x = 0.01, y = 0.02, width = 300, height = 60, -- periphery, top left
            scale = 1, opacity = 1, iconSize = 28, columns = 12, maxIcons = 24, -- DESIGN.md §7: buffs 28 px
            maxMinutes = 0,        -- hide buffs longer than this (0 = show all)
        },
        PlayerDebuffs = {
            enabled = true, x = 0.72, y = 0.12, width = 300, height = 60,
            scale = 1, opacity = 1, iconSize = 32, columns = 8, maxIcons = 8, -- debuffs on you 32 px
            anchor = "ClassResources", -- under the player's class box, in the combat zone
        },
        TargetDebuffs = {
            enabled = true, x = 0.70, y = 0.82, width = 300, height = 60,
            scale = 1, opacity = 1, iconSize = 24, columns = 8, maxIcons = 8, -- target debuffs 24 px
            anchor = "TargetFrame", -- below the target frame
        },
        Cooldowns = {
            enabled = true, x = 0.5, y = 0.6, width = 200, height = 50,
            scale = 1, opacity = 1, iconSize = 40, columns = 8,
            onlyCooling = true, skills = {},
        },
        Bags = {
            enabled = true, x = 0.75, y = 0.45, width = 400, height = 300,
            scale = 1, opacity = 1,
            columns = 10, slotSize = 36,
            sort = "none",          -- view only: "none", "quality" or "name"
            replaceDefault = false, -- hide the game's bags; the bag key opens this window
            wallet = {},            -- currency name -> true
        },
        DefaultUI = {
            enabled = true,
            -- On by default: this UI replaces these windows (they come back on unload).
            hideVitals = true, hideTarget = true, hideParty = true,
        },
        Options = {
            x = 0.5, y = 0.3, width = 560, height = 600,
        },
        ClassResources = {
            enabled = true,
            x = 0.30, y = 0.80, width = 240, height = 26,
            scale = 1, opacity = 1,
            fadeIdle = true, idleOpacity = 0.4,
            -- Attached below the player frame; dragging it detaches it.
            anchor = "PlayerFrame",
        },
    },
}

-- Action bars: six bar slots, the first two shown; stacked above the game's
-- own toolbar at the bottom centre. shortcuts[i] = { type, data } per quickslot.
-- Bars 1 and 2 under the combat frames (DESIGN.md §2), extra bars above them.
local BAR_Y = { 0.815, 0.865, 0.765, 0.715, 0.665, 0.615 }
function Settings.ActionBarY(i)
    return BAR_Y[i] or 0.6
end

do
    local bars = {}
    for i = 1, 6 do
        bars[i] = {
            enabled = i <= 2,
            x = 0.5, y = Settings.ActionBarY(i),
            width = 470, height = 44,
            slots = 12, columns = 12, size = 36, spacing = 4, -- DESIGN.md §7
            visibility = "always", -- "always", "combat" or "hover"
            scale = 1, opacity = 1,
            shortcuts = {},
        }
    end
    Settings.defaults.modules.ActionBars = { enabled = true, bars = bars }
end

-- migrations[n] upgrades one profile from version n-1 to version n.
-- Never remove entries: a player may skip several releases.
Settings.migrations = {
    -- v2: hide the game's vitals/target/fellowship windows (this UI replaces
    -- them), and lift action bars still at their old default spot off the
    -- game's toolbar.
    [2] = function(profile)
        local d = profile.modules and profile.modules.DefaultUI
        if d ~= nil then
            d.hideVitals, d.hideTarget, d.hideParty = true, true, true
        end
        local ab = profile.modules and profile.modules.ActionBars
        if ab ~= nil and type(ab.bars) == "table" then
            for i, bar in pairs(ab.bars) do
                local oldY = 0.96 - (i - 1) * 0.06
                if type(bar.y) == "number" and math.abs(bar.y - oldY) < 0.001 then
                    bar.y = 0.90 - (i - 1) * 0.06
                end
            end
        end
    end,
    -- v3: the approved DESIGN.md layout and sizes. Only values still at an
    -- old default change; anything the player set stays.
    [3] = function(profile)
        local m = profile.modules or {}
        local function Move(name, ox, oy, nx, ny)
            local s = m[name]
            if s ~= nil and s.x == ox and s.y == oy then s.x, s.y = nx, ny end
        end
        local function Swap(name, key, old, new)
            local s = m[name]
            if s ~= nil and s[key] == old then s[key] = new end
        end
        Move("PlayerFrame", 0.30, 0.72, 0.40, 0.68)
        Move("TargetFrame", 0.70, 0.72, 0.60, 0.68)
        Move("PartyFrames", 0.02, 0.30, 0.01, 0.38)
        Move("RaidFrames", 0.02, 0.55, 0.01, 0.38)
        Move("PlayerBuffs", 0.72, 0.02, 0.01, 0.02)
        Move("Cooldowns", 0.45, 0.62, 0.5, 0.6)
        Swap("TargetFrame", "textFormat", "both", "percent")
        Swap("PlayerBuffs", "iconSize", 32, 28)
        Swap("PlayerDebuffs", "iconSize", 40, 32)
        Swap("TargetDebuffs", "iconSize", 32, 24)
        local ab = m.ActionBars
        if ab ~= nil and type(ab.bars) == "table" then
            for i, bar in pairs(ab.bars) do
                if type(bar.y) == "number" and math.abs(bar.y - (0.90 - (i - 1) * 0.06)) < 0.001 then
                    bar.y = Settings.ActionBarY(i)
                end
                if bar.spacing == 2 then bar.spacing = 4 end
            end
        end
    end,
}

-- Storage backend; replaced by a fake in the offline tests.
Settings.storage = {
    Load = function(scope, key)
        return Turbine.PluginData.Load(scope, key)
    end,
    Save = function(scope, key, data)
        Turbine.PluginData.Save(scope, key, data)
    end,
    AccountScope = function() return Turbine.DataScope.Account end,
    CharacterScope = function() return Turbine.DataScope.Character end,
}

function Settings.DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = Settings.DeepCopy(v)
    end
    return out
end

-- Fills in anything missing from `defaults` without touching existing values.
function Settings.MergeDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if target[k] == nil then
            target[k] = Settings.DeepCopy(v)
        elseif type(v) == "table" and type(target[k]) == "table" then
            Settings.MergeDefaults(target[k], v)
        end
    end
    return target
end

function Settings.NewProfile()
    return Settings.DeepCopy(Settings.defaults)
end

-- Brings a store up to CURRENT_VERSION. A failing migration is logged and
-- skipped for that profile rather than wiping it.
function Settings.Migrate(store)
    local from = tonumber(store.version) or 0
    for v = from + 1, Settings.CURRENT_VERSION do
        local migrate = Settings.migrations[v]
        if migrate ~= nil then
            for name, profile in pairs(store.profiles) do
                local ok, err = pcall(migrate, profile, store)
                if not ok and A.Log ~= nil then
                    A.Log.Error("Settings", "migration to v" .. v .. " failed for '"
                        .. tostring(name) .. "': " .. tostring(err))
                end
            end
        end
    end
    if from < Settings.CURRENT_VERSION then
        store.version = Settings.CURRENT_VERSION
    end
    return store
end

local function SafeLoad(scopeFn, key)
    local ok, data = pcall(function()
        return Settings.storage.Load(scopeFn(), key)
    end)
    if not ok then
        if A.Log ~= nil then A.Log.Error("Settings", "load failed: " .. tostring(data)) end
        return nil
    end
    if type(data) ~= "table" then
        return nil
    end
    return A.Serialize.Decode(data)
end

local function UniqueName(base, profiles)
    if profiles[base] == nil then
        return base
    end
    local i = 2
    while profiles[base .. " (" .. i .. ")"] ~= nil do
        i = i + 1
    end
    return base .. " (" .. i .. ")"
end

-- Loads (or creates) the store and this character's profile. Returns the profile.
function Settings.Load(characterName)
    local store = SafeLoad(Settings.storage.AccountScope, Settings.ACCOUNT_KEY) or {}
    if type(store.profiles) ~= "table" then
        store.profiles = {}
    end
    Settings.Migrate(store)

    local charData = SafeLoad(Settings.storage.CharacterScope, Settings.CHARACTER_KEY) or {}
    local name = charData.profile
    if type(name) ~= "string" or store.profiles[name] == nil then
        -- First run for this character (or its profile was deleted). A name
        -- clash means another character (e.g. on another server) owns it.
        name = UniqueName(characterName or "Default", store.profiles)
        store.profiles[name] = Settings.NewProfile()
    end

    Settings.MergeDefaults(store.profiles[name], Settings.defaults)
    Settings.store = store
    Settings.profileName = name
    return store.profiles[name]
end

function Settings.Save()
    if Settings.store == nil then
        return
    end
    local s = Settings.storage
    s.Save(s.AccountScope(), Settings.ACCOUNT_KEY, A.Serialize.Encode(Settings.store))
    s.Save(s.CharacterScope(), Settings.CHARACTER_KEY,
        A.Serialize.Encode({ profile = Settings.profileName }))
end

function Settings.Get()
    if Settings.store == nil then
        return nil
    end
    return Settings.store.profiles[Settings.profileName]
end

function Settings.GetProfileName()
    return Settings.profileName
end

function Settings.GetProfileNames()
    local names = {}
    if Settings.store ~= nil then
        for name in pairs(Settings.store.profiles) do
            names[#names + 1] = name
        end
    end
    table.sort(names)
    return names
end

-- Copies profile `from` into a new or existing profile `to` (deep copy).
function Settings.CopyProfile(from, to)
    local profiles = Settings.store.profiles
    if profiles[from] == nil or from == to then
        return false
    end
    profiles[to] = Settings.DeepCopy(profiles[from])
    return true
end

function Settings.UseProfile(name)
    if Settings.store.profiles[name] == nil then
        return false
    end
    Settings.profileName = name
    return true
end

function Settings.DeleteProfile(name)
    if name == Settings.profileName or Settings.store.profiles[name] == nil then
        return false -- never delete the profile in use
    end
    Settings.store.profiles[name] = nil
    return true
end

-- Trims a proposed profile name; returns nil if it is empty or too long.
function Settings.CleanName(name)
    if type(name) ~= "string" then return nil end
    name = name:match("^%s*(.-)%s*$")
    if name == "" or #name > 40 then return nil end
    return name
end

-- Creates a profile with default settings. Returns the name, or nil plus a
-- reason ("invalid" or "exists").
function Settings.CreateProfile(name)
    name = Settings.CleanName(name)
    if name == nil then return nil, "invalid" end
    if Settings.store.profiles[name] ~= nil then return nil, "exists" end
    Settings.store.profiles[name] = Settings.NewProfile()
    return name
end

function Settings.RenameProfile(old, new)
    new = Settings.CleanName(new)
    local profiles = Settings.store.profiles
    if new == nil then return nil, "invalid" end
    if profiles[old] == nil then return nil, "missing" end
    if profiles[new] ~= nil then return nil, "exists" end
    profiles[new] = profiles[old]
    profiles[old] = nil
    if Settings.profileName == old then
        Settings.profileName = new
    end
    return new
end

function Settings.ResetProfile(name)
    name = name or Settings.profileName
    if Settings.store.profiles[name] == nil then
        return false
    end
    Settings.store.profiles[name] = Settings.NewProfile()
    return true
end
