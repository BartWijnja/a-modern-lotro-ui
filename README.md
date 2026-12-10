# A Modern LOTRO UI

A refined, modern replacement UI for *The Lord of the Rings Online*: a Lua plugin with
new unit frames, class resources, auras, action bars and a combined bags + wallet window,
plus a matching skin. Classic Tolkien look, modern usability.

> **Status: early development (v0.2.0).** Player frame, target frame, class resources
> (Champion fervour, Guardian block/parry responses) and an in-game options window with
> profiles. Not ready for general use yet.

## Commands

| Command | What it does |
| --- | --- |
| `/amlu` or `/amlu help` | Show the command list |
| `/amlu options` | Open the options window (frames, colours, fonts, language, profiles) |
| `/amlu unlock` | Unlock frames: drag the gold handles to move them |
| `/amlu lock` | Lock frames and save their positions |
| `/amlu reset` | Put all frames back in their default place (asks you to type `/amlu reset confirm`) |
| `/amlu debug` | Show or hide the debug log window |
| `/amlu probe` | Write API details for your class and target to the debug log (for bug reports) |
| `/amlu verbose` | Toggle debug messages in chat |
| `/amlu version` | Show the installed version |

`/modernui` works as an alias for `/amlu`.

## Install for testing

1. Run the deploy script from the repository root (PowerShell):

   ```powershell
   .\tools\deploy.ps1
   ```

   It copies `Plugins\BartWijnja\...` into
   `Documents\The Lord of the Rings Online\Plugins\` (it finds your real Documents
   folder, also when it is redirected to OneDrive). Use `-LotroPath "<folder>"` if your
   LOTRO user folder lives somewhere else.

   To install by hand instead, copy the `Plugins` folder from this repository into
   `Documents\The Lord of the Rings Online\` and merge it with the existing one.

2. In game, type:

   ```
   /plugins refresh
   /plugins load AModernLotroUI
   ```

   After changing files, run the deploy script again, then
   `/plugins unload AModernLotroUI` and load it again. `/plugins manager` works too.

   `/plugins load` only lasts until you log out. To load the plugin automatically on every
   login, open `/plugins manager`, select **AModernLotroUI** and turn on automatic loading
   (this is set per character).

3. You should see `[AMLU] A Modern LOTRO UI 0.7.0 loaded.` in chat. `/amlu debug` opens
   the debug log window.

## The matching skin and the game's own windows

LOTRO plugins can't remove every built-in window, so the look is completed in three ways:

1. **Options > General > "The game's own windows"** hides the game's morale/power,
   target and fellowship windows, which this UI replaces. Untick an option, or unload
   the plugin, to get them back.
2. **Options > Bags > "Replace the game's bags"** hides the game's bags; your bag key
   then opens the combined bag window.
3. **The skin** restyles the game's other windows (panel backgrounds, borders, title
   bars) in the same gold/brown style. To select it: press Ctrl+O, open **UI Settings**,
   pick **A Modern LOTRO UI** under *Current User Skin*, and click **Accept**. The game
   only picks up a new or changed skin after a restart.

The game's quickslot bars can't be hidden by a plugin or the skin. If you use the plugin's
action bars, you can switch off the extra quickslot bars in the game's own options
(Ctrl+O, UI Settings) and keep only the main bar.

## Reporting problems

Open `/amlu debug`, click the log, press Ctrl+A and Ctrl+C, and paste the text into your
issue together with your class, level and client language.

## Development

- Project brief and conventions: [CLAUDE.md](CLAUDE.md)
- Offline tests (Lua 5.1): `lua5.1 tests/run.lua` from the repository root
- Lint: `luacheck .`
- Textures are generated, not drawn: `python art-src/generate_textures.py` rewrites`n  `Plugins/BartWijnja/AModernLotroUI/Resources/*.tga` and `art-src/preview.png`.
- Without Lua installed, run both in Docker (PowerShell, from the repository root):

  ```powershell
  docker run --rm -v "${PWD}:/work" -w /work alpine:3.20 sh -c "apk add --no-cache -q lua5.1 luacheck >/dev/null; lua5.1 tests/run.lua && luacheck -q ."
  ```
