-- A Modern LOTRO UI: entry point.
-- Import order matters: Core first (Log and Callbacks are used by everything),
-- then locale tables, then modules, then Commands (which references modules).

import "Turbine"
import "Turbine.Gameplay"
import "Turbine.UI"
import "Turbine.UI.Lotro"

-- The plugin's single global namespace. Recreated on every load so a reload
-- never sees stale state from a previous run.
AModernLotroUI = {
    VERSION = "0.1.0",
    Modules = {},
}

import "BartWijnja.AModernLotroUI.Core.Class"
import "BartWijnja.AModernLotroUI.Core.Log"
import "BartWijnja.AModernLotroUI.Core.Callbacks"
import "BartWijnja.AModernLotroUI.Core.Serialize"
import "BartWijnja.AModernLotroUI.Core.Locale"
import "BartWijnja.AModernLotroUI.Locale.en"
import "BartWijnja.AModernLotroUI.Locale.de"
import "BartWijnja.AModernLotroUI.Locale.fr"
import "BartWijnja.AModernLotroUI.Core.Theme"
import "BartWijnja.AModernLotroUI.Core.Layout"
import "BartWijnja.AModernLotroUI.Core.Settings"
import "BartWijnja.AModernLotroUI.Core.Format"
import "BartWijnja.AModernLotroUI.Core.Probe"
import "BartWijnja.AModernLotroUI.Widgets.Base"
import "BartWijnja.AModernLotroUI.Widgets.StatusBar"
import "BartWijnja.AModernLotroUI.Widgets.Pips"
import "BartWijnja.AModernLotroUI.Widgets.Frame"
import "BartWijnja.AModernLotroUI.Modules.Debug.DebugWindow"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.UnitFrame"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.PlayerFrame"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.TargetFrame"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.ClassResources"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Stance"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Champion"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Guardian"
import "BartWijnja.AModernLotroUI.Core.Commands"

local A = AModernLotroUI
local Log = A.Log

-- Modules that follow the Enable/Disable/ApplySettings/Destroy contract, in start order.
local MODULE_ORDER = { "Debug", "PlayerFrame", "TargetFrame", "ClassResources" }

local function GetPluginVersion()
    -- Prefer the descriptor's version so the two can't drift apart.
    if plugin ~= nil and plugin.GetVersion ~= nil then
        local ok, v = pcall(plugin.GetVersion, plugin)
        if ok and type(v) == "string" and v ~= "" then
            return v
        end
    end
    return A.VERSION
end

local function GetCharacterName()
    local ok, name = pcall(function()
        return Turbine.Gameplay.LocalPlayer.GetInstance():GetName()
    end)
    if ok and type(name) == "string" and name ~= "" then
        return name
    end
    return "Unknown"
end

local function Startup()
    A.VERSION = GetPluginVersion()
    A.Locale.Detect()

    local profile = A.Settings.Load(GetCharacterName())
    A.Locale.ApplySetting(profile.general.language)
    A.Theme.ApplyOverrides(profile.theme)
    Log.SetVerbose(profile.general.verbose)

    for _, name in ipairs(MODULE_ORDER) do
        local module = A.Modules[name]
        local settings = profile.modules[name]
        if module ~= nil then
            local ok, err = pcall(function()
                module:ApplySettings(settings)
                if settings == nil or settings.enabled ~= false then
                    module:Enable()
                end
            end)
            if not ok then
                Log.Error(name, "failed to start: " .. tostring(err))
            end
        end
    end

    A.Commands.Register()
    A.Print(A.L.Format("LoadedMessage", A.VERSION))
    Log.Info("Main", "loaded v" .. A.VERSION .. " for " .. A.Settings.GetProfileName())
end

local function Shutdown()
    -- Each step is isolated so one failure can't stop the rest of the teardown.
    for i = #MODULE_ORDER, 1, -1 do
        local module = A.Modules[MODULE_ORDER[i]]
        if module ~= nil then
            local ok, err = pcall(module.Destroy, module)
            if not ok then
                Log.Error(MODULE_ORDER[i], "destroy failed: " .. tostring(err))
            end
        end
    end
    pcall(A.Commands.Unregister)
    pcall(A.Settings.Save)
    pcall(Log.SaveToFile) -- so errors from this session can still be read after unload
    A.Callbacks.RemoveAll()
    Log.ClearListeners()
end

if plugin ~= nil then
    A.Callbacks.Add(plugin, "Load", function()
        local ok, err = pcall(Startup)
        if not ok then
            Turbine.Shell.WriteLine("<rgb=#FF6060>A Modern LOTRO UI failed to load: " .. tostring(err) .. "</rgb>")
            Log.Error("Main", "startup failed: " .. tostring(err))
        end
    end, "Main")
    A.Callbacks.Add(plugin, "Unload", Shutdown, "Main")
end
