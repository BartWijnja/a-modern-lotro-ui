-- Loads the whole plugin against a fake client and exercises the Phase 1
-- flows: load, live updates, target changes, class resources, commands, unload.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local function Run(state, args)
    state.commands["amlu;modernui"]:Execute("amlu", args)
end

local function ChampionAttrs()
    return { fervor = 3, stance = 1,
        GetFervor = function(self) return self.fervor end,
        GetStance = function(self) return self.stance end }
end

function tests.loads_and_shows_player_frame(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    NoErrors(T, A)
    T.ok(state.chat[1]:find("0.8.0 loaded", 1, true) ~= nil, state.chat[1])
    local view = A.Modules.PlayerFrame.view
    T.eq(view.nameLabel:GetText(), "Skjalmundrir")
    T.eq(view.levelLabel:GetText(), "150")
    T.eq(view.morale.text:GetText(), "12.3k / 15k")
    T.eq(view.power.text:GetText(), "", "8 px power bar has no text")
    T.ok(view.frame.window:IsVisible())
end

function tests.morale_and_combat_update_live(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    state.player.stats.Morale = 7500
    Fake.Fire(state.player, "MoraleChanged")
    T.eq(A.Modules.PlayerFrame.view.morale.text:GetText(), "7500 / 15k")
    state.player.inCombat = true
    Fake.Fire(state.player, "InCombatChanged")
    T.eq(A.Modules.PlayerFrame.view.combat, true)
    NoErrors(T, A)
end

function tests.target_frame_follows_target(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local tf = A.Modules.TargetFrame
    T.eq(tf.view.frame.window:IsVisible(), false, "hidden without target")

    local mob = Fake.Actor({ Name = "Orc", Level = 154, Morale = 50000, MaxMorale = 100000,
        Power = 0, MaxPower = 0 })
    state.player.target = mob
    Fake.Fire(state.player, "TargetChanged")
    T.eq(tf.view.frame.window:IsVisible(), true)
    T.eq(tf.view.nameLabel:GetText(), "Orc")
    T.eq(tf.view.morale.text:GetText(), "50%")
    T.eq(tf.view.power.text:GetText(), "", "no power text when max is 0")
    T.ok(mob.MoraleChanged ~= nil, "listening to the target")

    state.player.target = nil
    Fake.Fire(state.player, "TargetChanged")
    T.eq(tf.view.frame.window:IsVisible(), false)
    T.eq(mob.MoraleChanged, nil, "target handlers removed")
    NoErrors(T, A)
end

function tests.target_without_morale_shows_no_numbers(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    state.player.target = Fake.Actor({ Name = "Gandalf", Level = 1, Morale = 0, MaxMorale = 0,
        Power = 0, MaxPower = 0 })
    Fake.Fire(state.player, "TargetChanged")
    T.eq(A.Modules.TargetFrame.view.morale.text:GetText(), "")
end

function tests.target_without_actor_methods_is_harmless(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    state.player.target = { GetName = function() return "Mailbox" end }
    Fake.Fire(state.player, "TargetChanged")
    T.eq(A.Modules.TargetFrame.view.nameLabel:GetText(), "Mailbox")
    NoErrors(T, A)
end

function tests.champion_fervour_pips(T)
    local attrs = ChampionAttrs()
    local state = Fake.Install({ attrs = attrs })
    local A = Fake.LoadPlugin()
    local handler = A.Modules.ClassResources.handler
    T.ok(handler ~= nil, "champion handler attached")
    T.eq(handler.pips.filled, 3)
    T.eq(handler.stance:GetText(), "Stance 1")
    attrs.fervor = 5
    Fake.Fire(attrs, "FervorChanged")
    T.eq(handler.pips.filled, 5)
    T.ok(A.Modules.ClassResources.frame.window._updates, "polls while fervour is up")
    NoErrors(T, A)
    T.ok(state ~= nil)
end

function tests.guardian_responses_glow(T)
    local attrs = { stance = 2, block = {}, parry = {} }
    attrs.GetStance = function(self) return self.stance end
    for i = 1, 3 do
        attrs["IsBlockTier" .. i .. "Available"] = function(self) return self.block[i] == true end
        attrs["IsParryTier" .. i .. "Available"] = function(self) return self.parry[i] == true end
    end
    Fake.Install({ class = "Guardian", attrs = attrs })
    local A = Fake.LoadPlugin()
    local handler = A.Modules.ClassResources.handler
    local B, P, E = handler.slots[1], handler.slots[2], handler.slots[3]
    T.eq(B.letter:GetText() .. P.letter:GetText() .. E.letter:GetText(), "BPE")
    T.eq(B.lit or false, false)
    attrs.block[1] = true
    Fake.Fire(attrs, "IsBlockTier1AvailableChanged")
    T.eq(B.lit, true, "block lit")
    T.eq(B.rim:GetBackColor(), A.Theme.Color("blockResponse"), "in its own colour")
    T.eq(P.lit or false, false, "parry stays dark")
    attrs.block[1] = false
    attrs.parry[2] = true
    Fake.Fire(attrs, "IsParryTier2Changed") -- the alternative event spelling
    T.eq(B.lit, false)
    T.eq(P.lit, true)
    T.eq(E.supported, false, "no evade API: E stays dimmed")
    T.eq(E.rim:GetOpacity(), 0.35)
    NoErrors(T, A)
end

function tests.class_without_handler_shows_nothing(T)
    Fake.Install({ class = "Hunter" })
    local A = Fake.LoadPlugin()
    T.eq(A.Modules.ClassResources.handler, nil)
    T.eq(A.Modules.ClassResources.frame.window:IsVisible(), false)
    NoErrors(T, A)
end

function tests.class_attributes_arrive_late(T)
    local state = Fake.Install({ attrs = nil })
    local A = Fake.LoadPlugin()
    local cr = A.Modules.ClassResources
    T.eq(cr.handler, nil)
    T.ok(cr.frame.window._updates, "retrying")
    state.player.attrs = ChampionAttrs()
    state.time = state.time + 2
    Fake.Fire(cr.frame.window, "Update")
    T.ok(cr.handler ~= nil, "attached on retry")
    NoErrors(T, A)
end

function tests.unlock_lock_reset_probe(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    Run(state, "unlock")
    T.ok(A.Modules.TargetFrame.view.frame.handle:IsVisible(), "handle shown")
    T.ok(A.Modules.TargetFrame.view.frame.window:IsVisible(), "target shown while unlocked")
    -- Drag the player frame by 40 px and drop it: the visible frame snaps to the grid.
    local f = A.Modules.PlayerFrame.view.frame
    local x0 = f:GetRect()
    Fake.Fire(f.handle, "MouseDown", { X = 10, Y = 10 })
    Fake.Fire(f.handle, "MouseMove", { X = 50, Y = 10 })
    Fake.Fire(f.handle, "MouseUp", {})
    T.eq((f:GetRect()), A.Layout.Snap(x0 + 40))
    Run(state, "lock")
    T.eq(A.Modules.TargetFrame.view.frame.window:IsVisible(), false)
    T.ok(A.Settings.Get().modules.PlayerFrame.x ~= 0.40, "moved position stored")

    Run(state, "reset")
    T.ok(A.Settings.Get().modules.PlayerFrame.x ~= 0.40, "reset needs confirm")
    Run(state, "reset confirm")
    T.eq(A.Settings.Get().modules.PlayerFrame.x, 0.40)

    Run(state, "probe")
    local found = false
    for _, line in ipairs(A.Log.GetLines()) do
        if line:find("GetFervor=3", 1, true) then found = true end
    end
    T.ok(found, "probe logged class attribute values")
    NoErrors(T, A)
end

function tests.savelog_writes_sortable_lines(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    Run(state, "savelog")
    local saved = state.data["account/AModernLotroUI_Log"]
    T.ok(saved ~= nil, "log saved")
    local found = false
    for k, v in pairs(saved) do
        T.ok(type(k) == "string" and type(v) == "string", "only strings in the file")
        if v:find("Main: loaded", 1, true) then found = true end
    end
    T.ok(found, "the loaded line is in the file")
    T.ok(saved.L001 ~= nil, "keys start at L001")
    NoErrors(T, A)
end

function tests.stance_zero_shows_nothing(T)
    local attrs = ChampionAttrs()
    attrs.stance = 0
    Fake.Install({ attrs = attrs })
    local A = Fake.LoadPlugin()
    T.eq(A.Modules.ClassResources.handler.stance:GetText(), "")
end

function tests.class_resources_attach_below_player_frame(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local player = A.Modules.PlayerFrame.view.frame
    local cr = A.Modules.ClassResources.frame
    local function Below()
        local px, py, _, ph = player:GetRect()
        local cx, cy = cr:GetRect()
        return cx == px and cy == py + ph + A.Theme.GRID
    end
    T.ok(Below(), "attached with a 4 px gap")

    Run(state, "unlock")
    Fake.Fire(player.handle, "MouseDown", { X = 10, Y = 10 })
    Fake.Fire(player.handle, "MouseMove", { X = 90, Y = -30 })
    Fake.Fire(player.handle, "MouseUp", {})
    T.ok(Below(), "follows the player frame")

    -- Dragging the resource frame itself detaches it, and that survives a reload.
    Fake.Fire(cr.handle, "MouseDown", { X = 5, Y = 5 })
    Fake.Fire(cr.handle, "MouseMove", { X = 5, Y = 105 })
    Fake.Fire(cr.handle, "MouseUp", {})
    T.eq(A.Settings.Get().modules.ClassResources.anchor, false)
    T.ok(not Below(), "detached")
    Run(state, "lock")
    Fake.Fire(plugin, "Unload")
    local saved = state.data
    state = Fake.Install({ attrs = ChampionAttrs() })
    for k, v in pairs(saved) do state.data[k] = v end
    A = Fake.LoadPlugin()
    T.eq(A.Settings.Get().modules.ClassResources.anchor, false, "still detached after reload")
    Run(state, "reset confirm")
    T.eq(A.Settings.Get().modules.ClassResources.anchor, "PlayerFrame", "reset re-attaches")
    NoErrors(T, A)
end

function tests.textures_exist_for_every_overlay(T)
    Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    local names = { "panel_grain" }
    for h in pairs(A.Theme.GLOSS_HEIGHTS) do names[#names + 1] = "gloss_" .. h end
    for _, side in ipairs({ "top", "bottom", "left", "right" }) do
        names[#names + 1] = "trim_" .. side
        names[#names + 1] = "shadow_" .. side
    end
    for _, c in ipairs({ "tl", "tr", "bl", "br" }) do names[#names + 1] = "shadow_" .. c end
    for _, name in ipairs(names) do
        local f = io.open("Plugins/" .. A.Theme.Texture(name), "rb")
        T.ok(f ~= nil, "missing texture " .. name)
        if f then f:close() end
    end
end

function tests.unload_removes_everything(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    Fake.Fire(plugin, "Unload")
    T.eq(A.Callbacks.Count(), 0)
    T.eq(state.commands["amlu;modernui"], nil)
    T.eq(state.player.MoraleChanged, nil)
    T.eq(state.player.TargetChanged, nil)
    T.ok(state.data["account/AModernLotroUI_Profiles"] ~= nil, "settings saved on unload")
    NoErrors(T, A)
end

function tests.positions_survive_reload(T)
    local state = Fake.Install({ attrs = ChampionAttrs() })
    local A = Fake.LoadPlugin()
    A.Settings.Get().modules.TargetFrame.x = 0.5
    Fake.Fire(plugin, "Unload")
    local saved = state.data
    state = Fake.Install({ attrs = ChampionAttrs() })
    for k, v in pairs(saved) do state.data[k] = v end
    A = Fake.LoadPlugin()
    T.eq(A.Settings.Get().modules.TargetFrame.x, 0.5)
end

return tests
