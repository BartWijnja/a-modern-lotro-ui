-- Phase 3: fellowship and raid frames against a fake party.

local Fake = assert(loadfile("tests/fake_turbine.lua"))()

local tests = {}

local function NoErrors(T, A)
    local errors = Fake.ErrorLines(A)
    T.eq(#errors, 0, "errors in log: " .. table.concat(errors, " | "))
end

local function Member(name, morale)
    local m = Fake.Actor({ Name = name, Level = 140, Morale = morale or 10000, MaxMorale = 20000,
        Power = 500, MaxPower = 1000 })
    m.offline = false
    m.IsLinkDead = function(self) return self.offline end
    return m
end

local function Party(members, leader)
    local p = { members = members, leader = leader }
    p.GetMemberCount = function(self) return #self.members end
    p.GetMember = function(self, i) return self.members[i] end
    p.GetLeader = function(self) return self.leader end
    return p
end

local function Setup()
    local state = Fake.Install({ attrs = { GetFervor = function() return 0 end, GetStance = function() return 0 end } })
    state.player.GetParty = function(self) return self.party end
    return state
end

local function Join(state, party)
    state.player.party = party
    Fake.Fire(state.player, "PartyChanged")
end

function tests.hidden_without_fellowship(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    T.eq(A.Modules.PartyFrames.frame.window:IsVisible(), false)
    T.eq(A.Modules.RaidFrames.frame.window:IsVisible(), false)
    T.ok(state ~= nil)
end

function tests.fellowship_shows_members_without_self(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local a, b = Member("Aragorn"), Member("Legolas", 5000)
    Join(state, Party({ state.player, a, b }, a))
    local pf = A.Modules.PartyFrames
    T.eq(pf.frame.window:IsVisible(), true)
    T.eq(pf.count, 2, "yourself is left out by default")
    T.eq(pf.cells[1].name:GetText(), "Aragorn")
    T.eq(pf.cells[1].leader:IsVisible(), true, "leader marked")
    T.eq(pf.cells[2].leader:IsVisible(), false)
    T.eq(pf.cells[2].morale.text:GetText(), "25%")
    T.eq(pf.cells[3].root:IsVisible(), false)
    NoErrors(T, A)
end

function tests.member_events_update_live(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local a = Member("Gimli")
    Join(state, Party({ state.player, a }, state.player))
    local cell = A.Modules.PartyFrames.cells[1]
    a.stats.Morale = 15000
    Fake.Fire(a, "MoraleChanged")
    T.eq(cell.morale.text:GetText(), "75%")
    a.stats.Morale = 0
    Fake.Fire(a, "MoraleChanged")
    T.eq(cell.morale.text:GetText(), "Dead")
    a.stats.Morale = 9000
    a.offline = true
    state.time = state.time + 3
    Fake.Fire(A.Modules.PartyFrames.frame.window, "Update")
    T.eq(cell.morale.text:GetText(), "Offline", "offline found by the periodic check")
    NoErrors(T, A)
end

function tests.member_leaving_unbinds(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local a, b = Member("Frodo"), Member("Sam")
    local party = Party({ state.player, a, b }, a)
    Join(state, party)
    table.remove(party.members, 2)
    Fake.Fire(party, "MemberRemoved")
    T.eq(A.Modules.PartyFrames.count, 1)
    T.eq(A.Modules.PartyFrames.cells[1].name:GetText(), "Sam")
    T.eq(a.MoraleChanged, nil, "no longer listening to the member who left")
    Join(state, nil)
    T.eq(A.Modules.PartyFrames.frame.window:IsVisible(), false, "hidden after leaving")
    T.eq(b.MoraleChanged, nil)
    NoErrors(T, A)
end

function tests.raid_switches_to_grid(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local members = { state.player }
    for i = 1, 11 do members[#members + 1] = Member("Raider" .. i) end
    Join(state, Party(members, members[2]))
    local rf, pf = A.Modules.RaidFrames, A.Modules.PartyFrames
    T.eq(rf.frame.window:IsVisible(), true)
    T.eq(rf.count, 12)
    T.eq(pf.frame.window:IsVisible(), false, "fellowship frames step aside")
    T.eq(rf.cells[2].leader:IsVisible(), true)
    T.ok(rf.cells[3].morale.text:GetText():find("Raider2", 1, true) ~= nil, "name on the bar")
    -- 12 members, 6 columns: 2 rows
    local s = A.Settings.Get().modules.RaidFrames
    T.eq(s.width, 6 * 96 + 5 * 2 + 2 * A.Theme.TRIM + 4)
    T.eq(s.height, 2 * 36 + 2 + 2 * A.Theme.TRIM + 4)
    NoErrors(T, A)
end

function tests.options_columns_relayout(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local members = { state.player }
    for i = 1, 9 do members[#members + 1] = Member("R" .. i) end
    Join(state, Party(members, nil))
    for _, row in ipairs(A.Options.GetTab("group").rows) do
        if row.key == "columns" then A.Options.Set(row, 5) end
    end
    local s = A.Settings.Get().modules.RaidFrames
    T.eq(s.height, 2 * 36 + 2 + 2 * A.Theme.TRIM + 4, "10 members in 5 columns = 2 rows")
    NoErrors(T, A)
end

function tests.unload_cleans_group_handlers(T)
    local state = Setup()
    local A = Fake.LoadPlugin()
    local a = Member("Boromir")
    local party = Party({ state.player, a }, a)
    Join(state, party)
    Fake.Fire(plugin, "Unload")
    T.eq(A.Callbacks.Count(), 0)
    T.eq(a.MoraleChanged, nil)
    T.eq(party.MemberAdded, nil)
end

return tests
