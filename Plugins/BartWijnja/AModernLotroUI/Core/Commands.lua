-- /amlu (alias /modernui) slash command.

local A = AModernLotroUI
local L = A.L

local Commands = { command = nil }
A.Commands = Commands

local COMMAND_NAMES = "amlu;modernui"

local function PrintHelp()
    A.Print(L.Format("HelpHeader", A.VERSION))
    A.Print(L["HelpOptions"])
    A.Print(L["HelpBags"])
    A.Print(L["HelpUnlock"])
    A.Print(L["HelpLock"])
    A.Print(L["HelpReset"])
    A.Print(L["HelpDebug"])
    A.Print(L["HelpProbe"])
    A.Print(L["HelpSaveLog"])
    A.Print(L["HelpVerbose"])
    A.Print(L["HelpVersion"])
    A.Print(L["HelpHelp"])
end

-- Puts every module's frame back at its default position and width.
-- Until the options window exists (Phase 2), "confirm" is typed in chat.
function Commands.ResetPositions()
    local profile = A.Settings.Get()
    if profile == nil then return end
    for name, defaults in pairs(A.Settings.defaults.modules) do
        local current = profile.modules[name]
        if current ~= nil then
            current.x, current.y, current.width = defaults.x, defaults.y, defaults.width
            current.anchor = defaults.anchor
            -- Modules with several frames (action bars) keep them in a list.
            if type(defaults.bars) == "table" and type(current.bars) == "table" then
                for i, barDefaults in pairs(defaults.bars) do
                    local bar = current.bars[i]
                    if bar ~= nil then bar.x, bar.y = barDefaults.x, barDefaults.y end
                end
            end
            local module = A.Modules[name]
            if module ~= nil then
                module:ApplySettings(current)
            end
        end
    end
    A.Settings.Save()
end

local handlers = {
    help = PrintHelp,
    options = function()
        A.Modules.Options:Toggle()
    end,
    bags = function()
        A.Modules.Bags:Toggle()
    end,
    unlock = function()
        A.Layout.SetUnlocked(true)
        A.Print(L["Unlocked"])
    end,
    lock = function()
        A.Layout.SetUnlocked(false)
        A.Settings.Save()
        A.Print(L["Locked"])
    end,
    reset = function(rest)
        if rest:lower() == "confirm" then
            Commands.ResetPositions()
            A.Print(L["ResetDone"])
        else
            A.Print(L["ResetConfirm"])
        end
    end,
    probe = function()
        A.Probe.Run()
        A.Log.SaveToFile()
        A.Modules.Debug:SetVisible(true)
        A.Print(L["ProbeDone"])
    end,
    savelog = function()
        if A.Log.SaveToFile() then
            A.Print(L["LogSaved"])
        end
    end,
    debug = function()
        A.Modules.Debug:Toggle()
    end,
    verbose = function()
        local profile = A.Settings.Get()
        local on = not A.Log.verbose
        A.Log.SetVerbose(on)
        if profile ~= nil then
            profile.general.verbose = on
        end
        A.Print(on and L["VerboseOn"] or L["VerboseOff"])
    end,
    version = function()
        A.Print(L.Format("VersionMessage", A.VERSION))
    end,
}

-- Splits "debug  foo" into "debug", "foo" (lower-cased verb).
function Commands.Parse(args)
    args = args or ""
    local verb, rest = args:match("^%s*(%S*)%s*(.-)%s*$")
    return (verb or ""):lower(), rest or ""
end

function Commands.Execute(args)
    local verb, rest = Commands.Parse(args)
    if verb == "" then
        PrintHelp()
        return
    end
    local handler = handlers[verb]
    if handler == nil then
        A.Print(L.Format("UnknownCommand", verb))
        PrintHelp()
        return
    end
    local ok, err = pcall(handler, rest)
    if not ok then
        A.Log.Error("Commands", "/amlu " .. verb .. " failed: " .. tostring(err))
    end
end

function Commands.Register()
    if Commands.command ~= nil then
        return
    end
    local cmd = Turbine.ShellCommand()
    -- Turbine calls these as methods (cmd:Execute(command, args)), hence the unused self.
    cmd.Execute = function(_, _, args)
        Commands.Execute(args)
    end
    cmd.GetHelp = function()
        return L["ShortHelp"]
    end
    cmd.GetShortHelp = function()
        return L["ShortHelp"]
    end
    Turbine.Shell.AddCommand(COMMAND_NAMES, cmd)
    Commands.command = cmd
end

function Commands.Unregister()
    if Commands.command ~= nil then
        Turbine.Shell.RemoveCommand(Commands.command)
        Commands.command = nil
    end
end
