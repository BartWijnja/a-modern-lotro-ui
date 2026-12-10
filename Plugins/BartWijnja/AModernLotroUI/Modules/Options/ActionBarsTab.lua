-- Options tab "Action bars": per bar on/off, slots, columns, size, spacing,
-- visibility, scale, opacity and "clear all slots". Bar settings live in a
-- list (settings.bars[i]), so rows read and write through get/set.

local A = AModernLotroUI
local L = A.L
local Options = A.Options

local function Percent(v) return A.Format.Decimal(v * 100, 0) .. "%" end
local function Times(v) return A.Format.Decimal(v, 2) .. "x" end

local function Bar(i)
    return A.Settings.Get().modules.ActionBars.bars[i]
end

local function BarRow(i, def)
    def.module = "ActionBars"
    def.get = function() return Bar(i)[def.key] end
    def.set = function(v) Bar(i)[def.key] = v end
    return def
end

local function Range(i, key, label, min, max, step)
    return BarRow(i, { type = "range", label = label, key = key, min = min, max = max, step = step })
end

local function Rows()
    local rows = {
        { type = "header", label = "OptActionBars" },
        { type = "text", label = "OptActionBarsHelp", height = 52 },
    }
    for i = 1, A.Modules.ActionBars.MAX do
        rows[#rows + 1] = { type = "header", caption = L.Format("ActionBarName", i) }
        rows[#rows + 1] = BarRow(i, { type = "toggle", label = "OptEnabled", key = "enabled" })
        rows[#rows + 1] = Range(i, "slots", "OptSlots", 1, 24, 1)
        rows[#rows + 1] = Range(i, "columns", "OptColumns", 1, 24, 1)
        rows[#rows + 1] = Range(i, "size", "OptSlotSize", 24, 64, 2)
        rows[#rows + 1] = Range(i, "spacing", "OptSpacing", 0, 12, 1)
        rows[#rows + 1] = BarRow(i, { type = "choice", label = "OptVisibility", key = "visibility",
            values = { "always", "combat", "hover" },
            labels = { "VisAlways", "VisCombat", "VisHover" } })
        rows[#rows + 1] = BarRow(i, { type = "range", label = "OptScale", key = "scale",
            min = 0.5, max = 2, step = 0.05, format = Times })
        rows[#rows + 1] = BarRow(i, { type = "range", label = "OptOpacity", key = "opacity",
            min = 0.2, max = 1, step = 0.05, format = Percent })
        rows[#rows + 1] = { type = "button", label = "OptClearBar", confirm = true,
            onClick = function() A.Modules.ActionBars:ClearBar(i) end }
    end
    return rows
end

Options.AddTab("actionbars", "TabActionBars", Rows, 36)
