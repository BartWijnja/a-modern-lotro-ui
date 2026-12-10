local tests = {}

function tests.short_numbers(T, A)
    local S = A.Format.Short
    T.eq(S(0), "0")
    T.eq(S(9876), "9876")
    T.eq(S(12345), "12.3k")
    T.eq(S(15000), "15k")
    T.eq(S(99949), "99.9k")
    T.eq(S(99950), "100k")
    T.eq(S(123456), "123k")
    T.eq(S(999499), "999k")
    T.eq(S(999500), "1M")
    T.eq(S(1234567), "1.2M")
    T.eq(S(12345678), "12M")
    T.eq(S(-12345), "-12.3k")
    T.eq(S(nil), "?")
end

function tests.decimal_separator_follows_language(T, A)
    A.Locale.current = "de"
    T.eq(A.Format.Short(12345), "12,3k")
    A.Locale.current = "en"
    T.eq(A.Format.Short(12345), "12.3k")
end

function tests.percent(T, A)
    T.eq(A.Format.Percent(50, 200), "25%")
    T.eq(A.Format.Percent(1, 3), "33%")
    T.eq(A.Format.Percent(5, 0), "0%")
    T.eq(A.Format.Percent(nil, 10), "0%")
end

function tests.bar_modes(T, A)
    local B = A.Format.Bar
    T.eq(B(12345, 15000), "12.3k / 15k")
    T.eq(B(12345, 15000, "percent"), "82%")
    T.eq(B(12345, 15000, "current"), "12.3k")
    T.eq(B(12345, 15000, "both"), "12.3k / 15k  82%")
end

function tests.con_colors(T, A)
    local C = A.Format.ConColorKey
    T.eq(C(150, 150), "conWhite")
    T.eq(C(151, 150), "conYellow")
    T.eq(C(153, 150), "conOrange")
    T.eq(C(155, 150), "conRed")
    T.eq(C(160, 150), "conPurple")
    T.eq(C(148, 150), "conBlue")
    T.eq(C(145, 150), "conGreen")
    T.eq(C(100, 150), "conGrey")
    T.eq(C(nil, 150), "text")
end

function tests.probe_lists_inherited_methods(T, A)
    local Base = { GetStance = function() return 2 end }
    Base.__index = Base
    local Child = setmetatable({ GetFervor = function() return 4 end, IsBroken = function() error("x") end }, Base)
    Child.__index = Child
    local obj = setmetatable({}, Child)
    local names = table.concat(A.Probe.Methods(obj), " ")
    T.eq(names, "GetFervor GetStance IsBroken")
    T.eq(A.Probe.Values(obj), "GetFervor=4, GetStance=2")
end

function tests.decimal(T, A)
    local D = A.Format.Decimal
    T.eq(D(1.25, 2), "1.25")
    T.eq(D(1.005, 1), "1.0")
    T.eq(D(0.5, 0), "1")
    T.eq(D(-2.5, 1), "-2.5")
    T.eq(D(100, 0), "100")
    A.Locale.current = "fr"
    T.eq(D(1.25, 2), "1,25")
end

return tests
