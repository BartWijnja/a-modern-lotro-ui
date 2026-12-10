-- A fake game client for the smoke test: UI controls that remember their size,
-- position, visibility and text; a LocalPlayer with settable stats; in-memory
-- PluginData; and a shell that records commands. Anything else a control is
-- asked to do (Set*/Get*/Is* without stored state) is a harmless no-op.

local Fake = {}

local STATEFUL = {
    SetSize = function(self, w, h) self._w, self._h = w, h end,
    SetWidth = function(self, w) self._w = w end,
    SetHeight = function(self, h) self._h = h end,
    GetWidth = function(self) return self._w or 0 end,
    GetHeight = function(self) return self._h or 0 end,
    SetPosition = function(self, x, y) self._x, self._y = x, y end,
    GetLeft = function(self) return self._x or 0 end,
    GetTop = function(self) return self._y or 0 end,
    SetVisible = function(self, v) self._visible = v end,
    IsVisible = function(self) return self._visible ~= false end,
    SetText = function(self, t) self._text = t end,
    GetText = function(self) return self._text end,
    SetParent = function(self, p)
        self._parent = p
        if p ~= nil then
            p._children = p._children or {}
            table.insert(p._children, self)
        end
    end,
    SetChecked = function(self, v) self._checked = v end,
    IsChecked = function(self) return self._checked == true end,
    SetValue = function(self, v) self._value = v end,
    GetValue = function(self) return self._value or 0 end,
    AddItem = function(self, item) self._items = self._items or {}; table.insert(self._items, item) end,
    GetParent = function(self) return self._parent end,
    SetBackColor = function(self, c) self._back = c end,
    GetBackColor = function(self) return self._back end,
    SetForeColor = function(self, c) self._fore = c end,
    SetWantsUpdates = function(self, on) self._updates = on end,
    SetOpacity = function(self, v) self._opacity = v end,
    GetOpacity = function(self) return self._opacity or 1 end,
}

local controlMeta = {
    __index = function(_, k)
        local f = STATEFUL[k]
        if f ~= nil then return f end
        if type(k) == "string" and (k:match("^Set") or k:match("^Get") or k:match("^Is")
            or k == "Activate" or k == "Close") then
            return function() end
        end
        return nil -- events stay nil until someone assigns them
    end,
}

function Fake.Control()
    return setmetatable({ _visible = true }, controlMeta)
end

-- Fires an event the way Turbine does: one function or a table of functions.
function Fake.Fire(object, event, args)
    local h = object[event]
    if type(h) == "function" then
        h(object, args or {})
    elseif type(h) == "table" then
        for _, fn in ipairs(h) do fn(object, args or {}) end
    end
end

local function Actor(stats)
    local a = { stats = stats }
    for _, name in ipairs({ "Name", "Level", "Morale", "MaxMorale", "Power", "MaxPower" }) do
        a["Get" .. name] = function(self) return self.stats[name] end
    end
    return a
end
Fake.Actor = Actor

