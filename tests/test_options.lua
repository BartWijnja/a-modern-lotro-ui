-- Phase 2: options window, option rows and profile management against the fake client.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local function Attrs()
    return { GetFervor = function() return 0 end, GetStance = function() return 0 end }
end

local function Load()
    local state = Fake.Install({ attrs = Attrs() })
    return state, Fake.LoadPlugin()
end

local function Row(A, tabId, predicate)
    local tab = A.Options.GetTab(tabId)
    local rows = type(tab.rows) == "function" and tab.rows() or tab.rows
    for _, row in ipairs(rows) do
        if predicate(row) then return row end
    end
    error("row not found in " .. tabId)
end

local function ByKey(module, key)
    return function(r) return r.module == module and r.key == key end
end

local function ByLabel(label)
    return function(r) return r.label == label end
end

function tests.options_window_opens_with_ordered_tabs(T)
    local state, A = Load()
    state.commands["amlu;modernui"]:Execute("amlu", "options")
    local ow = A.Modules.Options
    T.ok(ow.window ~= nil and ow.window:IsVisible(), "window open")
    local ids = {}
    for _, tab in ipairs(A.Options.tabs) do ids[#ids + 1] = tab.id end
    local order = table.concat(ids, ",")
    T.eq(ids[1], "general", order)
    T.eq(ids[#ids], "about", order)
    T.eq(ids[#ids - 1], "profiles", order)
    T.ok(order:find("unitframes,group,classresources", 1, true) ~= nil, order)
    for i = 1, #A.Options.tabs do ow:ShowTab(i) end -- builds every tab
    NoErrors(T, A)
end

function tests.toggle_module_off_and_on(T)
    local _, A = Load()
    local row = Row(A, "unitframes", ByKey("PlayerFrame", "enabled"))
    A.Options.Set(row, false)
    T.eq(A.Modules.PlayerFrame.view, nil, "player frame gone")
    T.eq(A.Settings.Get().modules.PlayerFrame.enabled, false)
    A.Options.Set(row, true)
    T.ok(A.Modules.PlayerFrame.view ~= nil, "player frame back")
    NoErrors(T, A)
end

function tests.scale_opacity_and_width_apply(T)
    local _, A = Load()
    A.Options.Set(Row(A, "unitframes", ByKey("PlayerFrame", "scale")), 1.5)
    A.Options.Set(Row(A, "unitframes", ByKey("PlayerFrame", "width")), 300)
    local frame = A.Modules.PlayerFrame.view.frame
    T.eq(frame.scale, 1.5)
    local _, _, w = frame:GetRect()
    T.eq(w, 300 * 1.5)
    -- Attached class resources follow the scaled player frame.
    local px, py, _, ph = frame:GetRect()
    local cx, cy = A.Modules.ClassResources.frame:GetRect()
    T.eq(cx, px)
    T.ok(math.abs(cy - (py + ph + 4)) <= 1, "still attached below")
    NoErrors(T, A)
end

function tests.class_resources_width_restarts_module(T)
    local _, A = Load()
    local before = A.Modules.ClassResources.frame
    A.Options.Set(Row(A, "classresources", ByKey("ClassResources", "width")), 320)
    T.ok(A.Modules.ClassResources.frame ~= before, "recreated")
    T.ok(A.Modules.ClassResources.handler ~= nil, "handler re-attached")
    NoErrors(T, A)
end

function tests.detach_keeps_position(T)
    local _, A = Load()
    local row = Row(A, "classresources", ByLabel("OptAttach"))
    local x0, y0 = A.Modules.ClassResources.frame:GetRect()
    A.Options.Set(row, false)
    T.eq(A.Settings.Get().modules.ClassResources.anchor, false)
    local x1, y1 = A.Modules.ClassResources.frame:GetRect()
    T.ok(math.abs(x1 - x0) <= 1 and math.abs(y1 - y0) <= 1, "did not jump")
    A.Options.Set(row, true)
    T.eq(A.Settings.Get().modules.ClassResources.anchor, "PlayerFrame")
end

function tests.colour_change_is_batched_then_rebuilds(T)
    local _, A = Load()
    local row = Row(A, "general", function(r) return r.scope == "color" and r.key == "morale" end)
    local before = A.Modules.PlayerFrame.view
    A.Options.Set(row, { 0.2, 0.8, 0.2, 1 })
    T.eq(A.Modules.PlayerFrame.view, before, "not rebuilt yet")
    T.ok(A.Options.FlushRebuild(), "flush rebuilt")
    T.ok(A.Modules.PlayerFrame.view ~= before, "frames recreated")
    T.eq(A.Theme.colors.morale[2], 0.8)
    T.eq(A.Settings.Get().theme.colors.morale[1], 0.2, "saved in the profile")
    NoErrors(T, A)
end

function tests.language_change_relabels_window(T)
    local state, A = Load()
    A.Modules.Options:SetVisible(true)
    A.Options.Set(Row(A, "general", ByLabel("OptLanguage")), "de")
    state.time = state.time + 1
    Fake.Fire(A.Modules.Options.window, "Update")
    T.eq(A.Modules.Options.window:GetText(), "A Modern LOTRO UI: Optionen")
    T.eq(A.Modules.PlayerFrame.view.morale.text:GetText(), "12,3k / 15k", "German decimal comma")
    NoErrors(T, A)
end

function tests.toggle_row_writes_setting(T)
    local _, A = Load()
    local row = A.Widgets.OptionRows.Build(Row(A, "unitframes", ByKey("TargetFrame", "enabled")), 400, "Test")
    row.Refresh()
    local box = Fake.Find(row.control, function(c) return c.IsChecked ~= nil and c._text ~= nil end)
    T.eq(box:IsChecked(), true)
    box:SetChecked(false)
    Fake.Fire(box, "CheckedChanged")
    T.eq(A.Settings.Get().modules.TargetFrame.enabled, false)
    NoErrors(T, A)
end

function tests.choice_row_opens_dropdown_and_picks(T)
    local state, A = Load()
    local def = Row(A, "unitframes", ByKey("PlayerFrame", "textFormat"))
    local row = A.Widgets.OptionRows.Build(def, 400, "Test")
    row.Refresh()
    local button = Fake.Find(row.control, function(c) return c._text == "12.3k / 15k" end)
    T.ok(button ~= nil, "shows current value")
    Fake.Fire(button, "Click")
    local dd = A.Widgets.Dropdown
    T.ok(dd.IsOpen(), "dropdown open")
    T.ok(dd.current.window:IsVisible())
    local label = Fake.Find(dd.current.content, function(c) return c._text == "82%" end)
    T.ok(label ~= nil, "option listed")
    -- Losing focus straight after opening must not close it.
    Fake.Fire(dd.current.window, "Deactivated")
    T.ok(dd.IsOpen(), "still open right after opening")
    Fake.Fire(label:GetParent(), "MouseClick")
    T.eq(dd.IsOpen(), false, "closed after picking")
    T.eq(A.Settings.Get().modules.PlayerFrame.textFormat, "percent")
    T.eq(A.Modules.PlayerFrame.view.morale.text:GetText(), "82%")
    T.eq(button:GetText(), "82%", "button shows the new value")

    Fake.Fire(button, "Click")
    state.time = state.time + 1
    Fake.Fire(dd.current.window, "Deactivated")
    T.eq(dd.IsOpen(), false, "clicking elsewhere closes it")
    NoErrors(T, A)
end

function tests.confirm_button_needs_two_clicks(T)
    local state, A = Load()
    local ran = 0
    local row = A.Widgets.OptionRows.Build({ type = "button", label = "OptResetColors", confirm = true,
        onClick = function() ran = ran + 1 end }, 400, "Test")
    row.Refresh()
    local button = Fake.Find(row.control, function(c) return c._text ~= nil end)
    Fake.Fire(button, "Click")
    T.eq(ran, 0)
    T.eq(button:GetText(), "Click again to confirm")
    Fake.Fire(button, "Click")
    T.eq(ran, 1)
    -- An armed button expires after 5 seconds.
    Fake.Fire(button, "Click")
    state.time = state.time + 6
    Fake.Fire(button, "Click")
    T.eq(ran, 1, "expired arm only re-arms")
end

function tests.range_row_slider_sets_value(T)
    local _, A = Load()
    local def = Row(A, "unitframes", ByKey("TargetFrame", "opacity"))
    local row = A.Widgets.OptionRows.Build(def, 400, "Test")
    row.Refresh()
    local bar = Fake.Find(row.control, function(c) return c._value ~= nil end)
    T.eq(bar:GetValue(), A.Options.RangeToStep(def, 1))
    bar:SetValue(A.Options.RangeToStep(def, 0.5))
    Fake.Fire(bar, "ValueChanged")
    T.eq(A.Settings.Get().modules.TargetFrame.opacity, 0.5)
end

function tests.profiles_create_rename_switch_delete(T)
    local state, A = Load()
    A.Modules.Options:OpenTab("profiles")
    local S = A.Settings
    T.ok(Row(A, "profiles", ByLabel("ProfileNew")).onSubmit("Raid"), "created")
    T.eq(S.GetProfileName(), "Raid")
    T.eq(Row(A, "profiles", ByLabel("ProfileNew")).onSubmit("Raid"), false, "duplicate refused")
    T.eq(Row(A, "profiles", ByLabel("ProfileNew")).onSubmit("   "), false, "blank refused")

    T.ok(Row(A, "profiles", ByLabel("ProfileRename")).onSubmit("Raids"), "renamed")
    T.eq(S.GetProfileName(), "Raids")

    Row(A, "profiles", ByLabel("ProfileActive")).set("Skjalmundrir")
    T.eq(S.GetProfileName(), "Skjalmundrir")
    T.ok(A.Modules.PlayerFrame.view ~= nil, "frames rebuilt for the switched profile")

    Row(A, "profiles", ByLabel("ProfileDeleteWhich")).set("Raids")
    Row(A, "profiles", ByLabel("ProfileDelete")).onClick()
    T.eq(S.store.profiles.Raids, nil)
    Fake.Fire(plugin, "Unload")
    T.ok(state.data["account/AModernLotroUI_Profiles"] ~= nil)
    NoErrors(T, A)
end

function tests.copy_profile_into_current(T)
    local _, A = Load()
    local S = A.Settings
    S.Get().modules.PlayerFrame.textFormat = "both"
    Row(A, "profiles", ByLabel("ProfileNew")).onSubmit("Alt")
    T.eq(S.Get().modules.PlayerFrame.textFormat, "values", "new profile has defaults")
    Row(A, "profiles", ByLabel("ProfileCopyFrom")).set("Skjalmundrir")
    Row(A, "profiles", ByLabel("ProfileCopy")).onClick()
    T.eq(S.Get().modules.PlayerFrame.textFormat, "both")
    T.eq(S.GetProfileName(), "Alt", "still on the same profile")
    NoErrors(T, A)
end

function tests.unload_with_options_open_cleans_up(T)
    local state, A = Load()
    A.Modules.Options:SetVisible(true)
    for i = 1, #A.Options.tabs do A.Modules.Options:ShowTab(i) end
    Fake.Fire(plugin, "Unload")
    T.eq(A.Callbacks.Count(), 0)
    T.eq(state.commands["amlu;modernui"], nil)
end

return tests
