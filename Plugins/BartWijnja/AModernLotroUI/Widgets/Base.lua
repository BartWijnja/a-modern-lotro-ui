-- Small helpers shared by all widgets: plain colored boxes and themed labels.
-- Every control created here ignores the mouse, so frames never block clicks
-- on the game world unless a widget explicitly turns the mouse back on.

local A = AModernLotroUI
local Theme = A.Theme

local Widgets = {}
A.Widgets = Widgets

-- Calls control:method(...) only if this client has that method.
function Widgets.Try(control, method, ...)
    local fn = control ~= nil and control[method] or nil
    if fn ~= nil then
        return fn(control, ...)
    end
end

function Widgets.Box(parent, colorName, alpha)
    local c = Turbine.UI.Control()
    c:SetParent(parent)
    c:SetMouseVisible(false)
    if colorName ~= nil then
        c:SetBackColor(Theme.Color(colorName, alpha))
    end
    return c
end

-- A control showing one of the generated alpha textures on top of its parent.
-- The textures are colourless light/shade, so the parent's theme colour shows
-- through. Alpha blending needs the Overlay blend mode in Turbine.
function Widgets.Overlay(parent, textureName)
    local c = Turbine.UI.Control()
    c:SetParent(parent)
    c:SetMouseVisible(false)
    if textureName ~= nil then
        local blend = Turbine.UI.BlendMode
        if blend ~= nil and blend.Overlay ~= nil then
            Widgets.Try(c, "SetBlendMode", blend.Overlay)
        end
        Widgets.Try(c, "SetBackground", Theme.Texture(textureName))
    end
    return c
end

-- align: a Turbine.UI.ContentAlignment member name, e.g. "MiddleLeft".
function Widgets.Label(parent, fontRole, colorName, align)
    local l = Turbine.UI.Label()
    l:SetParent(parent)
    l:SetMouseVisible(false)
    local font = Theme.Font(fontRole)
    if font ~= nil then
        l:SetFont(font)
    end
    l:SetForeColor(Theme.Color(colorName or "text"))
    local alignments = Turbine.UI.ContentAlignment
    if alignments ~= nil and alignments[align or "MiddleLeft"] ~= nil then
        l:SetTextAlignment(alignments[align or "MiddleLeft"])
    end
    -- A thin dark outline keeps numbers readable over bright bars.
    local styles = Turbine.UI.FontStyle
    if styles ~= nil and styles.Outline ~= nil then
        Widgets.Try(l, "SetFontStyle", styles.Outline)
        Widgets.Try(l, "SetOutlineColor", Theme.Color("shadow"))
    end
    return l
end

function Widgets.SetLabelColor(label, colorName)
    label:SetForeColor(Theme.Color(colorName))
end
