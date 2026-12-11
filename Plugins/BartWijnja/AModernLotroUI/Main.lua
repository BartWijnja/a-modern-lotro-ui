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
    VERSION = "0.8.0",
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
import "BartWijnja.AModernLotroUI.Core.ModuleManager"
import "BartWijnja.AModernLotroUI.Core.Options"
import "BartWijnja.AModernLotroUI.Widgets.Base"
import "BartWijnja.AModernLotroUI.Widgets.StatusBar"
import "BartWijnja.AModernLotroUI.Widgets.Pips"
import "BartWijnja.AModernLotroUI.Widgets.Frame"
import "BartWijnja.AModernLotroUI.Widgets.Flash"
import "BartWijnja.AModernLotroUI.Widgets.Dropdown"
import "BartWijnja.AModernLotroUI.Widgets.OptionRows"
import "BartWijnja.AModernLotroUI.Widgets.OptionRowsExtra"
import "BartWijnja.AModernLotroUI.Modules.Debug.DebugWindow"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.UnitFrame"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.PlayerFrame"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.TargetFrame"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.Group"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.MemberCell"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.PartyFrames"
import "BartWijnja.AModernLotroUI.Modules.UnitFrames.RaidFrames"
import "BartWijnja.AModernLotroUI.Modules.Auras.AuraFilter"
import "BartWijnja.AModernLotroUI.Modules.Auras.AuraBar"
import "BartWijnja.AModernLotroUI.Modules.Auras.Cooldowns"
import "BartWijnja.AModernLotroUI.Modules.ActionBars.ActionBar"
import "BartWijnja.AModernLotroUI.Modules.ActionBars.ActionBars"
import "BartWijnja.AModernLotroUI.Modules.Bags.BagLogic"
import "BartWijnja.AModernLotroUI.Modules.Bags.Wallet"
import "BartWijnja.AModernLotroUI.Modules.Bags.Bags"
import "BartWijnja.AModernLotroUI.Modules.DefaultUI"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.ClassResources"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Stance"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Champion"
import "BartWijnja.AModernLotroUI.Modules.ClassResources.Guardian"
import "BartWijnja.AModernLotroUI.Modules.Options.OptionsWindow"
import "BartWijnja.AModernLotroUI.Modules.Options.Schema"
import "BartWijnja.AModernLotroUI.Modules.Options.ProfilesTab"
import "BartWijnja.AModernLotroUI.Modules.Options.AurasTab"
import "BartWijnja.AModernLotroUI.Modules.Options.ActionBarsTab"
import "BartWijnja.AModernLotroUI.Modules.Options.BagsTab"
import "BartWijnja.AModernLotroUI.Core.Commands"

local A = AModernLotroUI
local Log = A.Log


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

    A.Settings.Load(GetCharacterName())
    A.ModuleManager.ApplyGlobals()
    A.ModuleManager.StartAll()

    A.Commands.Register()
    A.Print(A.L.Format("LoadedMessage", A.VERSION))
    Log.Info("Main", "loaded v" .. A.VERSION .. " for " .. A.Settings.GetProfileName())
end

local function Shutdown()
    -- Each step is isolated so one failure can't stop the rest of the teardown.
    if A.Modules.Options ~= nil then
        pcall(A.Modules.Options.Destroy, A.Modules.Options)
    end
    A.ModuleManager.StopAll()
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
            -- Localized if the string tables loaded; English otherwise.
            local okText, text = pcall(A.L.Format, "LoadFailed", tostring(err))
            if not okText then text = "A Modern LOTRO UI failed to load: " .. tostring(err) end
            Turbine.Shell.WriteLine("<rgb=#FF6060>" .. text .. "</rgb>")
            Log.Error("Main", "startup failed: " .. tostring(err))
        end
    end, "Main")
    A.Callbacks.Add(plugin, "Unload", Shutdown, "Main")
end
