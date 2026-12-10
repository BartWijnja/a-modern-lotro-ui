-- French strings. Missing keys fall back to English.
-- TODO(localization): have a native speaker review before v1.0.0.
AModernLotroUI.Locale.Register("fr", {
    LoadFailed = "A Modern LOTRO UI n'a pas pu être chargé : %s",
    LoadedMessage = "A Modern LOTRO UI %s chargé. Tapez /amlu pour l'aide.",
    HelpHeader = "A Modern LOTRO UI %s, commandes :",
    HelpDebug = "/amlu debug : afficher ou masquer la fenêtre du journal de débogage",
    HelpVerbose = "/amlu verbose : activer/désactiver les messages de débogage dans le chat",
    HelpVersion = "/amlu version : afficher la version installée",
    HelpHelp = "/amlu help : afficher cette liste",
    ShortHelp = "A Modern LOTRO UI (voir /amlu help)",
    UnknownCommand = "Commande inconnue « %s ».",
    VerboseOn = "Journalisation détaillée activée.",
    VerboseOff = "Journalisation détaillée désactivée.",
    VersionMessage = "A Modern LOTRO UI version %s.",

    HelpUnlock = "/amlu unlock : déverrouiller les cadres pour les déplacer",
    HelpLock = "/amlu lock : verrouiller les cadres et enregistrer leur position",
    HelpReset = "/amlu reset : remettre tous les cadres à leur place par défaut",
    HelpProbe = "/amlu probe : écrire les détails de l'API (classe, cible) dans le journal",
    Unlocked = "Cadres déverrouillés. Faites glisser les poignées dorées, puis tapez /amlu lock.",
    Locked = "Cadres verrouillés, positions enregistrées.",
    ResetConfirm = "Tous les cadres vont reprendre leur place par défaut. Tapez /amlu reset confirm pour continuer.",
    ResetDone = "Tous les cadres ont repris leur place par défaut.",
    ProbeDone = "Détails de l'API écrits dans le journal de débogage.",

    DecimalSeparator = ",",
    PlayerFrameName = "Joueur",
    TargetFrameName = "Cible",
    ClassResourcesName = "Ressources de classe",
    StanceN = "Posture %d",
    Block = "Blocage",
    Parry = "Parade",

    DebugTitle = "A Modern LOTRO UI : journal de débogage",
    DebugClear = "Effacer",
    DebugClose = "Fermer",
    DebugCopyHint = "Pour copier : sélectionnez le texte à la souris puis Ctrl+C, ou Enregistrer.",
    DebugSave = "Enregistrer",
    HelpSaveLog = "/amlu savelog : enregistrer le journal dans un fichier (à lire avec tools\\read-log.ps1)",
    LogSaved = "Journal enregistré dans PluginData\\...\\AllServers\\AModernLotroUI_Log.plugindata.",
})

-- Fenêtre d'options (Phase 2)
AModernLotroUI.Locale.Register("fr", {
    OptionsTitle = "A Modern LOTRO UI : options",
    HelpOptions = "/amlu options : ouvrir la fenêtre d'options",
    ClickToConfirm = "Cliquez encore pour confirmer",
    TabGeneral = "Général", TabUnitFrames = "Cadres", TabClassResources = "Classe",
    TabProfiles = "Profils", TabAbout = "À propos",
    OptGeneral = "Général", OptLanguage = "Langue", OptVerbose = "Messages de débogage dans le chat",
    LangAuto = "Comme le jeu", LangEn = "English", LangDe = "Deutsch", LangFr = "Français",
    OptFonts = "Polices", OptNameFont = "Noms", OptNumberFont = "Nombres",
    FontTrajan = "Trajan Pro", FontBookAntiqua = "Book Antiqua", FontVerdana = "Verdana", FontArial = "Arial",
    OptColors = "Couleurs", ColorMorale = "Moral", ColorPower = "Puissance", ColorFervour = "Ferveur",
    ColorResponse = "Réaction blocage / parade", ColorCombat = "Bordure en combat", ColorBorder = "Bordure",
    ColorBackground = "Fond", ColorText = "Texte", OptResetColors = "Réinitialiser les couleurs",
    OptPositions = "Positions",
    OptPositionsHelp = "Tapez /amlu unlock pour déplacer les cadres, puis /amlu lock pour enregistrer.",
    OptResetPositions = "Réinitialiser la position des cadres",
    OptPlayerFrame = "Cadre du joueur", OptTargetFrame = "Cadre de la cible",
    OptClassResources = "Ressources de classe",
    OptEnabled = "Afficher", OptScale = "Taille", OptOpacity = "Opacité", OptWidth = "Largeur",
    OptMoraleText = "Texte du moral", OptPowerText = "Texte de la puissance",
    FmtValues = "12,3k / 15k", FmtPercent = "82%", FmtBoth = "12,3k / 15k  82%", FmtCurrent = "12,3k",
    OptFadeIdle = "Estomper au repos (hors combat)", OptIdleOpacity = "Opacité au repos",
    OptAttach = "Attacher sous le cadre du joueur",
    AboutTitle = "A Modern LOTRO UI", AboutAuthor = "Par BartWijnja",
    AboutCommands = "/amlu options, /amlu unlock, /amlu lock, /amlu reset, /amlu debug, "
        .. "/amlu probe, /amlu savelog, /amlu help",
    ProfilesTitle = "Profils",
    ProfilesHelp = "Les profils sont partagés par tous vos personnages. Chacun retient celui qu'il utilise.",
    ProfileActive = "Profil utilisé", ProfileNew = "Nouveau profil", ProfileCreate = "Créer",
    ProfileRename = "Renommer ce profil", ProfileRenameButton = "Renommer",
    ProfilesOthers = "Autres profils", ProfileCopyFrom = "Copier les réglages de",
    ProfileCopy = "Copier dans ce profil", ProfileDeleteWhich = "Profil à supprimer",
    ProfileDelete = "Supprimer le profil", ProfileResetTitle = "Réinitialiser",
    ProfileReset = "Réinitialiser ce profil",
    ProfileSwitched = "Profil « %s » utilisé.", ProfileCreated = "Profil « %s » créé.",
    ProfileRenamed = "Profil renommé en « %s ».", ProfileCopied = "Réglages copiés depuis « %s ».",
    ProfileDeleted = "Profil « %s » supprimé.", ProfileWasReset = "Profil réinitialisé.",
    ProfileExists = "Un profil porte déjà ce nom.",
    ProfileInvalid = "Veuillez saisir un nom (40 caractères au maximum).",
})

