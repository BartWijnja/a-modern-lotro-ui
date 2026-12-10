-- What the options window shows: tabs and their rows (see Core/Options.lua
-- for the row format). Profiles has its own file (ProfilesTab.lua).

local A = AModernLotroUI
local L = A.L
local Options = A.Options

local TEXT_FORMATS = { "values", "percent", "both", "current" }
local TEXT_FORMAT_LABELS = { "FmtValues", "FmtPercent", "FmtBoth", "FmtCurrent" }

local function Percent(v)
    return A.Format.Decimal(v * 100, 0) .. "%"
end

local function Times(v)
    return A.Format.Decimal(v, 2) .. "x"
end

-- Rows every movable frame shares: on/off, scale, opacity, width.
local function FrameRows(module, header, extra)
    local rows = {
        { type = "header", label = header },
        { type = "toggle", label = "OptEnabled", scope = "module", module = module, key = "enabled" },
        { type = "range", label = "OptScale", scope = "module", module = module, key = "scale",
          min = 0.5, max = 2, step = 0.05, format = Times },
        { type = "range", label = "OptOpacity", scope = "module", module = module, key = "opacity",
          min = 0.2, max = 1, step = 0.05, format = Percent },
    }
    if not (extra and extra.noWidth) then
        rows[#rows + 1] = { type = "range", label = "OptWidth", scope = "module", module = module, key = "width",
          min = 160, max = 400, step = 4, apply = extra and extra.widthApply or "apply" }
    end
    for _, row in ipairs(extra and extra.rows or {}) do
        rows[#rows + 1] = row
    end
    return rows
end

local function Concat(...)
    local out = {}
    for _, list in ipairs({ ... }) do
        for _, row in ipairs(list) do out[#out + 1] = row end
    end
    return out
end

local function FadeRows(module)
    return {
        { type = "toggle", label = "OptFadeIdle", scope = "module", module = module, key = "fadeIdle" },
        { type = "range", label = "OptIdleOpacity", scope = "module", module = module, key = "idleOpacity",
          min = 0, max = 1, step = 0.05, format = Percent },
    }
end

local function TextFormat(module, key, label)
    return { type = "choice", label = label, scope = "module", module = module, key = key,
             values = TEXT_FORMATS, labels = TEXT_FORMAT_LABELS }
end

local function Color(key, label)
    return { type = "color", label = label, scope = "color", key = key }
end

Options.AddTab("general", "TabGeneral", {
    { type = "header", label = "OptGeneral" },
    { type = "choice", label = "OptLanguage", scope = "general", key = "language", apply = "rebuild",
      values = { "auto", "en", "de", "fr" }, labels = { "LangAuto", "LangEn", "LangDe", "LangFr" },
      onChange = function()
          A.ModuleManager.ApplyGlobals()
          A.Modules.Options:RequestRelabel()
      end },
    { type = "toggle", label = "OptVerbose", scope = "general", key = "verbose",
      onChange = function(v) A.Log.SetVerbose(v) end },

    { type = "header", label = "OptFonts" },
    { type = "choice", label = "OptNameFont", scope = "font", key = "name",
      values = { "TrajanPro16", "BookAntiqua16", "Verdana16" },
      labels = { "FontTrajan", "FontBookAntiqua", "FontVerdana" } },
    { type = "choice", label = "OptNumberFont", scope = "font", key = "number",
      values = { "Verdana16", "Arial16", "BookAntiqua16" },
      labels = { "FontVerdana", "FontArial", "FontBookAntiqua" } },

    { type = "header", label = "OptColors" },
    Color("morale", "ColorMorale"),
    Color("power", "ColorPower"),
    Color("fervour", "ColorFervour"),
    Color("guardianResponse", "ColorResponse"),
    Color("combat", "ColorCombat"),
    Color("border", "ColorBorder"),
    Color("background", "ColorBackground"),
    Color("text", "ColorText"),
    { type = "button", label = "OptResetColors", confirm = true, onClick = function()
          local profile = A.Settings.Get()
          profile.theme = profile.theme or {}
          profile.theme.colors = {}
          Options.RequestRebuild()
      end },

    { type = "header", label = "OptGameUI" },
    { type = "text", label = "OptGameUIHelp", height = 36 },
    { type = "toggle", label = "OptHideVitals", scope = "module", module = "DefaultUI", key = "hideVitals" },
    { type = "toggle", label = "OptHideTarget", scope = "module", module = "DefaultUI", key = "hideTarget" },
    { type = "toggle", label = "OptHideParty", scope = "module", module = "DefaultUI", key = "hideParty" },

    { type = "header", label = "OptPositions" },
    { type = "text", label = "OptPositionsHelp", height = 36 },
    { type = "button", label = "OptResetPositions", confirm = true, onClick = function()
          A.Commands.ResetPositions()
          A.Print(L["ResetDone"])
      end },
}, 10)

Options.AddTab("unitframes", "TabUnitFrames", Concat(
    FrameRows("PlayerFrame", "OptPlayerFrame", { rows = Concat({
        TextFormat("PlayerFrame", "textFormat", "OptMoraleText"),
        TextFormat("PlayerFrame", "powerFormat", "OptPowerText"),
    }, FadeRows("PlayerFrame")) }),
    FrameRows("TargetFrame", "OptTargetFrame", { rows = {
        TextFormat("TargetFrame", "textFormat", "OptMoraleText"),
        TextFormat("TargetFrame", "powerFormat", "OptPowerText"),
    } })
), 20)

Options.AddTab("classresources", "TabClassResources", FrameRows("ClassResources", "OptClassResources", {
    -- The handler lays itself out for the width it is created with.
    widthApply = "restart",
    rows = Concat(FadeRows("ClassResources"), {
        { type = "toggle", label = "OptAttach",
          get = function()
              return A.Settings.Get().modules.ClassResources.anchor == "PlayerFrame"
          end,
          set = function(on)
              local s = A.Settings.Get().modules.ClassResources
              if not on then
                  -- Keep the frame where it is now instead of jumping to old fractions.
                  local frame = A.Layout.GetFrame("ClassResources")
                  if frame ~= nil then frame:StorePosition() end
              end
              s.anchor = on and "PlayerFrame" or false
          end,
          module = "ClassResources" },
    }),
}), 30)

local function Range(module, key, label, min, max, step)
    return { type = "range", label = label, scope = "module", module = module, key = key,
             min = min, max = max, step = step }
end

Options.AddTab("group", "TabGroup", Concat(
    FrameRows("PartyFrames", "OptPartyFrames", { rows = {
        { type = "toggle", label = "OptShowSelf", scope = "module", module = "PartyFrames", key = "showSelf" },
        { type = "toggle", label = "OptHideInRaid", scope = "module", module = "PartyFrames", key = "hideInRaid" },
        TextFormat("PartyFrames", "textFormat", "OptMoraleText"),
    } }),
    FrameRows("RaidFrames", "OptRaidFrames", { noWidth = true, rows = {
        Range("RaidFrames", "columns", "OptColumns", 1, 12, 1),
        Range("RaidFrames", "cellWidth", "OptCellWidth", 60, 160, 4),
        Range("RaidFrames", "cellHeight", "OptCellHeight", 24, 60, 2),
        Range("RaidFrames", "minMembers", "OptMinMembers", 2, 13, 1),
    } })
), 25)

Options.AddTab("about", "TabAbout", {
    { type = "header", label = "AboutTitle" },
    { type = "text", height = 24, color = "text",
      text = function() return L.Format("VersionMessage", A.VERSION) end },
    { type = "text", label = "AboutAuthor", height = 24 },
    { type = "text", label = "AboutCommands", height = 150 },
}, 50)
