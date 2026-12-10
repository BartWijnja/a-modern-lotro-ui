# Changelog

All notable changes to this project are listed here. Versions follow [Semantic Versioning](https://semver.org/).
Versions 0.3.0 to 0.8.0 were built back to back and are being tested in-game together before 1.0.0.

## [0.8.0] - in testing
### Added
- Release zip builder (`tools/package.ps1`), with an optional `.plugincompendium` for the Plugin Compendium.
- Plugin icon in the plugin manager.
- CI: luacheck and the offline tests on every push and pull request.
- Full README: features, install, commands, the skin and the game's windows, FAQ.
- MIT license. It ships in the zip as `Plugins/BartWijnja/AModernLotroUI/LICENSE.txt`.
### Changed
- The load-failure message is localized.

## [0.7.0] - in testing
### Added
- Options to hide the game's morale/power, target and fellowship windows. They come back on unload.
- A matching "A Modern LOTRO UI" skin for the game's window panels, borders and title bars.

## [0.6.0] - in testing
### Added
- Bag window (`/amlu bags`): all slots with real items, quality rims, search, a sorted view and a free-slot counter.
- Wallet section with the currencies you pick.
- An option to replace the game's bags (the bag key opens this window).

## [0.5.0] - in testing
### Added
- Up to six action bars of native quickslots (two by default), saved per profile.
- Per bar: slots, columns, size, spacing, scale, opacity, and visibility (always, in combat, mouse-over).

## [0.4.0] - in testing
### Added
- Your buffs and debuffs with countdowns and debuff categories; target debuffs below the target frame.
- Aura filters: hide long buffs, hide or only show named auras (Shift + right-click hides).
- Cooldown tracker for the skills you pick.

## [0.3.0] - in testing
### Added
- Fellowship frames (up to 6) with leader, dead/offline and click-to-target.
- Raid grid (up to 24) with configurable columns, cell size and threshold.

## [0.2.0]
### Added
- Options window (`/amlu options`) with tabs and profiles (switch, create, rename, copy, delete, reset).
- Per frame: show/hide, scale, opacity, width, text formats. Colours, fonts and a language override.
- Look and feel:
  - larger readable text and a shadow behind bar numbers;
  - a combat marker;
  - an idle fade;
  - "ready" flashes;
  - hover states.
### Fixed
- Choice buttons use our own dropdown (the game's context menu ignored clicks).

## [0.1.0]
### Added
- Player frame, target frame, and class resources (Champion fervour, Guardian block/parry).
- Unlock mode (`/amlu unlock`, `lock`, `reset`), `/amlu probe`, and `/amlu savelog` with `tools/read-log.ps1`.
- Original generated textures: shadow, gold trim, grain, gloss.
### Fixed
- Escape closes the debug window (`EscapeKey`).

## [0.0.1]
### Added
- Foundation:
  - plugin descriptor and clean load/unload;
  - Core modules: Callbacks, Settings with profiles and migrations, locale-safe Serialize, Locale en/de/fr, Theme, Layout, Log and Commands;
  - debug log window;
  - `tools/deploy.ps1`.
