-- /amlu probe: writes what the API really offers to the debug log, so open API
-- questions can be answered from one paste instead of guesswork.
-- It lists an object's methods (walking its metatable chain) and calls only
-- parameterless Get*/Is* methods, inside pcall.

local A = AModernLotroUI
local Call = A.SafeCall

local Probe = {}
A.Probe = Probe

local MAX_DEPTH = 12

-- Sorted method names of obj, including inherited ones.
function Probe.Methods(obj)
    local names, seen, visited = {}, {}, {}
    local t, depth = obj, 0
    while type(t) == "table" and not visited[t] and depth < MAX_DEPTH do
        visited[t] = true
        for k, v in pairs(t) do
            if type(k) == "string" and type(v) == "function" and not seen[k] then
                seen[k] = true
                names[#names + 1] = k
            end
        end
        local mt = getmetatable(t)
        t = mt ~= nil and rawget(mt, "__index") or nil
        depth = depth + 1
    end
    table.sort(names)
    return names
end

-- "GetFervor=3, GetStance=1, IsBlockTier1Available=false, ..."
function Probe.Values(obj)
    local parts = {}
    for _, name in ipairs(Probe.Methods(obj)) do
        if name:match("^Get") or name:match("^Is") then
            local ok, v = pcall(obj[name], obj)
            if ok and type(v) ~= "table" and type(v) ~= "userdata" and type(v) ~= "function" then
                parts[#parts + 1] = name .. "=" .. tostring(v)
            end
        end
    end
    return table.concat(parts, ", ")
end

local function EnumName(enum, value)
    if type(enum) ~= "table" then return "?" end
    for k, v in pairs(enum) do
        if v == value then return tostring(k) end
    end
    return "?"
end

local function Describe(log, label, obj)
    if obj == nil then
        log(label .. ": none")
        return
    end
    log(label .. " methods: " .. table.concat(Probe.Methods(obj), " "))
    log(label .. " values: " .. Probe.Values(obj))
end

function Probe.Run()
    local log = function(s) A.Log.Info("Probe", s) end
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    local class = Call(player, "GetClass")
    local okLang, lang = pcall(Turbine.Engine.GetLanguage)
    log("client language: " .. tostring(okLang and lang or "?"))
    log("class: " .. tostring(class) .. " (" .. EnumName(Turbine.Gameplay.Class, class) .. ")")
    Describe(log, "class attributes", Call(player, "GetClassAttributes"))
    local target = Call(player, "GetTarget")
    Describe(log, "target", target)
    if target ~= nil then
        log("target has GetTarget (target-of-target): " .. tostring(type(target.GetTarget) == "function"))
    end
end
