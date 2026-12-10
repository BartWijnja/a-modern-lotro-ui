# Changelog

All notable changes to this project are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added (0.1.0, in testing)
- Player frame: name, level, morale and power with "12.3k / 15k" numbers, red trim in combat.
- Target frame: name, level colored by difficulty, morale and power; hidden without a target.
- Class resources: Champion fervour pips and stance; Guardian stance and block/parry response tiers that glow when available.
- `/amlu unlock`, `lock`, `reset` (with confirm) and `probe`.
- Numbers use the client language's decimal separator.

### Fixed
- Escape now closes the debug window (the key action is `EscapeKey`).

### Added
- Phase 0 foundation: plugin descriptor, clean Load/Unload, Core (Callbacks, Settings with
  profiles and migrations, locale-safe Serialize, Locale en/de/fr, Theme, Layout, Log, Commands).
- `/amlu` command with `help`, `debug`, `verbose` and `version`.
- Debug log window with the last 200 lines and a copyable text box.
- `tools/deploy.ps1` for test installs.
