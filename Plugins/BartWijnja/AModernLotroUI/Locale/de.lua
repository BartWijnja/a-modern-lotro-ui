-- German strings. Missing keys fall back to English.
-- TODO(localization): have a native speaker review before v1.0.0.
AModernLotroUI.Locale.Register("de", {
    LoadFailed = "A Modern LOTRO UI konnte nicht geladen werden: %s",
    LoadedMessage = "A Modern LOTRO UI %s geladen. Gib /amlu ein, um Hilfe zu erhalten.",
    HelpHeader = "A Modern LOTRO UI %s, Befehle:",
    HelpDebug = "/amlu debug: Debug-Protokollfenster ein- oder ausblenden",
    HelpVerbose = "/amlu verbose: Debug-Meldungen im Chat ein-/ausschalten",
    HelpVersion = "/amlu version: installierte Version anzeigen",
    HelpHelp = "/amlu help: diese Liste anzeigen",
    ShortHelp = "A Modern LOTRO UI (siehe /amlu help)",
    UnknownCommand = "Unbekannter Befehl \"%s\".",
    VerboseOn = "Ausführliche Protokollierung ist an.",
    VerboseOff = "Ausführliche Protokollierung ist aus.",
    VersionMessage = "A Modern LOTRO UI Version %s.",

    HelpUnlock = "/amlu unlock: Rahmen entsperren, um sie zu verschieben",
    HelpLock = "/amlu lock: Rahmen sperren und Positionen speichern",
    HelpReset = "/amlu reset: alle Rahmen an ihre Standardposition setzen",
    HelpProbe = "/amlu probe: API-Details zu Klasse und Ziel ins Debug-Protokoll schreiben",
    Unlocked = "Rahmen entsperrt. Ziehe die goldenen Griffe, dann gib /amlu lock ein.",
    Locked = "Rahmen gesperrt, Positionen gespeichert.",
    ResetConfirm = "Damit werden alle Rahmen an ihre Standardposition gesetzt. "
        .. "Gib /amlu reset confirm ein, um fortzufahren.",
    ResetDone = "Alle Rahmen sind wieder an ihrer Standardposition.",
    ProbeDone = "API-Details ins Debug-Protokoll geschrieben.",

    DecimalSeparator = ",",
    PlayerFrameName = "Spieler",
    TargetFrameName = "Ziel",
    ClassResourcesName = "Klassenressourcen",
    StanceN = "Haltung %d",
    Block = "Blocken",
    Parry = "Parieren",

    DebugTitle = "A Modern LOTRO UI: Debug-Protokoll",
    DebugClear = "Leeren",
    DebugClose = "Schließen",
    DebugCopyHint = "Kopieren: Text mit der Maus markieren und Strg+C drücken, oder In Datei speichern.",
    DebugSave = "In Datei speichern",
    HelpSaveLog = "/amlu savelog: Debug-Protokoll in eine Datei speichern (lesen mit tools\\read-log.ps1)",
    LogSaved = "Debug-Protokoll gespeichert in PluginData\\...\\AllServers\\AModernLotroUI_Log.plugindata.",
})

