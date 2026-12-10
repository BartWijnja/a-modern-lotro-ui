-- Profiles tab: switch, create, copy, rename, delete and reset profiles.
-- Profiles live at account scope; each character remembers which one it uses.
-- Rows are generated each time the tab is built, because the choices depend
-- on the current profile list. After a change the tab is rebuilt.

local A = AModernLotroUI
local L = A.L
local Options = A.Options
local Settings = A.Settings

local ProfilesTab = { copyFrom = nil, deleteName = nil }

local function Others()
    local out = {}
    for _, name in ipairs(Settings.GetProfileNames()) do
        if name ~= Settings.GetProfileName() then out[#out + 1] = name end
    end
    return out
end

-- Everything visible depends on the profile, so rebuild all frames, then the tab.
local function Changed(message)
    A.ModuleManager.RebuildAll()
    Settings.Save()
    if message ~= nil then A.Print(message) end
    A.Modules.Options:InvalidateTab("profiles")
end

local function Report(err)
    A.Print(L[err == "exists" and "ProfileExists" or "ProfileInvalid"], "#E0B050")
end

local function Rows()
    local others = Others()
    if ProfilesTab.copyFrom == nil or not Settings.store.profiles[ProfilesTab.copyFrom] then
        ProfilesTab.copyFrom = others[1]
    end
    if ProfilesTab.deleteName == nil or not Settings.store.profiles[ProfilesTab.deleteName]
        or ProfilesTab.deleteName == Settings.GetProfileName() then
        ProfilesTab.deleteName = others[1]
    end

    local rows = {
        { type = "header", label = "ProfilesTitle" },
        { type = "text", label = "ProfilesHelp", height = 36 },
        { type = "choice", label = "ProfileActive", values = Settings.GetProfileNames,
          get = Settings.GetProfileName,
          set = function(name)
              if Settings.UseProfile(name) then Changed(L.Format("ProfileSwitched", name)) end
          end },
        { type = "input", label = "ProfileNew", button = "ProfileCreate", onSubmit = function(text)
              local name, err = Settings.CreateProfile(text)
              if name == nil then Report(err) return false end
              Settings.UseProfile(name)
              Changed(L.Format("ProfileCreated", name))
              return true
          end },
        { type = "input", label = "ProfileRename", button = "ProfileRenameButton", onSubmit = function(text)
              local name, err = Settings.RenameProfile(Settings.GetProfileName(), text)
              if name == nil then Report(err) return false end
              Changed(L.Format("ProfileRenamed", name))
              return true
          end },
    }

    if #others > 0 then
        rows[#rows + 1] = { type = "header", label = "ProfilesOthers" }
        rows[#rows + 1] = { type = "choice", label = "ProfileCopyFrom", values = others,
            get = function() return ProfilesTab.copyFrom end,
            set = function(v) ProfilesTab.copyFrom = v end }
        rows[#rows + 1] = { type = "button", label = "ProfileCopy", indent = true, confirm = true,
            onClick = function()
                if Settings.CopyProfile(ProfilesTab.copyFrom, Settings.GetProfileName()) then
                    Changed(L.Format("ProfileCopied", ProfilesTab.copyFrom))
                end
            end }
        rows[#rows + 1] = { type = "choice", label = "ProfileDeleteWhich", values = others,
            get = function() return ProfilesTab.deleteName end,
            set = function(v) ProfilesTab.deleteName = v end }
        rows[#rows + 1] = { type = "button", label = "ProfileDelete", indent = true, confirm = true,
            onClick = function()
                local name = ProfilesTab.deleteName
                if Settings.DeleteProfile(name) then
                    ProfilesTab.deleteName = nil
                    Changed(L.Format("ProfileDeleted", name))
                end
            end }
    end

    rows[#rows + 1] = { type = "header", label = "ProfileResetTitle" }
    rows[#rows + 1] = { type = "button", label = "ProfileReset", confirm = true, onClick = function()
            Settings.ResetProfile()
            Changed(L["ProfileWasReset"])
        end }
    return rows
end

Options.AddTab("profiles", "TabProfiles", Rows, 40)
