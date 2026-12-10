-- Options tabs for Phase 4: "Auras" (three aura bars + name filters) and
-- "Cooldowns" (pick skills to track). Both are built from functions because
-- their rows depend on data (filter lists, trained skills).

local A = AModernLotroUI
local L = A.L
local Options = A.Options

local AURA_MODULES = { "PlayerBuffs", "PlayerDebuffs", "TargetDebuffs" }

local function Percent(v) return A.Format.Decimal(v * 100, 0) .. "%" end
local function Times(v) return A.Format.Decimal(v, 2) .. "x" end

local function Filters()
    return A.Settings.Get().auras
end

-- Filters affect every bar; re-apply them all and redraw this tab.
local function FiltersChanged()
    for _, name in ipairs(AURA_MODULES) do A.ModuleManager.Apply(name) end
    A.Modules.Options:InvalidateTab("auras")
end

local function SortedNames(set)
    local names = {}
    for name in pairs(set or {}) do names[#names + 1] = name end
    table.sort(names)
    return names
end

local function BarRows(module, header, isBuffs)
    local rows = {
        { type = "header", label = header },
        { type = "toggle", label = "OptEnabled", scope = "module", module = module, key = "enabled" },
        { type = "range", label = "OptScale", scope = "module", module = module, key = "scale",
          min = 0.5, max = 2, step = 0.05, format = Times },
        { type = "range", label = "OptOpacity", scope = "module", module = module, key = "opacity",
          min = 0.2, max = 1, step = 0.05, format = Percent },
        { type = "range", label = "OptIconSize", scope = "module", module = module, key = "iconSize",
          min = 20, max = 64, step = 2 },
        { type = "range", label = "OptColumns", scope = "module", module = module, key = "columns",
          min = 1, max = 20, step = 1 },
    }
    if isBuffs then
        rows[#rows + 1] = { type = "range", label = "OptMaxMinutes", scope = "module", module = module,
            key = "maxMinutes", min = 0, max = 120, step = 5,
            format = function(v) return v == 0 and L["ShowAll"] or A.Format.Decimal(v, 0) .. " min" end }
    end
    return rows
end

local function NameList(rows, set, emptyLabel, removeLabel)
    local names = SortedNames(set)
    if #names == 0 then
        rows[#rows + 1] = { type = "text", label = emptyLabel }
    end
    for _, name in ipairs(names) do
        rows[#rows + 1] = { type = "button", caption = L.Format(removeLabel, name), width = 320,
            onClick = function()
                set[name] = nil
                FiltersChanged()
            end }
    end
end

local function AuraRows()
    local rows = {}
    for _, r in ipairs(BarRows("PlayerBuffs", "OptPlayerBuffs", true)) do rows[#rows + 1] = r end
    for _, r in ipairs(BarRows("PlayerDebuffs", "OptPlayerDebuffs", false)) do rows[#rows + 1] = r end
    for _, r in ipairs(BarRows("TargetDebuffs", "OptTargetDebuffs", false)) do rows[#rows + 1] = r end

    local f = Filters()
    rows[#rows + 1] = { type = "header", label = "OptAuraFilters" }
    rows[#rows + 1] = { type = "text", label = "OptAuraFiltersHelp", height = 52 }
    rows[#rows + 1] = { type = "input", label = "OptHideAura", button = "OptAdd", onSubmit = function(text)
            local name = A.Settings.CleanName(text)
            if name == nil then return false end
            f.blacklist[name] = true
            FiltersChanged()
            return true
        end }
    NameList(rows, f.blacklist, "OptNoHidden", "OptShowAgain")

    rows[#rows + 1] = { type = "toggle", label = "OptUseWhitelist",
        get = function() return f.useWhitelist == true end,
        set = function(v) f.useWhitelist = v; FiltersChanged() end }
    rows[#rows + 1] = { type = "input", label = "OptAlwaysShow", button = "OptAdd", onSubmit = function(text)
            local name = A.Settings.CleanName(text)
            if name == nil then return false end
            f.whitelist[name] = true
            FiltersChanged()
            return true
        end }
    NameList(rows, f.whitelist, "OptNoWhitelist", "OptRemoveName")
    return rows
end

local function CooldownRows()
    local s = A.Settings.Get().modules.Cooldowns
    s.skills = s.skills or {}
    local rows = {
        { type = "header", label = "OptCooldowns" },
        { type = "toggle", label = "OptEnabled", scope = "module", module = "Cooldowns", key = "enabled" },
        { type = "toggle", label = "OptOnlyCooling", scope = "module", module = "Cooldowns", key = "onlyCooling" },
        { type = "range", label = "OptIconSize", scope = "module", module = "Cooldowns", key = "iconSize",
          min = 24, max = 64, step = 2 },
        { type = "range", label = "OptColumns", scope = "module", module = "Cooldowns", key = "columns",
          min = 1, max = 20, step = 1 },
        { type = "range", label = "OptScale", scope = "module", module = "Cooldowns", key = "scale",
          min = 0.5, max = 2, step = 0.05, format = Times },
        { type = "header", label = "OptPickSkills" },
        { type = "text", label = "OptPickSkillsHelp", height = 36 },
    }
    local skills = A.Modules.Cooldowns.TrainedSkills()
    if #skills == 0 then
        rows[#rows + 1] = { type = "text", label = "OptNoSkills" }
    end
    for _, t in ipairs(skills) do
        rows[#rows + 1] = { type = "toggle", caption = t.name, module = "Cooldowns",
            get = function() return s.skills[t.name] == true end,
            set = function(v) s.skills[t.name] = v or nil end }
    end
    return rows
end

Options.AddTab("auras", "TabAuras", AuraRows, 32)
Options.AddTab("cooldowns", "TabCooldowns", CooldownRows, 34)
