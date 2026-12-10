-- Multi-handler event helper.
--
-- Turbine events are single-slot fields: `obj.Event = fn` replaces whatever was
-- there, including other plugins' handlers. Turbine also accepts a *table* of
-- functions in that slot and calls each one, which is the community-standard way
-- to share an event. We use that, wrap every handler in pcall so one bug can't
-- break the UI, and remember every registration so Unload can remove them all.

local A = AModernLotroUI

local Callbacks = {
    registry = {}, -- list of { object, event, wrapped, owner, fn }
}
A.Callbacks = Callbacks

local function Wrap(fn, owner, event)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok and A.Log ~= nil then
            A.Log.Error(owner or "?", "error in " .. tostring(event) .. ": " .. tostring(err))
        end
    end
end

local function Attach(object, event, handler)
    local current = object[event]
    if current == nil then
        object[event] = handler
    elseif type(current) == "table" then
        table.insert(current, handler)
    else
        object[event] = { current, handler }
    end
end

local function Detach(object, event, handler)
    local current = object[event]
    if current == handler then
        object[event] = nil
    elseif type(current) == "table" then
        for i = #current, 1, -1 do
            if current[i] == handler then
                table.remove(current, i)
            end
        end
        if #current == 0 then
            object[event] = nil
        elseif #current == 1 then
            object[event] = current[1]
        end
    end
end

-- Adds fn as a handler of object[event]. `owner` is a module name used for
-- error messages and for RemoveAll(owner). Returns the wrapped handler.
function Callbacks.Add(object, event, fn, owner)
    if object == nil then
        if A.Log ~= nil then
            A.Log.Warn(owner or "?", "AddCallback on nil object for " .. tostring(event))
        end
        return nil
    end
    local wrapped = Wrap(fn, owner, event)
    Attach(object, event, wrapped)
    table.insert(Callbacks.registry, {
        object = object, event = event, wrapped = wrapped, owner = owner, fn = fn,
    })
    return wrapped
end

-- Removes a handler previously added with Add (pass the original fn).
function Callbacks.Remove(object, event, fn)
    local reg = Callbacks.registry
    for i = #reg, 1, -1 do
        local r = reg[i]
        if r.object == object and r.event == event and (r.fn == fn or r.wrapped == fn) then
            Detach(object, event, r.wrapped)
            table.remove(reg, i)
        end
    end
end

-- Removes every handler (or only those of one owner).
function Callbacks.RemoveAll(owner)
    local reg = Callbacks.registry
    for i = #reg, 1, -1 do
        local r = reg[i]
        if owner == nil or r.owner == owner then
            Detach(r.object, r.event, r.wrapped)
            table.remove(reg, i)
        end
    end
end

function Callbacks.Count(owner)
    local n = 0
    for _, r in ipairs(Callbacks.registry) do
        if owner == nil or r.owner == owner then
            n = n + 1
        end
    end
    return n
end

-- Calls obj:method(...) if obj and the method exist; returns nil on any error.
-- Game objects can vanish or be half-initialised (loading screens, a target
-- that just died), so data reads go through this.
function A.SafeCall(obj, method, ...)
    if obj == nil then return nil end
    local fn = obj[method]
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, obj, ...)
    if ok then return v end
    return nil
end

-- Short aliases matching the names in the project brief.
A.AddCallback = Callbacks.Add
A.RemoveCallback = Callbacks.Remove
