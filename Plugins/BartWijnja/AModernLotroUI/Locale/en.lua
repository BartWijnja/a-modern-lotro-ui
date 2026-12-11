-- English strings (the fallback for every other language).
AModernLotroUI.Locale.Register("en", {
    LoadedMessage = "A Modern LOTRO UI %s loaded. Type /amlu for help.",
    LoadFailed = "A Modern LOTRO UI failed to load: %s",
    HelpHeader = "A Modern LOTRO UI %s, commands:",
    HelpDebug = "/amlu debug: show or hide the debug log window",
    HelpVerbose = "/amlu verbose: toggle debug messages in chat",
    HelpVersion = "/amlu version: show the installed version",
    HelpHelp = "/amlu help: show this list",
    ShortHelp = "A Modern LOTRO UI (try /amlu help)",
    UnknownCommand = "Unknown command \"%s\".",
    VerboseOn = "Verbose logging is on.",
    VerboseOff = "Verbose logging is off.",
    VersionMessage = "A Modern LOTRO UI version %s.",

    HelpUnlock = "/amlu unlock: unlock frames so you can drag them",
    HelpLock = "/amlu lock: lock frames and save their positions",
    HelpReset = "/amlu reset: put all frames back in their default place",
    HelpProbe = "/amlu probe: write API details for your class and target to the debug log",
    Unlocked = "Frames unlocked. Drag the gold handles, then type /amlu lock.",
    Locked = "Frames locked, positions saved.",
    ResetConfirm = "This puts every frame back in its default place. Type /amlu reset confirm to continue.",
    ResetDone = "All frames are back in their default place.",
    ProbeDone = "API details written to the debug log.",

    DecimalSeparator = ".",
    PlayerFrameName = "Player",
    TargetFrameName = "Target",
    ClassResourcesName = "Class resources",
    StanceN = "Stance %d",
    Block = "Block",
    Parry = "Parry",

    DebugTitle = "A Modern LOTRO UI: debug log",
    DebugClear = "Clear",
    DebugClose = "Close",
    DebugCopyHint = "To copy: select text with the mouse and press Ctrl+C, or click Save to file.",
    DebugSave = "Save to file",
    HelpSaveLog = "/amlu savelog: save the debug log to a file (read it with tools\\read-log.ps1)",
    LogSaved = "Debug log saved to PluginData\\...\\AllServers\\AModernLotroUI_Log.plugindata.",
})

-- Options window (Phase 2)
AModernLotroUI.Locale.Register("en", {
    OptionsTitle = "A Modern LOTRO UI: options",
    HelpOptions = "/amlu options: open the options window",
    ClickToConfirm = "Click again to confirm",
    TabGeneral = "General", TabUnitFrames = "Unit frames", TabClassResources = "Class",
    TabProfiles = "Profiles", TabAbout = "About",
    OptGeneral = "General", OptLanguage = "Language", OptVerbose = "Debug messages in chat",
    LangAuto = "Same as the game", LangEn = "English", LangDe = "Deutsch", LangFr = "Français",
    OptFonts = "Fonts", OptNameFont = "Names", OptNumberFont = "Numbers",
    FontTrajan = "Trajan Pro", FontBookAntiqua = "Book Antiqua", FontVerdana = "Verdana", FontArial = "Arial",
    OptColors = "Colours", ColorMorale = "Morale", ColorPower = "Power", ColorFervour = "Fervour",
    ColorResponse = "Block / parry response", ColorCombat = "Trim in combat", ColorBorder = "Trim",
    ColorBackground = "Background", ColorText = "Text", OptResetColors = "Reset all colours",
    OptPositions = "Positions",
    OptPositionsHelp = "Type /amlu unlock to drag frames, then /amlu lock to save.",
    OptResetPositions = "Reset all frame positions",
    OptPlayerFrame = "Player frame", OptTargetFrame = "Target frame", OptClassResources = "Class resources",
    OptEnabled = "Show", OptScale = "Scale", OptOpacity = "Opacity", OptWidth = "Width",
    OptMoraleText = "Morale text", OptPowerText = "Power text",
    FmtValues = "12.3k / 15k", FmtPercent = "82%", FmtBoth = "12.3k / 15k  82%", FmtCurrent = "12.3k",
    OptFadeIdle = "Fade when idle (out of combat, nothing to watch)", OptIdleOpacity = "Idle opacity",
    OptAttach = "Attach below the player frame",
    AboutTitle = "A Modern LOTRO UI", AboutAuthor = "By BartWijnja",
    AboutCommands = "/amlu options, /amlu unlock, /amlu lock, /amlu reset, /amlu debug, "
        .. "/amlu probe, /amlu savelog, /amlu help",
    ProfilesTitle = "Profiles",
    ProfilesHelp = "Profiles are shared by all your characters. Each character remembers which one it uses.",
    ProfileActive = "Profile in use", ProfileNew = "New profile", ProfileCreate = "Create",
    ProfileRename = "Rename this profile", ProfileRenameButton = "Rename",
    ProfilesOthers = "Other profiles", ProfileCopyFrom = "Copy settings from",
    ProfileCopy = "Copy into this profile", ProfileDeleteWhich = "Profile to delete",
    ProfileDelete = "Delete profile", ProfileResetTitle = "Reset", ProfileReset = "Reset this profile to defaults",
    ProfileSwitched = "Now using profile \"%s\".", ProfileCreated = "Created profile \"%s\".",
    ProfileRenamed = "Profile renamed to \"%s\".", ProfileCopied = "Copied settings from \"%s\".",
    ProfileDeleted = "Deleted profile \"%s\".", ProfileWasReset = "Profile reset to defaults.",
    ProfileExists = "A profile with that name already exists.",
    ProfileInvalid = "Please type a name (up to 40 characters).",
})

