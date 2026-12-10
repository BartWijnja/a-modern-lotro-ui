local tests = {}

-- Turbine calls a table of handlers one by one; mimic that.
local function Fire(object, event, ...)
    local h = object[event]
    if type(h) == "function" then
        h(object, ...)
    elseif type(h) == "table" then
        for _, fn in ipairs(h) do fn(object, ...) end
    end
end

function tests.keeps_existing_foreign_handler(T, A)
    local obj, calls = {}, {}
    obj.Changed = function() calls[#calls + 1] = "other plugin" end
    A.Callbacks.Add(obj, "Changed", function() calls[#calls + 1] = "us" end, "Test")
    Fire(obj, "Changed")
    T.eq(#calls, 2)
    T.eq(calls[1], "other plugin")
end

function tests.remove_all_restores_foreign_handler(T, A)
    local obj = {}
    local foreign = function() end
    obj.Changed = foreign
    A.Callbacks.Add(obj, "Changed", function() end, "Test")
    A.Callbacks.Add(obj, "Changed", function() end, "Test")
    A.Callbacks.RemoveAll()
    T.eq(obj.Changed, foreign)
    T.eq(A.Callbacks.Count(), 0)
end

function tests.remove_single_handler(T, A)
    local obj, n = {}, 0
    local fn = function() n = n + 1 end
    A.Callbacks.Add(obj, "E", fn, "Test")
    A.Callbacks.Remove(obj, "E", fn)
    Fire(obj, "E")
    T.eq(n, 0)
    T.eq(obj.E, nil)
end

function tests.errors_are_caught_and_logged(T, A)
    local obj, after = {}, false
    A.Callbacks.Add(obj, "E", function() error("kaboom") end, "Broken")
    A.Callbacks.Add(obj, "E", function() after = true end, "Fine")
    Fire(obj, "E")
    T.ok(after, "second handler still ran")
    local last = A.Log.GetLines()[#A.Log.GetLines()]
    T.ok(last:find("ERROR Broken", 1, true) ~= nil, "logged with module name: " .. last)
end

function tests.remove_all_by_owner(T, A)
    local obj = {}
    A.Callbacks.Add(obj, "E", function() end, "One")
    A.Callbacks.Add(obj, "E", function() end, "Two")
    A.Callbacks.RemoveAll("One")
    T.eq(A.Callbacks.Count("One"), 0)
    T.eq(A.Callbacks.Count("Two"), 1)
    T.eq(type(obj.E), "function")
end

function tests.nil_object_is_harmless(T, A)
    T.eq(A.Callbacks.Add(nil, "E", function() end, "Test"), nil)
end

return tests
