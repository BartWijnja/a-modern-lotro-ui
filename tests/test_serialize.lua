local tests = {}

function tests.numbers_round_trip(T, A)
    local S = A.Serialize
    for _, n in ipairs({ 0, 1, -1, 12.5, 0.1, 0.3, 12.34, -0.65, 1e-7, 123456789.125, 2 ^ 40, 1 / 3 }) do
        T.eq(S.ParseNumber(S.NumberToString(n)), n, "round trip " .. tostring(n))
    end
end

function tests.number_to_string_uses_dot(T, A)
    local S = A.Serialize
    T.eq(S.NumberToString(12.5), "12.5")
    T.eq(S.NumberToString(3), "3")
    T.eq(S.NumberToString(-0.25), "-0.25")
end

function tests.parse_accepts_decimal_comma(T, A)
    local S = A.Serialize
    T.eq(S.ParseNumber("12,5"), 12.5)
    T.eq(S.ParseNumber("0,65"), 0.65)
    T.eq(S.ParseNumber("-3,25"), -3.25)
    T.eq(S.ParseNumber("1,5e3"), 1500)
end

function tests.parse_rejects_garbage(T, A)
    local S = A.Serialize
    T.eq(S.ParseNumber(""), nil)
    T.eq(S.ParseNumber("abc"), nil)
    T.eq(S.ParseNumber("1.2.3"), nil)
    T.eq(S.ParseNumber("1e"), nil)
    T.eq(S.ParseNumber("."), nil)
end

function tests.encode_decode_nested_table(T, A)
    local S = A.Serialize
    local data = {
        x = 0.65, name = "Thorin", flag = true, hash = "#tag",
        list = { 10, 20.5, "a" },
        [3] = "three",
    }
    local enc = S.Encode(data)
    T.eq(enc.x, "#n:0.65")
    T.eq(enc.hash, "#s:#tag")
    T.eq(enc["#n:3"], "three")
    T.eq(enc.list["#n:2"], "#n:20.5")

    local dec = S.Decode(enc)
    T.eq(dec.x, 0.65)
    T.eq(dec.name, "Thorin")
    T.eq(dec.flag, true)
    T.eq(dec.hash, "#tag")
    T.eq(dec[3], "three")
    T.eq(dec.list[1], 10)
    T.eq(dec.list[2], 20.5)
    T.eq(dec.list[3], "a")
end

-- What a German client may hand back: our tagged numbers with a comma.
function tests.decode_tagged_comma_numbers(T, A)
    local dec = A.Serialize.Decode({ x = "#n:0,65", ["#n:1"] = "#n:12,5" })
    T.eq(dec.x, 0.65)
    T.eq(dec[1], 12.5)
end

-- If the host OS has a German locale, check that encoding still emits a dot.
function tests.encode_under_german_locale(T, A)
    if os == nil or os.setlocale == nil then return end
    local old = os.setlocale(nil, "numeric")
    local set = os.setlocale("de_DE.UTF-8", "numeric") or os.setlocale("German_Germany", "numeric")
        or os.setlocale("de_DE", "numeric")
    if not set then return end -- locale not installed; nothing to check
    local ok, err = pcall(function()
        T.eq(A.Serialize.NumberToString(12.5), "12.5")
        T.eq(A.Serialize.ParseNumber("12.5"), 12.5)
        T.eq(A.Serialize.ParseNumber("12,5"), 12.5)
    end)
    os.setlocale(old, "numeric")
    if not ok then error(err, 0) end
end

function tests.functions_are_dropped(T, A)
    local enc = A.Serialize.Encode({ f = function() end, k = 1 })
    T.eq(enc.f, nil)
    T.eq(enc.k, "#n:1")
end

return tests
