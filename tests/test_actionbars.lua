-- Phase 5: action bars against fake quickslots and shortcuts.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

-- Fake Lotro.Shortcut(type, data) and quickslots that remember their shortcut.
local function Install()
    local state = Fake.Install({ attrs = { GetFervor = function() return 0 end, GetStance = function() return 0 end } })
    local Lotro = Turbine.UI.Lotro
    Lotro.ShortcutType = { Undefined = 0, Item = 2, Skill = 6, Alias = 7 }
    Lotro.Shortcut = function(t, data)
        local sc = { t = t or Lotro.ShortcutType.Undefined, data = data or "" }
        sc.GetType = function(self) return self.t end
        sc.GetData = function(self) return self.data end
        return sc
    end
    Lotro.Quickslot = function()
        local qs = Fake.Control()
        qs.SetShortcut = function(self, sc) self._sc = sc end
        qs.GetShortcut = function(self) return self._sc end
        return qs
    end
    return state
end

local function Slots(bar)
    return bar.slots
end

function tests.two_bars_by_default(T)
    Install()
    local A = Fake.LoadPlugin()
    local ab = A.Modules.ActionBars
    T.ok(ab.bars[1] ~= nil and ab.bars[2] ~= nil, "bars 1 and 2")
    T.eq(ab.bars[3], nil)
    T.eq(#Slots(ab.bars[1]), 12)
    local s = A.Settings.Get().modules.ActionBars.bars[1]
    T.eq(s.width, 12 * 36 + 11 * 4 + 2 * 4, "36 px slots, 4 px spacing, no container")
    T.ok(ab.bars[1].frame.window:IsVisible())
    NoErrors(T, A)
end

function tests.dropped_shortcut_is_saved_and_restored(T)
    local state = Install()
    local A = Fake.LoadPlugin()
    local qs = A.Modules.ActionBars.bars[1].slots[3].quickslot
    local sc = Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Skill, "0x7000ABCD")
    Fake.Fire(qs, "DragDrop", { DragDropInfo = { GetShortcut = function() return sc end } })
    local saved = A.Settings.Get().modules.ActionBars.bars[1].shortcuts[3]
    T.eq(saved.data, "0x7000ABCD")
    T.eq(saved.type, Turbine.UI.Lotro.ShortcutType.Skill)

    Fake.Fire(plugin, "Unload")
    local data = state.data
    state = Install()
    for k, v in pairs(data) do state.data[k] = v end
    A = Fake.LoadPlugin()
    local restored = A.Modules.ActionBars.bars[1].slots[3].quickslot:GetShortcut()
    T.eq(restored:GetData(), "0x7000ABCD", "restored after reload")
    NoErrors(T, A)
end

function tests.shortcut_changed_by_the_game_is_saved(T)
    Install()
    local A = Fake.LoadPlugin()
    local qs = A.Modules.ActionBars.bars[2].slots[1].quickslot
    qs:SetShortcut(Turbine.UI.Lotro.Shortcut(Turbine.UI.Lotro.ShortcutType.Item, "0x1234"))
    Fake.Fire(qs, "ShortcutChanged")
    T.eq(A.Settings.Get().modules.ActionBars.bars[2].shortcuts[1].data, "0x1234")
    -- Emptied by the game: saved as empty.
    qs:SetShortcut(Turbine.UI.Lotro.Shortcut())
    Fake.Fire(qs, "ShortcutChanged")
    T.eq(A.Settings.Get().modules.ActionBars.bars[2].shortcuts[1], nil)
end

function tests.options_resize_enable_and_clear(T)
    Install()
    local A = Fake.LoadPlugin()
    local rows = A.Options.GetTab("actionbars").rows()
    local function Find(bar, label)
        local seen = 0
        for _, r in ipairs(rows) do
            if r.type == "header" and r.caption ~= nil then seen = seen + 1 end
            if seen == bar and r.label == label then return r end
        end
    end
    A.Options.Set(Find(1, "OptSlots"), 8)
    A.Options.Set(Find(1, "OptColumns"), 4)
    local ab = A.Modules.ActionBars
    T.eq(ab.bars[1].slots[9].quickslot:IsVisible(), false, "slot 9 hidden with 8 slots")
    T.eq(ab.bars[1].slots[2].quickslot:IsVisible(), false, "empty slot hidden while locked")
    local s = A.Settings.Get().modules.ActionBars.bars[1]
    T.eq(s.height, 2 * 36 + 4 + 2 * 4, "two rows of four")

    A.Options.Set(Find(3, "OptEnabled"), true)
    T.ok(ab.bars[3] ~= nil, "bar 3 created")
    A.Options.Set(Find(3, "OptEnabled"), false)
    T.eq(ab.bars[3], nil, "bar 3 removed")

    s.shortcuts[1] = { type = 6, data = "0x1" }
    Find(1, "OptClearBar").onClick()
    T.eq(next(s.shortcuts), nil, "cleared")
    NoErrors(T, A)
end

function tests.visibility_combat_and_hover(T)
    local state = Install()
    local A = Fake.LoadPlugin()
    local bar = A.Modules.ActionBars.bars[1]
    local cfg = A.Settings.Get().modules.ActionBars.bars[1]
    cfg.visibility = "combat"
    A.ModuleManager.Apply("ActionBars")
    T.eq(bar.frame.window:IsVisible(), false, "hidden out of combat")
    state.player.inCombat = true
    Fake.Fire(state.player, "InCombatChanged")
    T.eq(bar.frame.window:IsVisible(), true, "shown in combat")

    cfg.visibility = "hover"
    A.ModuleManager.Apply("ActionBars")
    T.eq(bar.frame.window:IsVisible(), false, "hidden until hovered")
    T.ok(bar.frame.window._updates, "polling the mouse")
    local left, top = bar.frame:GetRect()
    Turbine.UI.Display.GetMouseX = function() return left + 5 end
    Turbine.UI.Display.GetMouseY = function() return top + 5 end
    state.time = state.time + 0.2
    Fake.Fire(bar.frame.window, "Update")
    T.eq(bar.frame.window:IsVisible(), true, "shown on hover")
    NoErrors(T, A)
end

function tests.reset_positions_includes_bars(T)
    local state = Install()
    local A = Fake.LoadPlugin()
    local cfg = A.Settings.Get().modules.ActionBars.bars[2]
    cfg.x, cfg.y = 0.1, 0.1
    state.commands["amlu;modernui"]:Execute("amlu", "reset confirm")
    T.eq(cfg.x, 0.5)
    T.eq(cfg.y, 0.865, "bar 2 under bar 1, below the combat frames")
end

function tests.empty_slots_show_only_when_unlocked(T)
    local state = Install()
    local A = Fake.LoadPlugin()
    local bar = A.Modules.ActionBars.bars[1]
    T.eq(bar.slots[2].well:IsVisible(), false, "empty slot invisible")
    state.commands["amlu;modernui"]:Execute("amlu", "unlock")
    T.eq(bar.slots[2].well:IsVisible(), true, "outline while unlocked")
    T.eq(bar.slots[2].quickslot:IsVisible(), true, "droppable while unlocked")
    state.commands["amlu;modernui"]:Execute("amlu", "lock")
    T.eq(bar.slots[2].well:IsVisible(), false)
end

return tests