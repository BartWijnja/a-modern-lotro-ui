-- German strings. Missing keys fall back to English.
-- TODO(localization): have a native speaker review before v1.0.0.
AModernLotroUI.Locale.Register("de", {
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