function Fake.Install(opts)
    opts = opts or {}
    local state = { chat = {}, data = {}, commands = {}, time = 100 }
    local classes = { Champion = 24, Guardian = 23, Hunter = 162 }

    local player = Actor({ Name = "Skjalmundrir", Level = 150, Morale = 12345, MaxMorale = 15000,
        Power = 4000, MaxPower = 8000 })
    player.inCombat = false
    player.IsInCombat = function(self) return self.inCombat end
    player.GetClass = function() return classes[opts.class or "Champion"] end
    player.GetTarget = function(self) return self.target end
    player.attrs = opts.attrs
    player.GetClassAttributes = function(self) return self.attrs end
    state.player = player

    local function Ctor() return Fake.Control() end
    local enum = setmetatable({}, { __index = function() return 1 end })

    Turbine = {
        Engine = {
            GetGameTime = function() return state.time end,
            GetLanguage = function() return 2 end,
        },
        Language = { English = 2, EnglishGB = 268435457, French = 268435459, German = 268435460 },
        Shell = {
            WriteLine = function(s) state.chat[#state.chat + 1] = s end,
            AddCommand = function(names, cmd) state.commands[names] = cmd end,
            RemoveCommand = function(cmd)
                for k, v in pairs(state.commands) do
                    if v == cmd then state.commands[k] = nil end
                end
            end,
        },
        ShellCommand = function() return {} end,
        PluginData = {
            Load = function(scope, key) return state.data[scope .. "/" .. key] end,
            Save = function(scope, key, v) state.data[scope .. "/" .. key] = v end,
        },
        DataScope = { Account = "account", Character = "character", Server = "server" },
        Gameplay = {
            EffectCategory = { Wound = 1, Disease = 2, Poison = 3, Fear = 4, Corruption = 5, Physical = 6 },
            ItemQuality = { Common = 1, Uncommon = 2, Rare = 3, Incomparable = 4, Legendary = 5 },
            Class = classes,
            LocalPlayer = { GetInstance = function() return player end },
        },
        UI = {
            Color = function(a, r, g, b) return { A = a, R = r, G = g, B = b } end,
            Display = { GetWidth = function() return 1920 end, GetHeight = function() return 1080 end,
                        GetMouseX = function() return 600 end, GetMouseY = function() return 400 end },
            -- Like the real class: callable, with static methods on it.
            Control = setmetatable({ IsShiftKeyDown = function() return false end },
                { __call = function() return Fake.Control() end }),
            Label = Ctor, TextBox = Ctor, Window = Ctor,
            ListBox = Ctor,
            MouseButton = { Left = 1, Right = 2, Middle = 3 },
            ContentAlignment = enum, FontStyle = { Outline = 1 }, Orientation = { Vertical = 1, Horizontal = 2 },
            Lotro = {
                Window = Ctor, Button = Ctor, ScrollBar = Ctor, CheckBox = Ctor, TextBox = Ctor,
                EffectDisplay = Ctor, Quickslot = Ctor, ItemControl = Ctor,
                Font = { Verdana12 = "V12", Verdana14 = "V14", TrajanPro14 = "T14" },
                Action = { EscapeKey = 145 },
            },
        },
    }
    plugin = { GetVersion = function() return "0.8.0" end }
    import = function(path)
        if path:match("^Turbine") then return end
        assert(loadfile("Plugins/" .. path:gsub("%.", "/") .. ".lua"))()
    end
    return state
end

-- Loads the plugin like the game does and fires its Load event.
function Fake.LoadPlugin()
    AModernLotroUI = nil
    import("BartWijnja.AModernLotroUI.Main")
    Fake.Fire(plugin, "Load")
    return AModernLotroUI
end

-- Depth-first search through controls created with SetParent.
function Fake.Find(root, predicate)
    for _, child in ipairs(root._children or {}) do
        if predicate(child) then return child end
        local found = Fake.Find(child, predicate)
        if found ~= nil then return found end
    end
    return nil
end

-- A fake EffectList: { Get, GetCount } over a Lua list of effects.
function Fake.EffectList(effects)
    local list = { effects = effects }
    list.GetCount = function(self) return #self.effects end
    list.Get = function(self, i) return self.effects[i] end
    return list
end

function Fake.Effect(name, opts)
    opts = opts or {}
    return {
        GetName = function() return name end,
        IsDebuff = function() return opts.debuff == true end,
        GetDuration = function() return opts.duration or 0 end,
        GetStartTime = function() return opts.start or 100 end,
        GetCategory = function() return opts.category end,
    }
end

function Fake.ErrorLines(A)
    local errors = {}
    for _, line in ipairs(A.Log.GetLines()) do
        if line:find(" ERROR ", 1, true) then errors[#errors + 1] = line end
    end
    return errors
end

return Fake
