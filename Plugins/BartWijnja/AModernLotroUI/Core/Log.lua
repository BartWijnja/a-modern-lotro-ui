-- Debug log: keeps the last MAX_LINES lines in memory for the debug window,
-- and echoes warnings/errors (and debug lines in verbose mode) to chat.

local A = AModernLotroUI

local Log = {
    MAX_LINES = 200,
    lines = {},
    listeners = {},
    verbose = false,
}
A.Log = Log

local LEVEL_COLORS = {
    DEBUG = "#A0A0A0",
    INFO = "#E8DEC4",
    WARN = "#E0B050",
    ERROR = "#FF6060",
}

local startTime = nil

local function Now()
    if Turbine ~= nil and Turbine.Engine ~= nil and Turbine.Engine.GetGameTime ~= nil then
        return Turbine.Engine.GetGameTime()
    end
    return 0
end

-- "[mm:ss.t]" since the plugin loaded. Game time is a plain number in seconds;
-- formatting with %d only avoids any locale-dependent decimal separator.
function Log.Timestamp(seconds)
    local tenths = math.floor(seconds * 10 + 0.5)
    local minutes = math.floor(tenths / 600)
    local secs = math.floor((tenths % 600) / 10)
    return string.format("[%02d:%02d.%d]", minutes, secs, tenths % 10)
end

-- Writes to chat with the plugin's tag. Used for player-facing messages too.
function A.Print(text, color)
    if Turbine == nil or Turbine.Shell == nil then
        return
    end
    local body = tostring(text)
    if color ~= nil then
        body = "<rgb=" .. color .. ">" .. body .. "</rgb>"
    end
    Turbine.Shell.WriteLine("<rgb=#C8A050>[AMLU]</rgb> " .. body)
end

function Log.Write(level, source, message)
    if startTime == nil then
        startTime = Now()
    end
    local line = Log.Timestamp(Now() - startTime) .. " " .. level .. " "
        .. tostring(source or "?") .. ": " .. tostring(message)

    local lines = Log.lines
    lines[#lines + 1] = line
    while #lines > Log.MAX_LINES do
        table.remove(lines, 1)
    end

    if level == "ERROR" or level == "WARN" or (level == "DEBUG" and Log.verbose) then
        A.Print(tostring(source) .. ": " .. tostring(message), LEVEL_COLORS[level])
    end

    for _, fn in ipairs(Log.listeners) do
        -- A broken listener must never break logging itself.
        pcall(fn, line)
    end
end

function Log.Debug(source, message) Log.Write("DEBUG", source, message) end
function Log.Info(source, message) Log.Write("INFO", source, message) end
function Log.Warn(source, message) Log.Write("WARN", source, message) end
function Log.Error(source, message) Log.Write("ERROR", source, message) end

function Log.SetVerbose(on)
    Log.verbose = (on == true)
end

function Log.GetLines()
    return Log.lines
end

function Log.Clear()
    Log.lines = {}
    for _, fn in ipairs(Log.listeners) do
        pcall(fn, nil)
    end
end

-- Writes the log to PluginData (account scope), i.e. the text file
--   Documents\The Lord of the Rings Online\PluginData\<account>\AllServers\AModernLotroUI_Log.plugindata
-- Copying from an in-game text box is unreliable, so this is the dependable
-- way to get the log out of the game (tools\read-log.ps1 reads it back).
-- Keys are zero-padded strings so the file sorts in order and has no numbers.
Log.FILE_KEY = "AModernLotroUI_Log"

function Log.SaveToFile()
    local out = {}
    for i, line in ipairs(Log.lines) do
        out[string.format("L%03d", i)] = line
    end
    local ok, err = pcall(function()
        Turbine.PluginData.Save(Turbine.DataScope.Account, Log.FILE_KEY, out)
    end)
    if not ok then
        Log.Error("Log", "saving the log failed: " .. tostring(err))
    end
    return ok
end

function Log.AddListener(fn)
    Log.listeners[#Log.listeners + 1] = fn
end

function Log.RemoveListener(fn)
    for i = #Log.listeners, 1, -1 do
        if Log.listeners[i] == fn then
            table.remove(Log.listeners, i)
        end
    end
end

function Log.ClearListeners()
    Log.listeners = {}
end
