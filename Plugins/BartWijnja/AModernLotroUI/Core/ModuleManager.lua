-- Starts, stops and re-applies modules (the Enable/Disable/ApplySettings/
-- Destroy contract). The options window and Main.lua both go through here,
-- so modules never have to know about each other.

local A = AModernLotroUI

local ModuleManager = {
    -- Start order. Attached frames come after the frame they attach to.
    ORDER = { "Debug", "PlayerFrame", "TargetFrame", "ClassResources", "PartyFrames", "RaidFrames",
              "PlayerBuffs", "PlayerDebuffs", "TargetDebuffs", "Cooldowns", "ActionBars", "Bags", "DefaultUI" },
}
A.ModuleManager = ModuleManager

local function Guard(name, what, fn)
    local ok, err = pcall(fn)
    if not ok then
        A.Log.Error(name, what .. " failed: " .. tostring(err))
    end
    return ok
end

local function SettingsFor(name)
    local profile = A.Settings.Get()
    return profile ~= nil and profile.modules[name] or nil
end

function ModuleManager.IsEnabled(name)
    local s = SettingsFor(name)
    return s == nil or s.enabled ~= false
end

-- Applies the active profile's settings to one module and enables it if wanted.
function ModuleManager.Start(name)
    local module = A.Modules[name]
    if module == nil then return end
    Guard(name, "start", function()
        module:ApplySettings(SettingsFor(name))
        if ModuleManager.IsEnabled(name) then
            module:Enable()
        end
    end)
end

function ModuleManager.Stop(name)
    local module = A.Modules[name]
    if module == nil then return end
    Guard(name, "stop", function() module:Destroy() end)
end

-- Re-applies settings after an option changed (e.g. width, text format).
function ModuleManager.Apply(name)
    local module = A.Modules[name]
    if module == nil then return end
    Guard(name, "apply", function() module:ApplySettings(SettingsFor(name)) end)
    A.Layout.NotifyMoved(name)
end

function ModuleManager.SetEnabled(name, enabled)
    local s = SettingsFor(name)
    local module = A.Modules[name]
    if s == nil or module == nil then return end
    s.enabled = enabled == true
    if s.enabled then
        ModuleManager.Start(name)
    else
        Guard(name, "disable", function() module:Disable() end)
    end
end

-- Applies the profile-wide parts (language, theme, logging) of the active profile.
function ModuleManager.ApplyGlobals()
    local profile = A.Settings.Get()
    A.Locale.ApplySetting(profile.general.language)
    A.Theme.ApplyOverrides(profile.theme)
    A.Log.SetVerbose(profile.general.verbose)
end

function ModuleManager.StartAll()
    for _, name in ipairs(ModuleManager.ORDER) do
        ModuleManager.Start(name)
    end
end

function ModuleManager.StopAll()
    for i = #ModuleManager.ORDER, 1, -1 do
        ModuleManager.Stop(ModuleManager.ORDER[i])
    end
end

-- Rebuilds everything from the active profile: used after switching or
-- resetting a profile, and after theme/language changes (colours and fonts
-- are set when controls are created, so they are simply recreated).
function ModuleManager.RebuildAll()
    ModuleManager.StopAll()
    ModuleManager.ApplyGlobals()
    ModuleManager.StartAll()
end
