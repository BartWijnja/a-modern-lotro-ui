# Changelog

All notable changes to this project are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added (0.6.0, in testing)
- Bag window (`/amlu bags`): all backpack slots with real items (tooltips, use, drag), quality-coloured rims, search, a sorted view (game order, quality or name) and a free-slot counter.
- Wallet section with the currencies you pick.
- An option to replace the game's bags: hides them, and your bag key opens this window.

### Added (0.5.0, in testing)
- Action bars: up to six movable bars of native quickslots (two shown by default). Drag skills and items onto them; they're saved per profile.
- Per bar: slots, columns, slot size, spacing, scale, opacity, and visibility (always, only in combat, only on mouse-over). Each bar can be cleared.

### Added (0.4.0, in testing)
- Your buffs and debuffs in separate movable rows, with large icons, game tooltips and readable countdowns. Debuffs show a category colour and letter. The aura ending soonest comes first.
- Target debuffs below the target frame.
- Filters: hide long buffs, hide an aura (Shift + right-click, or by name), or show only listed auras.
- Cooldown tracker: pick skills in the options; they show with a countdown and flash when ready.
- The option tabs wrap onto two rows when there are many.

### Added (0.3.0, in testing)
- Fellowship frames: up to 6 members with name, level, morale, power, leader marker, dead/offline state and click-to-target.
- Raid frames: up to 24 compact cells in a grid. Columns, cell size and the member count from which they appear are configurable.
- A new "Group" tab in the options window.

### Added (0.2.0, in testing)
- Options window (`/amlu options`) with tabs General, Unit frames, Class, Profiles and About.
- Per frame: show/hide, scale, opacity, width, morale/power text format. Class resources can be attached or free.
- Colours (red/green/blue sliders per theme colour), name and number fonts, a language override, and debug messages in chat.
- Profiles: switch, create, rename, copy into, delete and reset, with an in-window "click again to confirm" step.
- Reset all frame positions from the options window.
- Look and feel:
  - Larger, easier-to-read text and bars, with a shadow behind the bar numbers.
  - A small combat marker.
  - Frames fade when you're idle and come back instantly (can be switched off).
  - A short flash when a Guardian response becomes available or Champion fervour is full.
  - Hover highlight on option tabs.

### Added (0.1.0, in testing)
- Player frame: name, level, morale and power with "12.3k / 15k" numbers, red trim in combat.
- Target frame: name, level colored by difficulty, morale and power; hidden without a target.
- Class resources: Champion fervour pips and stance; Guardian stance and block/parry response tiers that glow when available.
- `/amlu unlock`, `lock`, `reset` (with confirm) and `probe`.
- Numbers use the client language's decimal separator.

### Changed
- New look: soft shadows, bevelled gold trim, parchment grain and glossy bars/pips, all from original generated textures.
- The class resource frame is attached below the player frame with an even gap; dragging it detaches it.
- The debug log can be saved to a file (`/amlu savelog`, `tools\read-log.ps1`).

### Fixed
- Escape now closes the debug window (the key action is `EscapeKey`).

### Added
- Phase 0 foundation: plugin descriptor, clean Load/Unload, Core (Callbacks, Settings with
  profiles and migrations, locale-safe Serialize, Locale en/de/fr, Theme, Layout, Log, Commands).
- `/amlu` command with `help`, `debug`, `verbose` and `version`.
- Debug log window with the last 200 lines and a copyable text box.
- `tools/deploy.ps1` for test installs.
