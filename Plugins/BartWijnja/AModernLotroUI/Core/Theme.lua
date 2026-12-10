-- Theme: every color, font and spacing value lives here so players can change
-- them in one place (overrides come from the profile's `theme` table).
-- Colors are { r, g, b, a } with components in 0..1.

local A = AModernLotroUI

local Theme = {
    GRID = 4, -- base spacing unit in pixels; use Theme.Space(n) for n units

    defaults = {
        colors = {
            background = { 0.09, 0.065, 0.045, 0.94 },  -- deep brown
            panel = { 0.16, 0.12, 0.08, 0.94 },         -- dark parchment
            border = { 0.62, 0.50, 0.28, 1 },           -- bronze trim
            accent = { 0.82, 0.68, 0.36, 1 },           -- gold
            text = { 0.93, 0.88, 0.76, 1 },
            textDim = { 0.66, 0.60, 0.50, 1 },
            morale = { 0.62, 0.09, 0.08, 1 },           -- deep red
            power = { 0.16, 0.36, 0.76, 1 },            -- blue
            track = { 0.05, 0.035, 0.025, 0.95 },       -- empty part of a bar
            highlight = { 1, 1, 1, 0.10 },              -- soft sheen on bar fills
            shadow = { 0, 0, 0, 1 },                    -- text outline
            combat = { 0.78, 0.16, 0.12, 1 },           -- frame trim while in combat
            pipEmpty = { 0.18, 0.14, 0.10, 1 },
            fervour = { 0.86, 0.42, 0.12, 1 },          -- Champion
            guardianResponse = { 0.95, 0.80, 0.30, 1 }, -- Guardian block/parry
            responseGlow = { 0.95, 0.80, 0.30, 0.35 },
            conGrey = { 0.60, 0.60, 0.60, 1 },
            conGreen = { 0.40, 0.80, 0.35, 1 },
            conBlue = { 0.45, 0.65, 1.00, 1 },
            conWhite = { 0.95, 0.95, 0.95, 1 },
            conYellow = { 1.00, 0.90, 0.30, 1 },
            conOrange = { 1.00, 0.60, 0.20, 1 },
            conRed = { 1.00, 0.30, 0.25, 1 },
            conPurple = { 0.80, 0.45, 1.00, 1 },
        },
        -- Names of Turbine.UI.Lotro.Font members. Looked up defensively, so a
        -- font missing from the client falls back instead of erroring.
        fonts = {
            title = "TrajanPro16",
            name = "TrajanPro14",
            body = "Verdana14",
            small = "Verdana12",
            number = "Verdana14",
            numberSmall = "Verdana12",
            mono = "Verdana12",
        },
    },
}
A.Theme = Theme

Theme.colors = {}
Theme.fonts = {}

local FALLBACK_FONT = "Verdana14"
local colorCache = {}

local function CopyInto(target, source)
    for k, v in pairs(source) do
        if type(v) == "table" then
            local t = {}
            for i, x in pairs(v) do t[i] = x end
            target[k] = t
        else
            target[k] = v
        end
    end
end

-- Resets to defaults, then applies a profile's overrides ({ colors=..., fonts=... }).
function Theme.ApplyOverrides(overrides)
    Theme.colors = {}
    Theme.fonts = {}
    colorCache = {}
    CopyInto(Theme.colors, Theme.defaults.colors)
    CopyInto(Theme.fonts, Theme.defaults.fonts)
    if type(overrides) == "table" then
        if type(overrides.colors) == "table" then CopyInto(Theme.colors, overrides.colors) end
        if type(overrides.fonts) == "table" then CopyInto(Theme.fonts, overrides.fonts) end
    end
end

function Theme.Space(n)
    return (n or 1) * Theme.GRID
end

-- Returns a Turbine.UI.Color for a theme color name (cached).
function Theme.Color(name, alphaOverride)
    local c = Theme.colors[name] or Theme.defaults.colors[name] or { 1, 0, 1, 1 }
    local a = alphaOverride or c[4] or 1
    local key = name .. "@" .. a
    local cached = colorCache[key]
    if cached == nil then
        cached = Turbine.UI.Color(a, c[1], c[2], c[3])
        colorCache[key] = cached
    end
    return cached
end

-- Returns a Turbine.UI.Lotro.Font value for a theme font role.
function Theme.Font(role)
    local fontTable = Turbine.UI.Lotro ~= nil and Turbine.UI.Lotro.Font or nil
    if fontTable == nil then
        return nil
    end
    local name = Theme.fonts[role] or Theme.defaults.fonts[role] or FALLBACK_FONT
    return fontTable[name] or fontTable[FALLBACK_FONT]
end

Theme.ApplyOverrides(nil)
