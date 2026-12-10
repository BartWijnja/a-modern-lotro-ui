local tests = {}

function tests.keeps_last_200_lines(T, A)
    for i = 1, 250 do A.Log.Info("Test", "line " .. i) end
    local lines = A.Log.GetLines()
    T.eq(#lines, 200)
    T.ok(lines[1]:find("line 51", 1, true) ~= nil, lines[1])
end

function tests.timestamp_format(T, A)
    T.eq(A.Log.Timestamp(0), "[00:00.0]")
    T.eq(A.Log.Timestamp(75.25), "[01:15.3]")
    T.eq(A.Log.Timestamp(59.96), "[01:00.0]")
end

function tests.errors_go_to_chat_info_does_not(T, A, env)
    A.Log.Info("Test", "quiet")
    T.eq(#env.chat, 0)
    A.Log.Error("Test", "loud")
    T.eq(#env.chat, 1)
end

function tests.debug_to_chat_only_when_verbose(T, A, env)
    A.Log.Debug("Test", "a")
    T.eq(#env.chat, 0)
    A.Log.SetVerbose(true)
    A.Log.Debug("Test", "b")
    T.eq(#env.chat, 1)
end

function tests.broken_listener_does_not_break_logging(T, A)
    A.Log.AddListener(function() error("bad listener") end)
    A.Log.Info("Test", "still works")
    T.eq(#A.Log.GetLines(), 1)
end

return tests
