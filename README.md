# A Modern LOTRO UI

A refined, modern replacement UI for *The Lord of the Rings Online*: a Lua plugin with new
unit frames, fellowship and raid frames, class resources, buffs and cooldowns, action bars
and a combined bags + wallet window, plus a matching skin. Classic Tolkien look (dark
parchment, gold trim), modern usability.

> **Status: in testing (v0.8.0).** Every feature is built; in-game testing is under way
> before the 1.0 release.

<!-- Screenshots: add after in-game testing (player frame, raid, bags, options). -->

## Features

- **Player and target frames:** morale and power with readable numbers ("12.3k / 15k",
  percent, or both), level coloured by difficulty, red trim and a marker in combat. Out of
  combat at full health the player frame fades (optional).
- **Class resources:** Champion fervour pips with a glow at full fervour; Guardian block
  and parry responses that light up and flash when available. Stance display.
- **Fellowship and raid frames:** up to 6 members (name, level, morale, power, leader,
  dead/offline, click to target) and a compact raid grid up to 24.
- **Buffs, debuffs and cooldowns:** large icons with countdowns, debuffs marked by
  category (colour and letter), target debuffs, filters (hide long buffs, hide or only show
  named auras), and a cooldown tracker for the skills you pick.
- **Action bars:** up to six bars of real quickslots: drag skills and items on, choose
  slots, columns, size, and when to show them (always, in combat, on mouse-over).
- **Bags and wallet:** one window with every bag slot, quality colours, search, a sorted
  view, free-slot count and the currencies you choose. Can replace the game's bags.
- **Options window** (`/amlu options`): everything above is configurable, with profiles
  per character (copy, rename, reset), colours, fonts and language.
- **Unlock mode:** `/amlu unlock` shows a gold handle on every frame; drag, then
  `/amlu lock`. Positions are kept per profile and survive resolution changes.
- **Skin:** game windows in the same gold/brown style.
- English, German and French.

## Install

1. Download `AModernLotroUI-vX.Y.Z.zip`.
2. Unzip it into your LOTRO user folder, `Documents\The Lord of the Rings Online`
   (merge with the existing `Plugins` and `ui` folders). If your Documents folder is on
   OneDrive, it's under OneDrive.
3. In game, type `/plugins manager`, select **AModernLotroUI** and set it to load
   automatically. Or load it once with `/plugins load AModernLotroUI`.
4. Optional: select the skin (see below) and hide the game's windows this UI replaces.

You should see `[AMLU] A Modern LOTRO UI 0.8.0 loaded.` in chat.

## Commands

| Command | What it does |
| --- | --- |
| `/amlu` or `/amlu help` | Show the command list |
| `/amlu options` | Open the options window |
| `/amlu bags` | Open or close the bag window |
| `/amlu unlock` | Unlock frames: drag the gold handles to move them |
| `/amlu lock` | Lock frames and save their positions |
| `/amlu reset` | Put all frames back in their default place (type `/amlu reset confirm`) |
| `/amlu debug` | Show or hide the debug log window |
| `/amlu probe` | Write API details for your class and target to the debug log |
| `/amlu savelog` | Save the debug log to a file (for bug reports) |
| `/amlu verbose` | Toggle debug messages in chat |
| `/amlu version` | Show the installed version |

`/modernui` works as an alias for `/amlu`.

## The matching skin and the game's own windows

LOTRO plugins can't remove every built-in window, so the look is completed in three ways:

1. **Options > General > "The game's own windows"** hides the game's morale/power,
   target and fellowship windows, which this UI replaces. Untick an option, or unload the
   plugin, to get them back.
2. **Options > Bags > "Replace the game's bags"** hides the game's bags; your bag key then
   opens the combined bag window.
3. **The skin** restyles the game's other windows (panel backgrounds, borders, title bars)
   in the same gold/brown style. To select it: press Ctrl+O, open **UI Settings**, pick
   **A Modern LOTRO UI** under *Current User Skin*, and click **Accept**. The game only
   picks up a new or changed skin after a restart.

The game's quickslot bars can't be hidden by a plugin or the skin. If you use the plugin's
action bars, you can switch off the extra quickslot bars in the game's own options
(Ctrl+O, UI Settings) and keep only the main bar.

## FAQ

**The UI is gone after I logged in.** `/plugins load` only lasts until you log out. Use
`/plugins manager` and set AModernLotroUI to load automatically (per character).

**Can I bind keys to the plugin's action bars?** No. LOTRO doesn't allow key bindings
for plugin quickslots, so those bars are used by clicking. Keep your keybound skills on
the game's main bar.

**I hid an aura by accident.** Options > Auras > "Show again: …".

**My settings on a German or French client?** Numbers are saved in a locale-safe way,
so profiles work across client languages. Aura and skill names follow the client
language, so name filters and tracked cooldowns made on one language don't carry over.

**How do I move everything back?** Options > General > "Reset all frame positions"
(click twice), or `/amlu reset confirm`.

**Something doesn't work.** Type `/amlu savelog`, then attach the file
`PluginData\<account>\AllServers\AModernLotroUI_Log.plugindata` (in your LOTRO folder) to
your report, together with your class, level and client language.

## Reporting problems

Open an issue on GitHub with the saved log (see the FAQ), what you did, and a screenshot
if something looks wrong.

## License

[MIT](LICENSE). All textures and the skin art are original, generated by the scripts in
`art-src/`.

## Development

- Project brief, conventions, decisions and open API questions: [CLAUDE.md](CLAUDE.md)
- Install for testing: `.\tools\deploy.ps1` copies the plugin and skin into your LOTRO
  folder (it finds your real Documents folder, also with OneDrive). Then in game:
  `/plugins unload AModernLotroUI`, `/plugins load AModernLotroUI`.
- Release zip: `.\tools\package.ps1` builds `dist\AModernLotroUI-vX.Y.Z.zip`
  (add `-CompendiumId N` once there's a LoTROInterface id, for the Plugin Compendium).
- Read a saved debug log: `.\tools\read-log.ps1` (prints it and copies it to the clipboard).
- Textures and skin are generated from code (original art): `python art-src/generate_textures.py`
  and `python art-src/generate_skin.py`.
- Offline tests (Lua 5.1) and lint: `lua5.1 tests/run.lua` and `luacheck .`. Without Lua
  installed, run both in Docker (PowerShell, from the repository root):

  ```powershell
  docker run --rm -v "${PWD}:/work" -w /work alpine:3.20 sh -c "apk add --no-cache -q lua5.1 luacheck python3 >/dev/null; python3 art-src/generate_skin.py >/dev/null; lua5.1 tests/run.lua && luacheck -q ."
  ```

- Manual in-game checklists per phase: `tests/manual/phase-N.md`.
