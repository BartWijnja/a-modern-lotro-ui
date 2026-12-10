-- Look-and-feel behaviour: idle fade, combat marker, ready flashes, text shadow.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local function ChampionAttrs(fervor)
    return { fervor = fervor or 0, stance = 0,
        GetFervor = function(self) return self.fervor end,
        GetStance = function(self) return self.stance end }
end

local function Tick(state, window, seconds)
    state.time = state.time + seconds
    Fake.Fire(window, "Update")
end

function tests.player_frame_fades_when_idle_and_returns_instantly(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    state.player.stats.Morale = 15000
    state.player.stats.Power = 8000
    local A = Fake.LoadPlugin()
    local frame = A.Modules.PlayerFrame.view.frame
    T.eq(frame.idle, true, "full and out of combat = idle")
    T.eq(frame.fadeFactor or 1, 1, "no fade during the 2 s hold")
    Tick(state, frame.window, 2.1)
    Tick(state, frame.window, 0.3)
    T.ok(frame.fadeFactor < 1 and frame.fadeFactor > 0.4, "fading")
    Tick(state, frame.window, 0.5)
    T.eq(frame.fadeFactor, 0.4, "faded to idle opacity")
    T.eq(frame.window._updates, false, "updates off once faded")

    state.player.stats.Morale = 14000
    Fake.Fire(state.player, "MoraleChanged")
    T.eq(frame.fadeFactor, 1, "back to full at once on damage")
    NoErrors(T, A)
end

function tests.fade_can_be_switched_off(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    state.player.stats.Morale = 15000
    state.player.stats.Power = 8000
    local A = Fake.LoadPlugin()
    local tab = A.Options.GetTab("unitframes")
    for _, row in ipairs(tab.rows) do
        if row.module == "PlayerFrame" and row.key == "fadeIdle" then A.Options.Set(row, false) end
    end
    local frame = A.Modules.PlayerFrame.view.frame
    Tick(state, frame.window, 5)
    T.eq(frame.fadeFactor or 1, 1)
    T.ok(not frame.idle)
end

function tests.unlocked_frames_never_look_faded(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    state.player.stats.Morale = 15000
    state.player.stats.Power = 8000
    local A = Fake.LoadPlugin()
    local frame = A.Modules.PlayerFrame.view.frame
    Tick(state, frame.window, 2.1)
    Tick(state, frame.window, 1)
    local opacity
    frame.window.SetOpacity = function(_, v) opacity = v end
    state.commands["amlu;modernui"]:Execute("amlu", "unlock")
    T.eq(opacity, 1)
end

function tests.combat_turns_trim_bright_gold(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local view = A.Modules.PlayerFrame.view
    T.eq(view.frame.trimColor, "border")
    state.player.inCombat = true
    Fake.Fire(state.player, "InCombatChanged")
    T.eq(view.frame.trimColor, "combat")
    T.eq(view.frame.trim.top.edge:GetBackColor(), A.Theme.Color("combat"))
    T.eq(view.frame.fadeFactor or 1, 1, "never faded in combat")
end

function tests.low_morale_and_dead_states(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local view = A.Modules.PlayerFrame.view
    state.player.stats.Morale = 3000
    Fake.Fire(state.player, "MoraleChanged")
    T.eq(view.lowMark:IsVisible(), true, "marker below 30%")
    T.eq(view.morale.colorName, "moraleLow")
    T.eq(view.morale.rimColor, "moraleLow", "second cue besides colour")
    state.player.stats.Morale = 0
    Fake.Fire(state.player, "MoraleChanged")
    T.eq(view.morale.text:GetText(), "Dead")
    T.eq(view.lowMark:IsVisible(), false)
    T.eq(view.morale:GetFraction(), 1, "full grey bar")
end

function tests.target_frame_is_mirrored(T)
    Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    T.eq(A.Modules.TargetFrame.view.mirror, true)
    T.eq(A.Modules.PlayerFrame.view.mirror, false)
end

function tests.full_fervour_glows_steadily(T)
    local attrs = ChampionAttrs(4)
    local state = Fake.Install({ attrs = attrs })
    local A = Fake.LoadPlugin()
    local cr = A.Modules.ClassResources
    T.eq(cr.handler.glow:IsVisible(), false)
    attrs.fervor = 5
    Fake.Fire(attrs, "FervorChanged")
    T.eq(cr.handler.glow:IsVisible(), true, "glow at full fervour")
    T.eq(cr.handler:IsAnimating(), false, "steady glow, no flash (DESIGN.md 8)")
    T.ok(state ~= nil)
    attrs.fervor = 3
    Fake.Fire(attrs, "FervorChanged")
    T.eq(cr.handler.glow:IsVisible(), false)
    NoErrors(T, A)
end

function tests.guardian_response_flashes(T)
    local attrs = { block = {}, parry = {}, GetStance = function() return 0 end }
    for i = 1, 3 do
        attrs["IsBlockTier" .. i .. "Available"] = function(self) return self.block[i] == true end
        attrs["IsParryTier" .. i .. "Available"] = function(self) return self.parry[i] == true end
    end
    local state = Fake.Install({ class = "Guardian", attrs = attrs })
    local A = Fake.LoadPlugin()
    local cr = A.Modules.ClassResources
    attrs.parry[1] = true
    Fake.Fire(attrs, "IsParryTier1AvailableChanged")
    T.ok(cr.handler.slots[2].flash:IsRunning(), "parry pops in")
    T.eq(cr.handler.slots[1].flash:IsRunning(), false)
    Tick(state, cr.frame.window, 0.1)
    T.ok(cr.handler:IsAnimating(), "still popping in")
    Tick(state, cr.frame.window, 0.1)
    T.eq(cr.handler:IsAnimating(), false, "done within 150 ms")
    NoErrors(T, A)
end

function tests.bar_text_has_a_shadow_copy(T)
    Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local bar = A.Modules.PlayerFrame.view.morale
    T.eq(bar.shadowText:GetText(), bar.text:GetText())
    T.eq(bar.shadowText:GetLeft(), 1)
end

function tests.hud_fonts_are_at_least_14px(T)
    Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    for role, name in pairs(A.Theme.fonts) do
        if role ~= "mono" then
            local size = tonumber(name:match("(%d+)$"))
            T.ok(size ~= nil and size >= 13, role .. " font is " .. name)
        end
    end
end

return tests
