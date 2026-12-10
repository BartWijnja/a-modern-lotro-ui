-- String tables and language detection.
-- Use A.L["Key"] for a string, A.L.Format("Key", ...) for one with arguments.
-- Missing translations fall back to English, then to the key itself.

local A = AModernLotroUI

local Locale = {
    strings = { en = {}, de = {}, fr = {} },
    current = "en",
    detected = "en",
}
A.Locale = Locale

local L = {}
setmetatable(L, {
    __index = function(_, key)
        local cur = Locale.strings[Locale.current]
        local v = cur and cur[key]
        if v == nil then
            v = Locale.strings.en[key]
        end
        if v == nil then
            v = key
        end
        return v
    end,
})
A.L = L

-- Format is stored on the table itself, so L.Format never hits __index.
rawset(L, "Format", function(key, ...)
    local pattern = L[key]
    if select("#", ...) == 0 then
        return pattern
    end
    local ok, s = pcall(string.format, pattern, ...)
    if ok then
        return s
    end
    return pattern
end)

function Locale.Register(lang, tbl)
    local target = Locale.strings[lang]
    if target == nil then
        target = {}
        Locale.strings[lang] = target
    end
    for k, v in pairs(tbl) do
        target[k] = v
    end
end

-- Reads the client language. Turbine.Language constants are compared rather
-- than hard-coding their numeric values.
function Locale.Detect()
    local lang = "en"
    local ok, value = pcall(function() return Turbine.Engine.GetLanguage() end)
    local TL = Turbine ~= nil and Turbine.Language or nil
    if ok and value ~= nil and TL ~= nil then
        if TL.German ~= nil and value == TL.German then
            lang = "de"
        elseif TL.French ~= nil and value == TL.French then
            lang = "fr"
        end
    end
    Locale.detected = lang
    Locale.current = lang
    return lang
end

-- setting: "auto" (follow the client) or a language code.
function Locale.ApplySetting(setting)
    if setting ~= nil and setting ~= "auto" and Locale.strings[setting] ~= nil then
        Locale.current = setting
    else
        Locale.current = Locale.detected
    end
end
