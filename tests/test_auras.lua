-- Phase 4: aura filtering, timers, aura bars and the cooldown tracker.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local function Attrs()
    return { GetFervor = function() return 0 end, GetStance = function() return 0 end }
end

function tests.timer_format(T, A)
    local F = A.Format.Timer
    T.eq(F(nil), "")
    T.eq(F(0), "")
    T.eq(F(7200), "2h")
    T.eq(F(725), "12m")
    T.eq(F(45.4), "45")
    T.eq(F(4.27), "4")
    T.eq(F(2.47), "2.4")
end

function tests.filter_kinds_lists_and_long_buffs(T)
    local state = Fake.Install({ attrs = Attrs() })
    local A = Fake.LoadPlugin()
    local F = A.AuraFilter
    local buff = Fake.Effect("Song", { duration = 60 })
    local food = Fake.Effect("Feast", { duration = 3600 })
    local trait = Fake.Effect("Trait", { duration = 0 })
    local wound = Fake.Effect("Bleed", { debuff = true, duration = 10 })
    local filters = { blacklist = {}, whitelist = {}, useWhitelist = false }
    T.ok(F.Accept(buff, "buffs", {}, filters))
    T.eq(F.Accept(wound, "buffs", {}, filters), false)
    T.ok(F.Accept(wound, "debuffs", {}, filters))
    T.eq(F.Accept(food, "buffs", { maxMinutes = 30 }, filters), false, "longer than 30 min hidden")
    T.eq(F.Accept(trait, "buffs", { maxMinutes = 30 }, filters), false, "no duration counts as long")
    T.ok(F.Accept(food, "buffs", { maxMinutes = 0 }, filters), "0 = show all")
    filters.blacklist.Song = true
    T.eq(F.Accept(buff, "buffs", {}, filters), false, "blacklisted")
    filters.useWhitelist = true
    filters.whitelist.Feast = true
    T.ok(F.Accept(food, "buffs", {}, filters))
    T.eq(F.Accept(trait, "buffs", {}, filters), false, "not on the whitelist")
    T.ok(state ~= nil)
end

function tests.collect_sorts_shortest_first(T)
    Fake.Install({ attrs = Attrs() })
    local A = Fake.LoadPlugin()
    local list = Fake.EffectList({
        Fake.Effect("Permanent"), Fake.Effect("Long", { duration = 100, start = 100 }),
        Fake.Effect("Short", { duration = 5, start = 100 }),
    })
    local items = A.AuraFilter.Collect(list, "buffs", {}, { blacklist = {}, whitelist = {} }, 101)
    T.eq(items[1].effect.GetName(), "Short")
    T.eq(items[2].effect.GetName(), "Long")
    T.eq(items[3].effect.GetName(), "Permanent")
    T.eq(items[1].remaining, 4)
end

function tests.player_aura_bars_show_and_update(T)
    local state = Fake.Install({ attrs = Attrs() })
    local effects = Fake.EffectList({
        Fake.Effect("Song", { duration = 60, start = 100 }),
        Fake.Effect("Bleed", { debuff = true, duration = 10, start = 100, category = 1 }),
    })
    state.player.GetEffects = function() return effects end
    local A = Fake.LoadPlugin()
    local buffs, debuffs = A.Modules.PlayerBuffs, A.Modules.PlayerDebuffs
    T.eq(buffs.count, 1)
    T.eq(debuffs.count, 1)
    T.eq(debuffs.slots[1].tag:GetText(), "W", "wound marked with a letter")
    T.eq(buffs.slots[1].timer:GetText(), "1m")
    T.ok(buffs.frame.window._updates, "timers tick")

    table.insert(effects.effects, Fake.Effect("Shield", { duration = 30, start = 100 }))
    Fake.Fire(effects, "EffectAdded")
    T.eq(buffs.count, 2)
    T.eq(buffs.slots[1].timer:GetText(), "30", "shortest first")

    state.time = 125
    Fake.Fire(buffs.frame.window, "Update")
    T.eq(buffs.slots[1].timer:GetText(), "5")
    NoErrors(T, A)
end

function tests.shift_right_click_hides_aura(T)
    local state = Fake.Install({ attrs = Attrs() })
    local effects = Fake.EffectList({ Fake.Effect("Annoying", { duration = 60 }) })
    state.player.GetEffects = function() return effects end
    local A = Fake.LoadPlugin()
    Turbine.UI.Control.IsShiftKeyDown = function() return true end
    local slot = A.Modules.PlayerBuffs.slots[1]
    Fake.Fire(slot.display, "MouseClick", { Button = Turbine.UI.MouseButton.Right })
    T.eq(A.Settings.Get().auras.blacklist.Annoying, true)
    T.eq(A.Modules.PlayerBuffs.count, 0)
    -- And the options tab can show it again.
    local rows = A.Options.GetTab("auras").rows()
    for _, row in ipairs(rows) do
        if row.caption == "Show again: Annoying" then row.onClick() end
    end
    T.eq(A.Settings.Get().auras.blacklist.Annoying, nil)
    T.eq(A.Modules.PlayerBuffs.count, 1)
    NoErrors(T, A)
end

function tests.target_debuffs_follow_target(T)
    local state = Fake.Install({ attrs = Attrs() })
    local A = Fake.LoadPlugin()
    local mob = Fake.Actor({ Name = "Troll", Level = 150, Morale = 1, MaxMorale = 2, Power = 0, MaxPower = 0 })
    local list = Fake.EffectList({ Fake.Effect("Sunder", { debuff = true, duration = 20 }),
                                   Fake.Effect("Rage", { duration = 20 }) })
    mob.GetEffects = function() return list end
    state.player.target = mob
    Fake.Fire(state.player, "TargetChanged")
    T.eq(A.Modules.TargetDebuffs.count, 1, "only debuffs on the target")
    state.player.target = nil
    Fake.Fire(state.player, "TargetChanged")
    T.eq(A.Modules.TargetDebuffs.count, 0)
    T.eq(list.EffectAdded, nil, "unhooked from the old target")
    NoErrors(T, A)
end

local function Skill(name, icon)
    local s = { reset = 0 }
    s.GetResetTime = function(self) return self.reset end
    s.GetSkillInfo = function() return { GetName = function() return name end,
                                         GetIconImageID = function() return icon end } end
    return s
end

function tests.cooldown_tracker(T)
    local state = Fake.Install({ attrs = Attrs() })
    local charge, block = Skill("Charge", 0x41000001), Skill("Block", 0x41000002)
    local skills = { charge, block }
    state.player.GetTrainedSkills = function()
        return { GetCount = function() return #skills end, GetItem = function(_, i) return skills[i] end }
    end
    local A = Fake.LoadPlugin()
    local cd = A.Modules.Cooldowns
    T.eq(#cd.tracked, 0)
    T.eq(cd.frame.window._updates, false, "idle with nothing picked")

    local rows = A.Options.GetTab("cooldowns").rows()
    for _, row in ipairs(rows) do
        if row.caption == "Charge" then A.Options.Set(row, true) end
    end
    T.eq(#cd.tracked, 1)
    T.eq(cd.frame.window:IsVisible(), false, "ready skills hidden by default")

    charge.reset = state.time + 12
    state.time = state.time + 1.5
    Fake.Fire(cd.frame.window, "Update")
    T.eq(cd.frame.window:IsVisible(), true)
    T.eq(cd.slots[1].text:GetText(), "11")
    state.time = state.time + 11
    Fake.Fire(cd.frame.window, "Update")
    T.eq(cd.frame.window:IsVisible(), false, "hidden again once ready")
    NoErrors(T, A)
end

return tests
