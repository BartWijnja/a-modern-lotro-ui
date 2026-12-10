local tests = {}

function tests.english_by_default(T, A)
    A.Locale.Detect()
    T.eq(A.Locale.current, "en")
    T.eq(A.L["DebugClear"], "Clear")
end

function tests.detects_german(T, A)
    Turbine.Engine.GetLanguage = function() return Turbine.Language.German end
    A.Locale.Detect()
    T.eq(A.Locale.current, "de")
    T.eq(A.L["DebugClear"], "Leeren")
end

function tests.falls_back_to_english_then_key(T, A)
    A.Locale.Register("de", { OnlyEnglish = nil })
    A.Locale.Register("en", { OnlyEnglish = "english" })
    A.Locale.current = "de"
    T.eq(A.L["OnlyEnglish"], "english")
    T.eq(A.L["NoSuchKey"], "NoSuchKey")
end

function tests.setting_overrides_detection(T, A)
    A.Locale.Detect()
    A.Locale.ApplySetting("fr")
    T.eq(A.Locale.current, "fr")
    A.Locale.ApplySetting("auto")
    T.eq(A.Locale.current, "en")
    A.Locale.ApplySetting("xx")
    T.eq(A.Locale.current, "en")
end

function tests.format_with_arguments(T, A)
    T.eq(A.L.Format("VersionMessage", "1.2.3"), "A Modern LOTRO UI version 1.2.3.")
    -- A bad translation must not throw.
    A.Locale.Register("en", { Broken = "%d items" })
    T.eq(A.L.Format("Broken", "x"), "%d items")
end

function tests.detect_survives_missing_api(T, A)
    Turbine.Engine.GetLanguage = nil
    T.eq(A.Locale.Detect(), "en")
end

function tests.every_language_has_every_english_key(T, A)
    for _, lang in ipairs({ "de", "fr" }) do
        for key in pairs(A.Locale.strings.en) do
            T.ok(A.Locale.strings[lang][key] ~= nil, lang .. " is missing " .. key)
        end
    end
end

return tests