-- Optionsfenster (Phase 2)
AModernLotroUI.Locale.Register("de", {
    OptionsTitle = "A Modern LOTRO UI: Optionen",
    HelpOptions = "/amlu options: Optionsfenster öffnen",
    ClickToConfirm = "Zum Bestätigen erneut klicken",
    TabGeneral = "Allgemein", TabUnitFrames = "Rahmen", TabClassResources = "Klasse",
    TabProfiles = "Profile", TabAbout = "Info",
    OptGeneral = "Allgemein", OptLanguage = "Sprache", OptVerbose = "Debug-Meldungen im Chat",
    LangAuto = "Wie im Spiel", LangEn = "English", LangDe = "Deutsch", LangFr = "Français",
    OptFonts = "Schriften", OptNameFont = "Namen", OptNumberFont = "Zahlen",
    FontTrajan = "Trajan Pro", FontBookAntiqua = "Book Antiqua", FontVerdana = "Verdana", FontArial = "Arial",
    OptColors = "Farben", ColorMorale = "Moral", ColorPower = "Kraft", ColorFervour = "Inbrunst",
    ColorResponse = "Block-/Parier-Reaktion", ColorCombat = "Rand im Kampf", ColorBorder = "Rand",
    ColorBackground = "Hintergrund", ColorText = "Text", OptResetColors = "Alle Farben zurücksetzen",
    OptPositions = "Positionen",
    OptPositionsHelp = "Gib /amlu unlock ein, um Rahmen zu verschieben, dann /amlu lock zum Speichern.",
    OptResetPositions = "Alle Rahmenpositionen zurücksetzen",
    OptPlayerFrame = "Spielerrahmen", OptTargetFrame = "Zielrahmen", OptClassResources = "Klassenressourcen",
    OptEnabled = "Anzeigen", OptScale = "Größe", OptOpacity = "Deckkraft", OptWidth = "Breite",
    OptMoraleText = "Moral-Text", OptPowerText = "Kraft-Text",
    FmtValues = "12,3k / 15k", FmtPercent = "82%", FmtBoth = "12,3k / 15k  82%", FmtCurrent = "12,3k",
    OptFadeIdle = "Ausblenden im Leerlauf (außerhalb des Kampfes)", OptIdleOpacity = "Deckkraft im Leerlauf",
    OptAttach = "Unter dem Spielerrahmen anheften",
    AboutTitle = "A Modern LOTRO UI", AboutAuthor = "Von BartWijnja",
    AboutCommands = "/amlu options, /amlu unlock, /amlu lock, /amlu reset, /amlu debug, "
        .. "/amlu probe, /amlu savelog, /amlu help",
    ProfilesTitle = "Profile",
    ProfilesHelp = "Profile gelten für alle deine Charaktere. Jeder Charakter merkt sich, welches er nutzt.",
    ProfileActive = "Aktives Profil", ProfileNew = "Neues Profil", ProfileCreate = "Erstellen",
    ProfileRename = "Dieses Profil umbenennen", ProfileRenameButton = "Umbenennen",
    ProfilesOthers = "Andere Profile", ProfileCopyFrom = "Einstellungen kopieren von",
    ProfileCopy = "In dieses Profil kopieren", ProfileDeleteWhich = "Zu löschendes Profil",
    ProfileDelete = "Profil löschen", ProfileResetTitle = "Zurücksetzen",
    ProfileReset = "Dieses Profil auf Standard zurücksetzen",
    ProfileSwitched = "Profil \"%s\" wird jetzt genutzt.", ProfileCreated = "Profil \"%s\" erstellt.",
    ProfileRenamed = "Profil umbenannt in \"%s\".", ProfileCopied = "Einstellungen von \"%s\" kopiert.",
    ProfileDeleted = "Profil \"%s\" gelöscht.", ProfileWasReset = "Profil auf Standard zurückgesetzt.",
    ProfileExists = "Ein Profil mit diesem Namen gibt es schon.",
    ProfileInvalid = "Bitte gib einen Namen ein (bis zu 40 Zeichen).",
})

-- Gefährten- und Schlachtzugsrahmen (Phase 3)
AModernLotroUI.Locale.Register("de", {
    PartyFramesName = "Gemeinschaft", RaidFramesName = "Schlachtzug", TabGroup = "Gruppe",
    Offline = "Offline", Dead = "Tot",
    OptPartyFrames = "Gemeinschaftsrahmen", OptRaidFrames = "Schlachtzugsrahmen",
    OptShowSelf = "Dich selbst anzeigen", OptHideInRaid = "Ausblenden, wenn Schlachtzugsrahmen sichtbar sind",
    OptColumns = "Spalten", OptCellWidth = "Zellbreite", OptCellHeight = "Zellhöhe",
    OptMinMembers = "Anzeigen ab so vielen Mitgliedern",
})

