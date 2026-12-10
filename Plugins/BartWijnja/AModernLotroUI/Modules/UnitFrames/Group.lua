-- Shared fellowship/raid tracking for the party and raid frame modules.
-- Each module calls Group.Watch(owner, onChange); onChange(members, leader)
-- runs when the party changes (join, leave, member added/removed, leader).
-- API: LocalPlayer:GetParty(), PartyChanged/RaidChanged; Party:GetMember(i),
-- GetMemberCount(), GetLeader(), MemberAdded/MemberRemoved/LeaderChanged.

local A = AModernLotroUI
local Callbacks = A.Callbacks
local Call = A.SafeCall

local Group = {}
A.Group = Group

-- Current members in party order, and the leader (or nil).
function Group.Members(player)
    local party = Call(player, "GetParty")
    local members = {}
    local count = Call(party, "GetMemberCount") or 0
    for i = 1, count do
        local m = Call(party, "GetMember", i)
        if m ~= nil then members[#members + 1] = m end
    end
    return members, Call(party, "GetLeader"), party
end

function Group.IsSelf(player, member)
    if member == player then return true end
    return Call(member, "GetName") ~= nil and Call(member, "GetName") == Call(player, "GetName")
end

-- Subscribes owner to party changes; the party object itself changes when
-- you join or leave, so its own events are re-hooked on every PartyChanged.
function Group.Watch(owner, onChange)
    local player = Turbine.Gameplay.LocalPlayer.GetInstance()
    local partyOwner = owner .. ".party"
    local function Fire()
        local members, leader = Group.Members(player)
        onChange(members, leader)
    end
    local function HookParty()
        Callbacks.RemoveAll(partyOwner)
        local party = Call(player, "GetParty")
        if party ~= nil then
            for _, event in ipairs({ "MemberAdded", "MemberRemoved", "LeaderChanged" }) do
                Callbacks.Add(party, event, Fire, partyOwner)
            end
        end
        Fire()
    end
    Callbacks.Add(player, "PartyChanged", HookParty, owner)
    Callbacks.Add(player, "RaidChanged", HookParty, owner)
    HookParty()
    return player
end

function Group.Unwatch(owner)
    Callbacks.RemoveAll(owner .. ".party")
    Callbacks.RemoveAll(owner)
end
