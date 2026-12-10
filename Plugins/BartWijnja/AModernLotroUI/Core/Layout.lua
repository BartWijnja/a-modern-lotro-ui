-- Positions are stored as fractions of the screen (0..1) so frames stay in the
-- same place after a resolution or UI scale change. Sizes stay in pixels.
-- The pure math functions take the screen size explicitly so they can be tested.

local A = AModernLotroUI

local Layout = {}
A.Layout = Layout

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end
Layout.Clamp = Clamp

function Layout.GetScreenSize()
    local ok, w, h = pcall(function()
        return Turbine.UI.Display.GetWidth(), Turbine.UI.Display.GetHeight()
    end)
    if ok and type(w) == "number" and w > 0 and type(h) == "number" and h > 0 then
        return w, h
    end
    return 1920, 1080
end

-- Pixel position of a frame's top-left corner -> fraction of the free space.
-- Using the free space (screen minus frame size) means 0 = left/top edge and
-- 1 = right/bottom edge for any frame size.
function Layout.ToFraction(px, size, screen)
    local free = screen - size
    if free <= 0 then
        return 0
    end
    return Clamp(px / free, 0, 1)
end

-- Fraction -> pixel position, rounded and clamped so the frame stays on screen.
function Layout.ToPixels(fraction, size, screen)
    local free = screen - size
    if free <= 0 then
        return 0
    end
    return math.floor(Clamp(fraction or 0, 0, 1) * free + 0.5)
end

-- Rounds a pixel value to the nearest multiple of `grid` (snap-to-grid).
function Layout.Snap(px, grid)
    grid = grid or (A.Theme ~= nil and A.Theme.GRID) or 4
    return math.floor(px / grid + 0.5) * grid
end

-- Applies a saved { x, y, width, height } (x/y as fractions) to a control.
function Layout.Apply(control, saved)
    local sw, sh = Layout.GetScreenSize()
    local w = saved.width or control:GetWidth()
    local h = saved.height or control:GetHeight()
    w = math.min(w, sw)
    h = math.min(h, sh)
    control:SetSize(w, h)
    control:SetPosition(Layout.ToPixels(saved.x, w, sw), Layout.ToPixels(saved.y, h, sh))
end

-- Unlock mode ----------------------------------------------------------------
-- Movable frames register here; each implements :SetUnlocked(bool).

Layout.movables = {}
Layout.unlocked = false

function Layout.RegisterMovable(frame)
    Layout.movables[#Layout.movables + 1] = frame
    if Layout.unlocked then
        frame:SetUnlocked(true)
    end
end

function Layout.UnregisterMovable(frame)
    for i = #Layout.movables, 1, -1 do
        if Layout.movables[i] == frame then
            table.remove(Layout.movables, i)
        end
    end
end

-- Frames can be attached below another frame by name (settings.anchor).
function Layout.GetFrame(name)
    for _, frame in ipairs(Layout.movables) do
        if frame.name == name then
            return frame
        end
    end
    return nil
end

-- Re-places every frame attached to `name` (recursively, via their own moves).
function Layout.NotifyMoved(name, depth)
    depth = depth or 0
    if depth > 8 then return end -- guards against an anchor cycle
    for _, frame in ipairs(Layout.movables) do
        local s = frame.settings
        if s ~= nil and s.anchor == name and frame.name ~= name then
            frame:Reposition()
            Layout.NotifyMoved(frame.name, depth + 1)
        end
    end
end

function Layout.SetUnlocked(unlocked)
    Layout.unlocked = unlocked == true
    for _, frame in ipairs(Layout.movables) do
        local ok, err = pcall(frame.SetUnlocked, frame, Layout.unlocked)
        if not ok and A.Log ~= nil then
            A.Log.Error("Layout", "unlock failed: " .. tostring(err))
        end
    end
end

-- Reads a control's position/size back into a saved table.
function Layout.Store(control, saved)
    local sw, sh = Layout.GetScreenSize()
    local w, h = control:GetWidth(), control:GetHeight()
    saved.x = Layout.ToFraction(control:GetLeft(), w, sw)
    saved.y = Layout.ToFraction(control:GetTop(), h, sh)
    saved.width = w
    saved.height = h
end