-- Fellowship and raid frames (Phase 3)
AModernLotroUI.Locale.Register("en", {
    PartyFramesName = "Fellowship", RaidFramesName = "Raid", TabGroup = "Group",
    Offline = "Offline", Dead = "Dead",
    OptPartyFrames = "Fellowship frames", OptRaidFrames = "Raid frames",
    OptShowSelf = "Include yourself", OptHideInRaid = "Hide when the raid frames are shown",
    OptColumns = "Columns", OptCellWidth = "Cell width", OptCellHeight = "Cell height",
    OptMinMembers = "Show from this many members",
})

-- Auras and cooldowns (Phase 4)
AModernLotroUI.Locale.Register("en", {
    PlayerBuffsName = "Buffs", PlayerDebuffsName = "Debuffs", TargetDebuffsName = "Target debuffs",
    CooldownsName = "Cooldowns", TabAuras = "Auras", TabCooldowns = "Cooldowns",
    AuraHidden = "\"%s\" is hidden now. Options > Auras shows it again.",
    OptPlayerBuffs = "Your buffs", OptPlayerDebuffs = "Your debuffs", OptTargetDebuffs = "Target debuffs",
    OptIconSize = "Icon size", OptMaxMinutes = "Hide buffs longer than", ShowAll = "show all",
    OptAuraFilters = "Filters",
    OptAuraFiltersHelp = "Hide an aura: type its exact name, or hold Shift and right-click its icon. "
        .. "Names follow your client's language.",
    OptHideAura = "Hide aura", OptAdd = "Add", OptNoHidden = "No hidden auras.", OptShowAgain = "Show again: %s",
    OptUseWhitelist = "Only show the auras listed below", OptAlwaysShow = "Show aura",
    OptNoWhitelist = "No auras listed.", OptRemoveName = "Remove: %s",
    OptCooldowns = "Cooldown tracker", OptOnlyCooling = "Only show skills on cooldown",
    OptPickSkills = "Skills to track",
    OptPickSkillsHelp = "Tick the skills whose cooldown you want to see. The list shows your trained skills.",
    OptNoSkills = "No trained skills with a cooldown were found.",
})

-- Action bars (Phase 5)
AModernLotroUI.Locale.Register("en", {
    ActionBarName = "Action bar %d", TabActionBars = "Action bars", OptActionBars = "Action bars",
    OptActionBarsHelp = "Type /amlu unlock to show empty slots, then drag skills or items onto them; "
        .. "they are saved per profile. "
        .. "LOTRO doesn't let plugin bars have key bindings, so these are used by clicking.",
    OptSlots = "Slots", OptSlotSize = "Slot size", OptSpacing = "Spacing", OptVisibility = "Show",
    VisAlways = "Always", VisCombat = "Only in combat", VisHover = "Only on mouse-over",
    OptClearBar = "Clear all slots of this bar",
})

-- Bags and wallet (Phase 6)
AModernLotroUI.Locale.Register("en", {
    BagsName = "Bags", TabBags = "Bags", HelpBags = "/amlu bags: open or close the bag window",
    BagSearch = "Search...", BagFree = "%d / %d free",
    Sort_none = "Game order", Sort_quality = "By quality", Sort_name = "By name",
    WalletTitle = "Wallet", WalletHint = "Pick currencies in Options > Bags.",
    OptBags = "Bag window", OptOpenBags = "Open the bag window", OptReplaceBags = "Replace the game's bags",
    OptReplaceBagsHelp = "Hides the game's bag windows; your bag key then opens this window. "
        .. "Switch off to get the game's bags back.",
    OptSort = "Sort (view only)", OptWalletHelp = "Tick the currencies to show under your bags.",
    OptNoWallet = "Your wallet is empty.",
})

-- Default game UI and skin (Phase 7)
AModernLotroUI.Locale.Register("en", {
    OptGameUI = "The game's own windows",
    OptGameUIHelp = "Hide the game's windows that this UI replaces. They come back when you untick these "
        .. "or unload the plugin.",
    OptHideVitals = "Hide the game's morale/power window", OptHideTarget = "Hide the game's target window",
    OptHideParty = "Hide the game's fellowship window",
})