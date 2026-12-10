local tests = {}

function tests.fraction_round_trip(T, A)
    local Lay = A.Layout
    for _, px in ipairs({ 0, 1, 300, 1399, 1400 }) do
        local f = Lay.ToFraction(px, 520, 1920)
        T.eq(Lay.ToPixels(f, 520, 1920), px, "px " .. px)
    end
end

function tests.edges_map_to_0_and_1(T, A)
    T.eq(A.Layout.ToFraction(0, 100, 1000), 0)
    T.eq(A.Layout.ToFraction(900, 100, 1000), 1)
end

function tests.positions_stay_on_screen(T, A)
    T.eq(A.Layout.ToFraction(5000, 100, 1000), 1)
    T.eq(A.Layout.ToFraction(-50, 100, 1000), 0)
    T.eq(A.Layout.ToPixels(1.5, 100, 1000), 900)
    T.eq(A.Layout.ToPixels(nil, 100, 1000), 0)
end

function tests.frame_larger_than_screen(T, A)
    T.eq(A.Layout.ToFraction(10, 2000, 1000), 0)
    T.eq(A.Layout.ToPixels(0.5, 2000, 1000), 0)
end

function tests.position_scales_with_resolution(T, A)
    local f = A.Layout.ToFraction(700, 520, 1920) -- centre-ish on 1080p
    T.eq(A.Layout.ToPixels(f, 520, 2560), 1020)
end

function tests.snap_to_grid(T, A)
    T.eq(A.Layout.Snap(9), 8)
    T.eq(A.Layout.Snap(10), 12)
    T.eq(A.Layout.Snap(17, 8), 16)
end

return tests
