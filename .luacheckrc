std = "lua51"
max_line_length = 120

-- The plugin's single global namespace.
globals = { "AModernLotroUI" }

read_globals = { "Turbine", "plugin", "import" }

exclude_files = { "art-src/**", "dist/**" }

files["tests/**"] = {
    -- The test harness installs stubs for the game's globals.
    globals = { "Turbine", "plugin", "import", "AModernLotroUI" },
}