-- Cadres de communauté et de raid (Phase 3)
AModernLotroUI.Locale.Register("fr", {
    PartyFramesName = "Communauté", RaidFramesName = "Raid", TabGroup = "Groupe",
    Offline = "Hors ligne", Dead = "Mort",
    OptPartyFrames = "Cadres de communauté", OptRaidFrames = "Cadres de raid",
    OptShowSelf = "Vous inclure", OptHideInRaid = "Masquer quand les cadres de raid sont affichés",
    OptColumns = "Colonnes", OptCellWidth = "Largeur des cases", OptCellHeight = "Hauteur des cases",
    OptMinMembers = "Afficher à partir de ce nombre de membres",
})

-- Effets et temps de recharge (Phase 4)
AModernLotroUI.Locale.Register("fr", {
    PlayerBuffsName = "Bonus", PlayerDebuffsName = "Malus", TargetDebuffsName = "Malus de la cible",
    CooldownsName = "Recharges", TabAuras = "Effets", TabCooldowns = "Recharges",
    AuraHidden = "« %s » est masqué. Options > Effets permet de le réafficher.",
    OptPlayerBuffs = "Vos bonus", OptPlayerDebuffs = "Vos malus", OptTargetDebuffs = "Malus de la cible",
    OptIconSize = "Taille des icônes", OptMaxMinutes = "Masquer les bonus de plus de", ShowAll = "tout afficher",
    OptAuraFilters = "Filtres",
    OptAuraFiltersHelp = "Masquer un effet : tapez son nom exact, ou Maj + clic droit sur son icône. "
        .. "Les noms suivent la langue de votre client.",
    OptHideAura = "Masquer l'effet", OptAdd = "Ajouter", OptNoHidden = "Aucun effet masqué.",
    OptShowAgain = "Réafficher : %s",
    OptUseWhitelist = "N'afficher que les effets listés ci-dessous", OptAlwaysShow = "Afficher l'effet",
    OptNoWhitelist = "Aucun effet listé.", OptRemoveName = "Retirer : %s",
    OptCooldowns = "Suivi des recharges", OptOnlyCooling = "N'afficher que les compétences en recharge",
    OptPickSkills = "Compétences suivies",
    OptPickSkillsHelp = "Cochez les compétences dont vous voulez voir la recharge.",
    OptNoSkills = "Aucune compétence apprise avec recharge trouvée.",
})

-- Barres d'action (Phase 5)
AModernLotroUI.Locale.Register("fr", {
    ActionBarName = "Barre d'action %d", TabActionBars = "Barres", OptActionBars = "Barres d'action",
    OptActionBarsHelp = "Tapez /amlu unlock pour afficher les emplacements vides, "
        .. "puis glissez-y des compétences ou objets ; "
        .. "ils sont enregistrés par profil. "
        .. "LOTRO ne permet pas de raccourcis clavier pour les barres de plugin : utilisez-les en cliquant.",
    OptSlots = "Emplacements", OptSlotSize = "Taille", OptSpacing = "Espacement", OptVisibility = "Afficher",
    VisAlways = "Toujours", VisCombat = "En combat seulement", VisHover = "Au survol seulement",
    OptClearBar = "Vider tous les emplacements de cette barre",
})

-- Sacs et portefeuille (Phase 6)
AModernLotroUI.Locale.Register("fr", {
    BagsName = "Sacs", TabBags = "Sacs", HelpBags = "/amlu bags : ouvrir ou fermer la fenêtre des sacs",
    BagSearch = "Rechercher...", BagFree = "%d / %d libres",
    Sort_none = "Ordre du jeu", Sort_quality = "Par qualité", Sort_name = "Par nom",
    WalletTitle = "Portefeuille", WalletHint = "Choisissez les monnaies dans Options > Sacs.",
    OptBags = "Fenêtre des sacs", OptOpenBags = "Ouvrir la fenêtre des sacs",
    OptReplaceBags = "Remplacer les sacs du jeu",
    OptReplaceBagsHelp = "Masque les sacs du jeu ; votre touche des sacs ouvre alors cette fenêtre. "
        .. "Décochez pour retrouver les sacs du jeu.",
    OptSort = "Tri (affichage seulement)", OptWalletHelp = "Cochez les monnaies à afficher sous vos sacs.",
    OptNoWallet = "Votre portefeuille est vide.",
})

-- Interface du jeu et skin (Phase 7)
AModernLotroUI.Locale.Register("fr", {
    OptGameUI = "Fenêtres du jeu",
    OptGameUIHelp = "Masque les fenêtres du jeu que cette interface remplace. Elles reviennent si vous décochez "
        .. "ou déchargez le plugin.",
    OptHideVitals = "Masquer la fenêtre moral/puissance du jeu", OptHideTarget = "Masquer la fenêtre de cible du jeu",
    OptHideParty = "Masquer la fenêtre de communauté du jeu",
})