-- Pure aura logic (no UI), so it can be tested offline:
--   which effects a bar shows, in what order, and how debuffs are marked.
--
-- Filters are by effect *name*. Names are localized, so a blacklist made on
-- an English client won't match on a German one; the API offers no stable
-- effect-type id (Effect:GetID() identifies one application, not the kind).

local A = AModernLotroUI
local Call = A.SafeCall

local AuraFilter = {}
A.AuraFilter = AuraFilter

-- Debuff category -> theme colour key and a one-letter tag (so the category
-- is readable without relying on colour).
AuraFilter.CATEGORY = {
    Wound = { color = "debuffWound", tag = "W" },
    Disease = { color = "debuffDisease", tag = "D" },
    Poison = { color = "debuffPoison", tag = "P" },
    Fear = { color = "debuffFear", tag = "F" },
    Corruption = { color = "conOrange", tag = "C" },
}

function AuraFilter.CategoryName(effect)
    local value = Call(effect, "GetCategory")
    local enum = Turbine.Gameplay ~= nil and Turbine.Gameplay.EffectCategory or nil
    if value == nil or enum == nil then return nil end
    for name, v in pairs(enum) do
        if v == value then return name end
    end
    return nil
end

-- Remaining seconds, or nil for effects without a duration.
function AuraFilter.Remaining(effect, now)
    local duration = Call(effect, "GetDuration")
    local start = Call(effect, "GetStartTime")
    if type(duration) ~= "number" or duration <= 0 or type(start) ~= "number" then
        return nil
    end
    return math.max(0, start + duration - now)
end

-- kind: "buffs" or "debuffs"; settings: the bar's settings;
-- filters: profile.auras ({ blacklist = { name = true }, whitelist = ..., useWhitelist }).
function AuraFilter.Accept(effect, kind, settings, filters)
    local isDebuff = Call(effect, "IsDebuff") == true
    if (kind == "debuffs") ~= isDebuff then return false end
    local name = Call(effect, "GetName") or ""
    filters = filters or {}
    if filters.blacklist ~= nil and filters.blacklist[name] then return false end
    if filters.useWhitelist and not (filters.whitelist ~= nil and filters.whitelist[name]) then
        return false
    end
    -- Optionally hide very long buffs (food, traits, etc.): longer than N minutes,
    -- or without a duration at all.
    local maxMinutes = settings ~= nil and settings.maxMinutes or 0
    if kind == "buffs" and maxMinutes ~= nil and maxMinutes > 0 then
        local duration = Call(effect, "GetDuration")
        if type(duration) ~= "number" or duration <= 0 or duration > maxMinutes * 60 then
            return false
        end
    end
    return true
end

-- Effects from an EffectList that pass the filter, shortest remaining first
-- (permanent ones last), so what's about to expire is easiest to find.
function AuraFilter.Collect(list, kind, settings, filters, now)
    local out = {}
    local count = Call(list, "GetCount") or 0
    for i = 1, count do
        local e = Call(list, "Get", i)
        if e ~= nil and AuraFilter.Accept(e, kind, settings, filters) then
            out[#out + 1] = { effect = e, remaining = AuraFilter.Remaining(e, now), index = i }
        end
    end
    table.sort(out, function(a, b)
        local ra, rb = a.remaining or math.huge, b.remaining or math.huge
        if ra ~= rb then return ra < rb end
        return a.index < b.index
    end)
    return out
end
