-- Declarative options: tabs of rows, each row describing one setting.
-- The options window draws rows from these descriptions; this file reads and
-- writes the values and applies them, so the window holds no setting logic.
--
-- Row fields:
--   type    "header" | "toggle" | "choice" | "range" | "color" | "button" | "input" | "text"
--   label   locale key
--   scope   "module" (profile.modules[module]), "general" (profile.general),
--           "font" (profile.theme.fonts) or "color" (profile.theme.colors)
--   module  module name for scope "module"
--   key     setting key
--   apply   "apply" (default: re-apply the module), "restart" (recreate the
--           module), "rebuild" (recreate everything: theme, fonts, language)
--   get/set optional functions replacing the default read/write
-- Plus type-specific fields (values/labels for choice, min/max/step for range...).

local A = AModernLotroUI

local Options = {
    tabs = {},
    rebuildPending = false,
}
A.Options = Options

-- rows: a list, or a function returning one (built each time the tab is built).
-- order: tabs are sorted by it, so files can register in any import order.
function Options.AddTab(id, label, rows, order)
    Options.tabs[#Options.tabs + 1] = { id = id, label = label, rows = rows, order = order or 100 }
    table.sort(Options.tabs, function(a, b) return a.order < b.order end)
end

function Options.GetTab(id)
    for _, tab in ipairs(Options.tabs) do
        if tab.id == id then return tab end
    end
    return nil
end

-- The table a row's value lives in (created on demand for theme overrides).
local function Container(row)
    local profile = A.Settings.Get()
    if profile == nil then return nil end
    if row.scope == "general" then
        return profile.general
    elseif row.scope == "font" or row.scope == "color" then
        profile.theme = profile.theme or {}
        local field = row.scope == "font" and "fonts" or "colors"
        profile.theme[field] = profile.theme[field] or {}
        return profile.theme[field]
    end
    return profile.modules[row.module]
end

function Options.Get(row)
    if row.get ~= nil then
        return row.get()
    end
    local c = Container(row)
    local v = c ~= nil and c[row.key] or nil
    if v == nil and row.scope == "color" then
        v = A.Theme.colors[row.key]
    elseif v == nil and row.scope == "font" then
        v = A.Theme.fonts[row.key]
    end
    return v
end

function Options.Set(row, value)
    if row.set ~= nil then
        row.set(value)
    else
        local c = Container(row)
        if c == nil then return end
        c[row.key] = value
    end

    if row.scope == "module" and row.key == "enabled" then
        A.ModuleManager.SetEnabled(row.module, value)
    elseif row.apply == "rebuild" or row.scope == "color" or row.scope == "font" then
        Options.RequestRebuild()
    elseif row.apply == "restart" then
        A.ModuleManager.Stop(row.module)
        A.ModuleManager.Start(row.module)
    elseif row.module ~= nil then
        A.ModuleManager.Apply(row.module)
    end
    if row.onChange ~= nil then
        row.onChange(value)
    end
end

-- Rebuilds are batched: dragging a colour slider fires many changes, and
-- recreating every frame for each one would stutter. The options window
-- flushes pending rebuilds a few times per second.
function Options.RequestRebuild()
    Options.rebuildPending = true
    if Options.onRebuildRequested ~= nil then
        Options.onRebuildRequested()
    end
end

function Options.FlushRebuild()
    if not Options.rebuildPending then return false end
    Options.rebuildPending = false
    A.ModuleManager.RebuildAll()
    return true
end

-- Values a range row can take, as integer steps (scroll bars are integer).
function Options.RangeSteps(row)
    return math.floor((row.max - row.min) / row.step + 0.5)
end

function Options.RangeToStep(row, value)
    local v = A.Layout.Clamp(tonumber(value) or row.min, row.min, row.max)
    return math.floor((v - row.min) / row.step + 0.5)
end

function Options.StepToRange(row, step)
    -- Rounded to the step so 0.1 + 0.2 style float noise never gets saved.
    local v = row.min + step * row.step
    local scale = 1 / row.step
    return math.floor(v * scale + 0.5) / scale
end
