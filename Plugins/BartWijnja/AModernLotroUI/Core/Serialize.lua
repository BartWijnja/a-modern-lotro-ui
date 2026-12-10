-- Locale-safe save data.
--
-- Turbine.PluginData stores numbers using the client's locale, so on German and
-- French clients 12.5 can be written as "12,5" and fail to load. Lua's own
-- tostring/tonumber are locale-dependent too (they use the C runtime). So:
--   * numbers (values and keys) are saved as tagged strings: "#n:12.5"
--   * we format and parse those strings ourselves, never relying on the locale
--   * strings that happen to start with "#" are escaped as "#s:..."
-- Decode also accepts a decimal comma and plain numbers, for robustness.

local A = AModernLotroUI

local Serialize = {}
A.Serialize = Serialize

local NUM = "#n:"
local STR = "#s:"
local MAX_DEPTH = 32

-- Number -> string, always with "." as the decimal separator.
function Serialize.NumberToString(n)
    if n ~= n then
        return "nan"
    elseif n == math.huge then
        return "inf"
    elseif n == -math.huge then
        return "-inf"
    end
    if n == math.floor(n) and math.abs(n) < 2 ^ 53 then
        -- %.0f never prints a decimal separator, so it is locale-safe.
        return string.format("%.0f", n)
    end
    local s = (string.format("%.15g", n):gsub(",", "."))
    if Serialize.ParseNumber(s) ~= n then
        s = (string.format("%.17g", n):gsub(",", "."))
    end
    return s
end

-- String -> number, accepting "." or "," as decimal separator and an optional
-- exponent. Only ever calls tonumber on plain digit strings, which is
-- locale-independent. Returns nil if the string isn't a number.
function Serialize.ParseNumber(s)
    if type(s) == "number" then
        return s
    end
    if type(s) ~= "string" then
        return nil
    end
    s = s:match("^%s*(.-)%s*$")
    if s == "inf" then return math.huge end
    if s == "-inf" then return -math.huge end
    if s == "nan" then return 0 / 0 end

    local sign, rest = s:match("^([+-]?)(.*)$")
    local int, frac, tail = rest:match("^(%d*)[%.,](%d*)(.*)$")
    if int == nil then
        int, tail = rest:match("^(%d*)(.*)$")
        frac = ""
    end
    if int == "" and frac == "" then
        return nil
    end

    local exp = 0
    if tail ~= "" then
        local esign, edigits = tail:match("^[eE]([+-]?)(%d+)$")
        if edigits == nil then
            return nil
        end
        exp = tonumber(edigits)
        if esign == "-" then
            exp = -exp
        end
    end

    -- One integer mantissa and a single scale step keeps the result correctly
    -- rounded for normal inputs (e.g. "12.34" == 12.34).
    local mantissa = tonumber(int .. frac) or 0
    local scale = exp - #frac
    local value
    if scale >= 0 then
        value = mantissa * 10 ^ scale
    else
        value = mantissa / 10 ^ (-scale)
    end
    if sign == "-" then
        value = -value
    end
    return value
end

local function EncodeScalar(v)
    local t = type(v)
    if t == "number" then
        return NUM .. Serialize.NumberToString(v)
    elseif t == "string" then
        if v:sub(1, 1) == "#" then
            return STR .. v
        end
        return v
    elseif t == "boolean" then
        return v
    end
    return nil -- functions, userdata etc. are not saved
end

local function DecodeScalar(v)
    if type(v) == "string" then
        local prefix = v:sub(1, 3)
        if prefix == NUM then
            return Serialize.ParseNumber(v:sub(4))
        elseif prefix == STR then
            return v:sub(4)
        end
    end
    return v
end

local function Encode(value, depth)
    if type(value) ~= "table" then
        return EncodeScalar(value)
    end
    if depth > MAX_DEPTH then
        error("Serialize.Encode: table nested too deep (cycle?)")
    end
    local out = {}
    for k, v in pairs(value) do
        local ek = EncodeScalar(k)
        local ev = Encode(v, depth + 1)
        if ek ~= nil and type(ek) ~= "boolean" and ev ~= nil then
            out[ek] = ev
        end
    end
    return out
end

local function Decode(value, depth)
    if type(value) ~= "table" then
        return DecodeScalar(value)
    end
    if depth > MAX_DEPTH then
        return nil
    end
    local out = {}
    for k, v in pairs(value) do
        local dk = DecodeScalar(k)
        if dk ~= nil then
            out[dk] = Decode(v, depth + 1)
        end
    end
    return out
end

function Serialize.Encode(value)
    return Encode(value, 0)
end

function Serialize.Decode(value)
    return Decode(value, 0)
end