-- Effekte und Abklingzeiten (Phase 4)
AModernLotroUI.Locale.Register("de", {
    PlayerBuffsName = "Stärkungen", PlayerDebuffsName = "Schwächungen", TargetDebuffsName = "Ziel-Schwächungen",
    CooldownsName = "Abklingzeiten", TabAuras = "Effekte", TabCooldowns = "Abklingzeiten",
    AuraHidden = "\"%s\" ist jetzt ausgeblendet. Optionen > Effekte zeigt es wieder an.",
    OptPlayerBuffs = "Deine Stärkungen", OptPlayerDebuffs = "Deine Schwächungen",
    OptTargetDebuffs = "Ziel-Schwächungen",
    OptIconSize = "Symbolgröße", OptMaxMinutes = "Stärkungen ausblenden länger als", ShowAll = "alle zeigen",
    OptAuraFilters = "Filter",
    OptAuraFiltersHelp = "Effekt ausblenden: genauen Namen eingeben oder mit Umschalt + Rechtsklick auf das Symbol. "
        .. "Namen folgen der Sprache deines Clients.",
    OptHideAura = "Effekt ausblenden", OptAdd = "Hinzufügen", OptNoHidden = "Keine ausgeblendeten Effekte.",
    OptShowAgain = "Wieder zeigen: %s",
    OptUseWhitelist = "Nur die unten aufgeführten Effekte zeigen", OptAlwaysShow = "Effekt zeigen",
    OptNoWhitelist = "Keine Effekte aufgeführt.", OptRemoveName = "Entfernen: %s",
    OptCooldowns = "Abklingzeit-Anzeige", OptOnlyCooling = "Nur Fertigkeiten mit Abklingzeit zeigen",
    OptPickSkills = "Angezeigte Fertigkeiten",
    OptPickSkillsHelp = "Hake die Fertigkeiten an, deren Abklingzeit du sehen willst.",
    OptNoSkills = "Keine erlernten Fertigkeiten mit Abklingzeit gefunden.",
})

-- Aktionsleisten (Phase 5)
AModernLotroUI.Locale.Register("de", {
    ActionBarName = "Aktionsleiste %d", TabActionBars = "Leisten", OptActionBars = "Aktionsleisten",
    OptActionBarsHelp = "Gib /amlu unlock ein, um leere Plätze zu zeigen, "
        .. "und ziehe Fertigkeiten oder Gegenstände darauf; "
        .. "sie werden pro Profil gespeichert. "
        .. "LOTRO erlaubt keine Tastenbelegung für Plugin-Leisten, sie werden per Klick benutzt.",
    OptSlots = "Plätze", OptSlotSize = "Platzgröße", OptSpacing = "Abstand", OptVisibility = "Anzeigen",
    VisAlways = "Immer", VisCombat = "Nur im Kampf", VisHover = "Nur bei Mauszeiger darüber",
    OptClearBar = "Alle Plätze dieser Leiste leeren",
})

-- Taschen und Geldbörse (Phase 6)
AModernLotroUI.Locale.Register("de", {
    BagsName = "Taschen", TabBags = "Taschen", HelpBags = "/amlu bags: Taschenfenster öffnen oder schließen",
    BagSearch = "Suchen...", BagFree = "%d / %d frei",
    Sort_none = "Spielreihenfolge", Sort_quality = "Nach Qualität", Sort_name = "Nach Name",
    WalletTitle = "Geldbörse", WalletHint = "Währungen unter Optionen > Taschen auswählen.",
    OptBags = "Taschenfenster", OptOpenBags = "Taschenfenster öffnen", OptReplaceBags = "Taschen des Spiels ersetzen",
    OptReplaceBagsHelp = "Blendet die Taschenfenster des Spiels aus; deine Taschen-Taste öffnet dann dieses Fenster. "
        .. "Ausschalten bringt die Taschen des Spiels zurück.",
    OptSort = "Sortierung (nur Ansicht)", OptWalletHelp = "Hake die Währungen an, die unter den Taschen stehen sollen.",
    OptNoWallet = "Deine Geldbörse ist leer.",
})

-- Standard-Oberfläche und Skin (Phase 7)
AModernLotroUI.Locale.Register("de", {
    OptGameUI = "Fenster des Spiels",
    OptGameUIHelp = "Blendet die Fenster des Spiels aus, die diese Oberfläche ersetzt. Sie kommen zurück, wenn du "
        .. "die Haken entfernst oder das Plugin entlädst.",
    OptHideVitals = "Moral-/Kraftfenster des Spiels ausblenden", OptHideTarget = "Zielfenster des Spiels ausblenden",
    OptHideParty = "Gemeinschaftsfenster des Spiels ausblenden",
})