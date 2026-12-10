-- Text formatting for numbers on frames ("12.3k / 15k", "82%").
-- All decimals are built from integers so the output never depends on the C
-- locale; the decimal separator comes from the current language instead.

local A = AModernLotroUI

local Format = {}
A.Format = Format

local function Sep()
    local sep = A.L ~= nil and A.L["DecimalSeparator"] or "."
    if sep == "DecimalSeparator" then sep = "." end
    return sep
end

local function Int(x)
    return string.format("%d", math.floor(x + 0.5))
end

-- One decimal, dropping ".0" ("12.3", "15").
local function OneDecimal(x)
    local tenths = math.floor(x * 10 + 0.5)
    local whole, t = math.floor(tenths / 10), tenths % 10
    if t == 0 then
        return string.format("%d", whole)
    end
    return string.format("%d", whole) .. Sep() .. string.format("%d", t)
end

-- 9876 -> "9876", 12345 -> "12.3k", 123456 -> "123k", 1234567 -> "1.2M".
function Format.Short(n)
    if type(n) ~= "number" then
        return "?"
    end
    local sign = n < 0 and "-" or ""
    n = math.abs(n)
    local s
    if n < 10000 then
        s = Int(n)
    elseif n < 99950 then
        s = OneDecimal(n / 1000) .. "k"
    elseif n < 999500 then
        s = Int(n / 1000) .. "k"
    elseif n < 9995000 then
        s = OneDecimal(n / 1000000) .. "M"
    else
        s = Int(n / 1000000) .. "M"
    end
    return sign .. s
end

-- Fixed decimals with the language's separator: Decimal(1.25, 2) -> "1.25" / "1,25".
function Format.Decimal(x, places)
    if type(x) ~= "number" then return "?" end
    places = places or 0
    local sign = x < 0 and "-" or ""
    local scale = 10 ^ places
    local n = math.floor(math.abs(x) * scale + 0.5)
    local whole = math.floor(n / scale)
    if places == 0 then
        return sign .. string.format("%d", whole)
    end
    local frac = string.format("%0" .. places .. "d", n - whole * scale)
    return sign .. string.format("%d", whole) .. Sep() .. frac
end

-- Remaining time on an aura or cooldown: "2h", "12m", "45", "2.4".
-- A decimal only in the last 3 s (DESIGN.md §4): those last moments matter,
-- and fewer changing digits elsewhere keeps the text calm.
function Format.Timer(seconds)
    if type(seconds) ~= "number" or seconds <= 0 then
        return ""
    elseif seconds >= 3600 then
        return string.format("%d", math.floor(seconds / 3600 + 0.5)) .. "h"
    elseif seconds >= 60 then
        return string.format("%d", math.floor(seconds / 60 + 0.5)) .. "m"
    elseif seconds >= 3 then
        return string.format("%d", math.floor(seconds + 0.5))
    end
    return Format.Decimal(math.floor(seconds * 10) / 10, 1)
end

function Format.Percent(current, max)
    if type(current) ~= "number" or type(max) ~= "number" or max <= 0 then
        return "0%"
    end
    return Int(current / max * 100) .. "%"
end

-- mode: "values" (default), "percent", "both" or "current".
function Format.Bar(current, max, mode)
    if mode == "percent" then
        return Format.Percent(current, max)
    elseif mode == "current" then
        return Format.Short(current)
    elseif mode == "both" then
        return Format.Short(current) .. " / " .. Format.Short(max) .. "  " .. Format.Percent(current, max)
    end
    return Format.Short(current) .. " / " .. Format.Short(max)
end

-- Theme color key for a target's level compared to the player's.
-- An approximation of the game's own "con" colors; the thresholds may need
-- tuning against what the default target window shows.
function Format.ConColorKey(targetLevel, playerLevel)
    if type(targetLevel) ~= "number" or type(playerLevel) ~= "number" then
        return "text"
    end
    local d = targetLevel - playerLevel
    if d >= 9 then return "conPurple"
    elseif d >= 5 then return "conRed"
    elseif d >= 3 then return "conOrange"
    elseif d >= 1 then return "conYellow"
    elseif d == 0 then return "conWhite"
    elseif d >= -2 then return "conBlue"
    elseif d >= -5 then return "conGreen"
    end
    return "conGrey"
end
