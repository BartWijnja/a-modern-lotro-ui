# A Modern LOTRO UI — project brief for Claude Code

This file is the single source of truth for this repository. Read it fully before writing code, and keep it up to date as decisions are made (add them to **Decision log** at the bottom).

**Read [DESIGN.md](DESIGN.md) too.** It sets how everything must look and feel: layout zones, information tiers, the color palette, spacing, components, motion, and the mock-first process with its review checklist. Where DESIGN.md and the visual notes in §1 below differ, DESIGN.md wins.

- **Repo:** `BartWijnja/a-modern-lotro-ui`
- **Author (in plugin metadata):** BartWijnja
- **Display name:** A Modern LOTRO UI
- **Internal identifier:** `AModernLotroUI` (Lua package paths use dots, so no hyphens in folder or package names)
- **Slash command:** `/amlu` (alias `/modernui`)
- **Audience:** public release on LOTRO Interface (lotrointerface.com). Treat everything as code other people will install: polished, configurable, no hard-coded personal setup.

## 1. What we are building

A replacement UI for *The Lord of the Rings Online*, made of two parts that ship in one zip:

1. **A Lua plugin** (`AModernLotroUI`) that adds new, better UI elements: unit frames, action bars, buff/debuff/cooldown tracking, and a combined bags + wallet window.
2. **A matching skin** (`AModernLotroUI` skin) that restyles, shrinks or hides the default windows the plugin replaces or doesn't touch, so the whole screen looks consistent.

Lua plugins **cannot switch off most built-in windows**. Hiding or shrinking the default versions of replaced elements is the skin's job (plus instructions telling players which options to turn off). Keep that split in mind for every module.

### Visual direction: refined Tolkien theme
Modern usability, classic look. Not flat/ElvUI.
- Dark parchment / deep brown backgrounds with subtle texture, thin gold or bronze trims, soft shadows.
- Serif display font for titles (LOTRO's Trajan Pro / Book Antiqua style fonts); readable sans font for numbers.
- Much tidier than the default: consistent spacing grid (4 px), aligned edges, fewer ornaments, clear hierarchy, larger and readable numbers.
- Health = deep red, power = blue, class resources with their own accent colors. All colors live in one theme table so players can change them.
- Every frame must remain readable at the game's Global UI Scale settings (added in Update 46.1, early 2026; plugins scale with the global setting by default). Test at 100% and at a large scale.

### Classes the author plays (test these first, but support all classes)
- **Guardian:** stance display; **block / parry / evade reactive "response" events**, which unlock skills and matter a lot for the rotation. Make them very visible (glow or flash near the player frame or action bar).
- **Champion:** **fervour pips** (0–5) and current stance (Fervour / Glory / Ardour or whatever the current class build calls them).
- Other classes: show their resource if the API exposes it (Rune-keeper attunement, Beorning wrath, Hunter focus, Captain readied states, Lore-master pet, Brawler mettle, etc.). If not exposed, degrade gracefully and show nothing.

## 2. Platform and technical facts

- LOTRO plugins run **Lua 5.1** in a sandbox. There is **no `io`, no `os.execute`, no networking, no `require` of arbitrary files.** Use the game's `import "Path.To.File"` (dotted path relative to the `Plugins` folder, no `.lua`).
- API packages: `Turbine`, `Turbine.Gameplay`, `Turbine.UI`, `Turbine.UI.Lotro` (plus `Turbine.Gameplay.Attributes` for class attributes).
- **Never invent API calls.** The API surface is small and some names are counter-intuitive. Before using a function or event, confirm it exists in the official Turbine API docs (the `Turbine` docs zip distributed via the LOTRO forums / LOTRO Interface) or in the LOTRO Interface wiki API reference (`lotrointerface.com/wiki`, "LotRO API Reference"). If you can't verify something, write the code defensively (check for `nil` before calling) and add it to **Open API questions** in this file so the author can check it in-game.
- **Events are single-slot fields** (for example `player.MoraleChanged = function(sender, args) ... end`). Assigning one overwrites any other handler, including other plugins'. Write and always use an `AddCallback(object, eventName, fn)` / `RemoveCallback(...)` helper that supports multiple handlers, and **remove every callback in the plugin's Unload handler**.
- Plugins get a `plugin` global. Use `plugin.Load` / `plugin.Unload` for startup and teardown.
- Saved data: `Turbine.PluginData.Save(scope, key, table)` and `.Load(...)` with `Turbine.DataScope.Character`, `.Server` or `.Account`. **Known gotcha:** on German and French clients, numbers can be saved with a decimal comma and fail to load correctly. Serialize all numbers as strings (or use a small encoder) and parse them back with a locale-safe function. Write a unit test for this.
- Debug output: `Turbine.Shell.WriteLine(text)` writes to the chat window. Slash commands: `Turbine.ShellCommand` + `Turbine.Shell.AddCommand("amlu;modernui", cmd)`, removed on unload.
- Per-frame work: `control:SetWantsUpdates(true)` + `Update` event. Use it **sparingly**: throttle to what's needed (for example timers at ~10 Hz, not every frame) and turn updates off when nothing is animating. Prefer events over polling. Time comes from `Turbine.Engine.GetGameTime()`.
- Images: `.tga` (with alpha) or `.jpg`, referenced by path relative to `Plugins`, for example `"BartWijnja/AModernLotroUI/Resources/Frames/unitframe_bg.tga"`. Keep the source art (PSD/SVG) in `art-src/`, not in the shipped plugin folder.
- **Native controls do the hard parts.** `Turbine.UI.Lotro.Quickslot` renders cooldowns and fires the skill. `Turbine.UI.Lotro.ItemControl` shows real items with their tooltips. `Turbine.UI.Lotro.EffectDisplay` shows an effect icon with its tooltip. Wrap these instead of reimplementing them.
- Localization: client language via `Turbine.Engine.GetLanguage()`. Skill, item and effect **names come back in the client's language**, so never match on English names. Use IDs or data from the API where possible; where names are unavoidable, keep per-language lookup tables.
- No automation: plugins can't act without a player click. Don't try to work around this.

## 3. Repository layout

```
a-modern-lotro-ui/
  CLAUDE.md                      ← this file
  README.md                      ← player-facing: features, install, commands, FAQ
  CHANGELOG.md
  LICENSE                        ← see Open decisions
  .luacheckrc
  Plugins/
    BartWijnja/
      AModernLotroUI.plugin      ← XML descriptor
      AModernLotroUI/
        Main.lua                 ← entry point: imports, init, Load/Unload
        Core/
          Callbacks.lua          ← AddCallback/RemoveCallback
          Class.lua              ← tiny OOP helper (or use Turbine.Object inheritance)
          Settings.lua           ← defaults, profiles, save/load, migrations
          Serialize.lua          ← locale-safe number handling
          Locale.lua             ← string tables, language detection
          Theme.lua              ← colors, fonts, textures, spacing
          Layout.lua             ← positions stored as screen fractions, unlock mode
          Log.lua                ← debug log (chat + debug window)
          Commands.lua           ← /amlu
        Locale/
          en.lua  de.lua  fr.lua
        Widgets/                 ← reusable themed pieces: Frame, StatusBar, Pips, Icon, Button, Tooltip, Slider, Checkbox, Dropdown, ColorPicker
        Modules/
          UnitFrames/            ← Player, Target, Fellowship, Raid
          ClassResources/        ← Guardian, Champion, others
          ActionBars/
          Auras/                 ← buffs, debuffs, cooldown tracking
          Bags/                  ← combined backpack + wallet
          Options/               ← in-game options window
          Debug/                 ← debug log window
        Resources/               ← .tga/.jpg shipped with the plugin
  ui/
    skins/
      AModernLotroUI/
        SkinDefinition.xml
        (textures)
  art-src/                       ← source art, not shipped
  tools/
    deploy.ps1                   ← copy Plugins + skin into the player's LOTRO folder
    package.ps1                  ← build the release zip
  tests/                         ← offline tests with API stubs (see §8)
```

The `.plugin` descriptor (verify the element names against the docs):

```xml
<?xml version="1.0"?>
<Plugin>
  <Information>
    <Name>AModernLotroUI</Name>
    <Author>BartWijnja</Author>
    <Version>0.1.0</Version>
    <Description>A refined, modern replacement UI.</Description>
  </Information>
  <Package>BartWijnja.AModernLotroUI.Main</Package>
</Plugin>
```

Module rule: every module exposes `Module:Enable()`, `Module:Disable()`, `Module:ApplySettings(settings)` and `Module:Destroy()`. Modules never touch each other directly; they go through Core (settings, layout, theme, callbacks). Any module can be turned off in the options without errors.

## 4. Features and roadmap

Build in this order. Each phase ends with a version the author can load in-game. Don't start the next phase until the author has confirmed the current one works.

### Phase 0 — Foundation (v0.0.x)
- Folder structure, `.plugin` file, `Main.lua` with clean Load/Unload (no errors on `/plugins unload` and reload).
- Core: Callbacks, Settings with profiles, Serialize, Locale (en/de/fr stubs), Theme, Log, Commands.
- `/amlu` prints help. `/amlu debug` toggles a movable **debug log window** that shows the last ~200 log lines with timestamps and a "copy" text box, so the author can paste errors back.
- `tools/deploy.ps1` and a README "Install for testing" section.
- **Done when:** loads and unloads cleanly on an English client, and the debug window opens.

### Phase 1 — Player and target frames (v0.1.0) ← first real release
- **Player frame:** name, level, morale bar + numbers, power bar + numbers, in-combat indicator, class resource slot below it.
- **Target frame:** name, level, morale/power, type or difficulty coloring where the API allows, hidden when there's no target.
- Target-of-target only if the API exposes it (verify).
- **Class resources:** Champion fervour pips + stance; Guardian stance + block/parry/evade response indicators. Show nothing for classes not implemented yet.
- **Unlock mode:** `/amlu unlock` shows labeled drag handles on every frame, with snap-to-grid; `/amlu lock` saves. Frames remember position (as screen fractions) and size per profile.
- `/amlu reset` resets positions (with a confirmation in the options window, not a modal browser-style dialog).
- **Done when:** the author confirms on Guardian and Champion that bars update in real time, positions persist after relog, and nothing throws errors on load, unload, zoning or death.

### Phase 2 — Options window and profiles (v0.2.0)
- Themed in-game options window (`/amlu options`), tabbed: General, Unit Frames, Class Resources, (later) Action Bars, Auras, Bags, Profiles, About.
- Per module: enable/disable, scale, opacity, colors, text formats (for example `12.3k / 15k`, percent, or both), fonts.
- Profiles: per character by default; create, copy from another character, rename, delete, reset. Store profile data at account scope and the "which profile this character uses" at character scope.
- Settings versioning + migrations so updates never wipe a player's setup.

### Phase 3 — Fellowship and raid frames (v0.3.0)
- Fellowship frames (up to 6): name, morale, power, leader marker, dead/offline state, click to target.
- Raid frames (up to 24) in a compact grid, configurable rows/columns.
- Only show what the API can actually provide for other players (verify which data is available for party members, for example effects or range).

### Phase 4 — Auras and cooldowns (v0.4.0)
- Player buffs and debuffs in separate, movable rows: large icons, readable remaining-time text, stack counts, debuffs highlighted by category where the API exposes it.
- Target debuffs (yours highlighted if the API allows it).
- Filters: hide very long buffs, a blacklist and whitelist by effect (the UI uses the localized name, but store IDs where possible).
- Cooldown tracker: a small bar of important skills that are on cooldown (player picks them), using the native cooldown display where possible.

### Phase 5 — Action bars (v0.5.0)
- Configurable custom bars built from `Quickslot` controls: count, rows/columns, size, spacing, keybind label text, visibility (always / in combat / on hover).
- Drag skills and items in and out; save the shortcuts per profile.
- Guardian/Champion: optional highlight on slots whose skill was unlocked by a response event or is usable (verify what the API exposes).
- Explain in the README how to hide or shrink the default quickslot bars (skin + game options).

### Phase 6 — Bags and wallet (v0.6.0)
- One combined, resizable bag window showing all backpack slots with real `ItemControl`s (tooltips, right-click use, drag).
- Search box (matches localized item names), quality coloring, filters by category if available.
- Sorted **view** (the actual slot order stays the game's own unless the API supports moving items safely; verify before implementing any real sorting).
- Wallet section: currencies with quantities; player picks which ones to show.
- Free-slots counter.

### Phase 7 — Skin (v0.7.0, can run in parallel with phases 3–6 once the theme is stable)
- `ui/skins/AModernLotroUI/SkinDefinition.xml` that restyles the default windows in the same visual language (parchment/brown/gold), and shrinks or makes transparent the default vitals, target, buff and quickslot elements that the plugin replaces.
- Use the community references on LOTRO Interface for skinning element IDs and art asset IDs. Don't guess IDs.
- README: how to select the skin (Options → UI Settings → Skin), and what to turn off in the game's own options.

### Phase 8 — Release (v1.0.0)
- `tools/package.ps1` builds `AModernLotroUI-vX.Y.Z.zip` containing `Plugins/BartWijnja/...` and `ui/skins/AModernLotroUI/...` with the right folder structure, so players can unzip it straight into `Documents\The Lord of the Rings Online`.
- Add a `.plugincompendium` file for the Plugin Compendium manager once there's a LOTRO Interface ID.
- Screenshots, a feature list, the full command list and a FAQ in the README. Changelog filled in.
- Full localization pass (en/de/fr) for every string the player sees.

## 5. Coding standards

- Lua 5.1 only (no `goto`, no integer division `//`, no `utf8` library).
- No new globals except the plugin's single namespace table `AModernLotroUI`. Everything else is `local`.
- Every player-visible string goes through `Locale` (`L["Morale"]`). English is the fallback.
- Defensive about the API: check for `nil` (target can vanish mid-update, party members can leave, class attributes can be missing during loading screens).
- Never error inside an event handler without catching it: wrap handlers via `Callbacks` in `pcall` and send failures to `Log` with the module name, so one bug doesn't break the whole UI.
- Small files (aim for under ~300 lines), one widget or concern per file.
- Comments explain *why*, especially around API quirks.
- Performance budget: no measurable FPS drop in a 24-player raid. Event-driven updates, throttled timers, reuse controls instead of recreating them.
- Use `luacheck` (`std = "lua51"`, read-only globals `Turbine`, `plugin`, `import`) and keep it clean.

## 6. Working with the author (testing loop)

The author tests **in-game on Windows** and reports back. Claude Code can't run LOTRO, so:

1. After each meaningful change, tell the author exactly what to do, briefly:
   - Run `tools\deploy.ps1` (or copy the folders by hand) into `%USERPROFILE%\Documents\The Lord of the Rings Online\`. Note: if Documents is redirected to OneDrive, the path is under OneDrive. `deploy.ps1` should detect this using the real Documents folder (`[Environment]::GetFolderPath('MyDocuments')`).
   - In game: `/plugins unload AModernLotroUI` (if it was loaded), then `/plugins refresh` and `/plugins load AModernLotroUI`, or use `/plugins manager`. (`load` takes the `<Name>` from the `.plugin` file, which must not contain spaces; `unload` takes the apartment name. Both are `AModernLotroUI`.)
   - What to look at, and what "working" looks like.
2. Ask for: errors from the chat window or the debug window (paste as text), a screenshot when something looks wrong, and the class and level of the character tested.
3. Keep a short **Test checklist** per phase in `tests/manual/phase-N.md` (load, unload, relog, zone, die, change target, join and leave a fellowship, swap stance, change UI scale, German/French client if available).
4. Anything that can only be checked in-game goes to **Open API questions** below, phrased as a yes/no the author can check quickly.

## 7. Git workflow

- `main` is always loadable. Work on branches named `phase-N-short-name`, small focused commits, and open a PR per phase with a summary and the manual test checklist.
- Tag releases `vX.Y.Z` and update `CHANGELOG.md`.
- Never commit build zips; `dist/` is git-ignored.

## 8. Offline tests (secondary)

In-game testing is primary, but keep fast offline checks for pure logic:
- `tests/` runs with a plain Lua 5.1 interpreter and small stubs for the `Turbine` tables used.
- Cover: Serialize (including decimal-comma strings), Settings migrations and profile copy, Layout fraction math, Locale fallback, text formatting (`12.3k`), aura filtering and timer formatting.
- Optional GitHub Action running `luacheck` + these tests on every push.

## 9. Open decisions (ask the author when they become relevant)

- **License:** *Decided 2026-12-10:* MIT (see Decision log).
- **Art:** all textures must be original, made for this project (no ripped game art, no other plugins' assets without permission). *Decided 2026-12-10:* generated procedurally by `art-src/generate_textures.py` (see Decision log).
- **Minimap, chat and quest tracker:** out of scope for now; ask before adding.

## 10. Open API questions (to verify in-game or in the docs)

Add to this list as you go; remove items once confirmed and move the answer into the Decision log.
- Phase 1 (check with `/amlu probe` and `tests/manual/phase-1.md`). Source for the names used: a third-party compilation of the docs, https://github.com/jagnat/Songbook3/blob/main/LOTRO-LUA-PLUGIN-API.md (the lotrointerface.com wiki pages serve empty bodies as of 2026-12-10).
  - Champion: which `GetStance()` number is which stance? Needs a Champion that has stances (the author's low-level Champion reports 0).
  - Guardian: do `IsBlockTier1..3Available()` / `IsParryTier1..3Available()` turn true when a response procs, and which event spelling actually fires (both exist, see Decision log)? Needs a character that has block/parry response skills. Which `GetStance()` number is which stance?
  - Do target events (`MoraleChanged` etc.) fire on the object returned by `GetTarget()`?
  - Is target-of-target available? The reference lists no `Actor:GetTarget`; the probe reports whether the target object has one.
  - Do the `Turbine.UI.Lotro.Font` names `TrajanPro14`, `Verdana12` and `Verdana14` exist? (Missing ones fall back to Verdana14.)
  - Does `Label:SetFontStyle(Turbine.UI.FontStyle.Outline)` + `SetOutlineColor` work? (Called defensively.)
  - Do the approximate con-color thresholds in `Core/Format.lua` match the default target window?
  - Textures: does `Control:SetBackground(path)` show the generated `.tga` files, and does `SetBlendMode(Turbine.UI.BlendMode.Overlay)` alpha-blend them over the parent's colour? Are they right side up (written bottom-left origin)? Are backgrounds larger than the control clipped or stretched? (The textures are built to look right either way.)
  - Brawler and Mariner aren't in the reference's `Turbine.Gameplay.Class` list; what does `/amlu probe` report for them?
- Phase 2 (check with `tests/manual/phase-2.md`). All of these are called defensively; the names come from the same third-party reference:
  - Do `Turbine.UI.Lotro.CheckBox` (`SetChecked`/`IsChecked`/`CheckedChanged`), a horizontal `Lotro.ScrollBar` used as a slider (`ValueChanged`), `Turbine.UI.ListBox` + `SetVerticalScrollBar`, and `Lotro.TextBox` work as the options window uses them?
  - Does our own dropdown (`Widgets/Dropdown.lua`) open below the button? `Control:PointToScreen` is unverified; when it's missing, the popup opens at the mouse instead. Does it close when you click elsewhere (`Window.Deactivated`)?
  - Do `Window:SetScale` + `SetScalingOriginPoint(0, 0)` scale our frames from their top-left, and does `SetOpacity` fade them?
  - Does `Turbine.UI.Lotro.Font.Arial14` exist (number font option)?
- Phase 3 (fellowship/raid, `tests/manual/phase-3.md`):
  - Does `LocalPlayer:GetParty()` return a party whose `GetMember(i)` / `GetMemberCount()` include yourself, and up to 24 members in a raid? Do `PartyChanged`/`RaidChanged` and `Party.MemberAdded`/`MemberRemoved`/`LeaderChanged` fire?
  - Do party members fire `MoraleChanged`/`PowerChanged` like the target does, and is `IsLinkDead()` available on them? (Offline is re-checked every 2 s.)
  - Does `Turbine.UI.Lotro.EntityControl():SetEntity(member)` make a click target that member? (Without it the cells are display-only.)
  - Range and effects for other members are not used (the reference lists no API for them).
- Phase 7 (skin and the game's own windows, `tests/manual/phase-7.md`):
  - Does `LotroUI.SetEnabled(LotroUIElement.Vitals/Target/Party, false)` hide those windows, and `true` bring them back?
  - Skin: is `<opt>` with `<SkinName Name=…>` and `<Mapping ArtAssetID=… FileName=…>` still the format? Is `FileName` relative to the skin folder, as we use it? (The 2007 guide's samples are ambiguous.)
  - Are the 2007 ArtAssetIDs (`base_box_center`, `box_silver_*`, `basepanel_*`, `base_box_titlebar_*`, `box_01_titlebar`, `panel_border`) still used, and do the pieces line up at the listed sizes? IDs that no longer exist are simply ignored.
- Phase 6 (bags/wallet, `tests/manual/phase-6.md`):
  - Does `Lotro.ItemControl:SetItem(backpack:GetItem(i))` give the icon, tooltip, right-click use and dragging? Does `Backpack:PerformShortcutDrop(index, shortcut)` move an item dropped on an empty slot?
  - Do `Backpack.ItemAdded`/`ItemRemoved`/`ItemMoved`/`SizeChanged` fire?
  - Does `LotroUI.SetEnabled(LotroUIElement.BackpackN, false)` hide the game's bags, and does a window with `SetWantsKeyEvents(true)` receive `Action.ToggleBags` (268435604) while those are hidden?
  - Do `WalletItem:GetSmallImage()` icons work with `SetBackground`? There are no wallet change events, so the section refreshes every 2 s while the window is open. Money (gold/silver/copper) isn't in the reference, so it isn't shown.
  - Sorting is a *view* only. `Backpack:PerformItemDrop` could sort for real, but moving many items from a plugin is risky; decide later.
  - Item categories: `ItemInfo:GetCategory()` exists, but the `ItemCategory` enum isn't listed, so there's no category filter yet.
- Phase 5 (action bars, `tests/manual/phase-5.md`):
  - Does `Lotro.Quickslot` accept drops with `SetAllowDrop(true)`, and does `DragDrop` carry `args.DragDropInfo:GetShortcut()`? Does `ShortcutChanged` fire when the game changes the slot (e.g. a skill dragged off)?
  - Does `Lotro.Shortcut(type, data)` restore a saved skill/item shortcut, and does an empty `Lotro.Shortcut()` clear a slot?
  - Is it right that plugin quickslots can't have key bindings? (The bars are click-only and the help text says so.) There is no `LotroUI` element for the game's own quickslot bars, so hiding those is left to the skin and README.
  - Can a plugin see that a quickslot's skill is usable or unlocked by a Guardian/Champion response? (`ActiveSkill:IsUsable()` exists, but quickslots don't expose their skill.) No highlight for now.
- Phase 4 (auras/cooldowns, `tests/manual/phase-4.md`):
  - Does `Lotro.EffectDisplay:SetEffect(effect)` show the icon and tooltip? Do `EffectList.EffectAdded`/`EffectRemoved`/`EffectsCleared` fire? Are `Effect:GetStartTime()` + `GetDuration()` on the same clock as `Turbine.Engine.GetGameTime()`?
  - Does the target object have `GetEffects()`?
  - Is there a stack count on effects (`GetStackCount` is used only if it exists)? Can a plugin tell *your* debuffs from others' on a target? (No caster API is listed, so ours aren't highlighted.)
  - Does `MouseClick` on an EffectDisplay give `args.Button`, and does `Turbine.UI.Control.IsShiftKeyDown()` work (for Shift + right-click to hide)?
  - Does `LocalPlayer:GetTrainedSkills()` list skills whose `GetResetTime()` is the game time at which the cooldown ends? Does `SetBackground(SkillInfo:GetIconImageID())` show the skill icon?
- Can a plugin detect whether a skill is currently usable or highlighted, beyond the Quickslot's own display?
- Does `ItemControl` support right-click use and drag from a custom bag window?
- Is there an API to move backpack items safely (for real sorting)?
- How do plugin windows behave with Global UI Scale (Update 46.1), and is there a way to opt a window out?
- What is the exact label of the auto-load option in `/plugins manager`, and does it work per character? (README tells players to use it; logging out unloads the plugin cleanly and `/plugins load` doesn't persist.)
- Phase 0 leftovers: do accented characters in the UTF-8 `Locale/de.lua` and `fr.lua` files display correctly (needs a German/French client)? Does `plugin:GetVersion()` return the `.plugin` file's `<Version>`? (The loaded message shows the version; it can't tell which source it came from.)

## Decision log

- 2026-12-10 — Project scoped: all four areas (unit frames, auras/cooldowns, action bars, bags/wallet) + skin; refined Tolkien style; public release; en/de/fr; options window, per-character profiles, slash commands, unlock mode; first module = player/target frames; author plays Guardian and Champion on Windows and tests in-game.
- 2026-12-10 — Internal identifier `AModernLotroUI` and slash command `/amlu` chosen because the repo name contains hyphens, which don't work in Lua package paths.
- 2026-12-10 — Phase 0: the plugin runs in its own apartment (`AModernLotroUI`) for clean unload/reload and no global clashes.
- 2026-12-10 — Save format: numbers (values and keys) are stored as tagged strings `"#n:<number>"` and formatted/parsed by our own code (never `tostring`/`tonumber` on decimals, which are locale-dependent); strings starting with `#` are escaped as `"#s:..."`. Decode also accepts a decimal comma.
- 2026-12-10 — Profiles: account-scope key `AModernLotroUI_Profiles` holds `{ version, profiles }`; character-scope key `AModernLotroUI_Character` holds `{ profile = name }`. A new character gets a profile named after it, or `Name (2)` if that name is taken (e.g. same name on another server).
- 2026-12-10 — Layout: positions are fractions of the *free* screen space (screen size minus frame size), so 0 and 1 are always the edges and frames can't end up off-screen.
- 2026-12-10 — `<Name>` in the `.plugin` file is `AModernLotroUI` (no spaces): in-game, `/plugins load A Modern LOTRO UI` only printed the usage text. The friendly name "A Modern LOTRO UI" is still used in chat messages and window titles.
- 2026-12-10 — Confirmed in-game: `TextBox:SetVerticalScrollBar` exists, but once a scroll bar is bound, calling `GetMaximum` (and presumably `SetValue`) on it throws "Invalid operation while the scroll bar is bound". Never touch a bound scroll bar from Lua. The debug window therefore lists the newest line first instead of auto-scrolling.
- 2026-12-10 — Phase 0 confirmed in-game (English client): the own apartment loads and reloads cleanly; tables of event handlers are all called; `PluginData.Load` without a callback works at load time (positions survive a relog); read-only TextBox copy, window resizing and Clear/Close all work.
- 2026-12-10 — Phase 1: `Turbine.UI.Lotro.Action.EscapeKey` (145) is the Escape action (not `Escape`). `Turbine.Language.German` is 268435460; 268435457 is `EnglishGB`.
- 2026-12-10 — Phase 1: class resources react to class-attribute events, and also re-read values at 5 Hz while in combat or while something is lit, because the event names come from a third-party reference. Updates are off when idle. `/amlu probe` lists methods and values so stance numbers and API names can be confirmed from one paste.
- 2026-12-10 — Phase 1: `/amlu reset` asks for `/amlu reset confirm` in chat until the options window (Phase 2) can host the confirmation.
- 2026-12-10 — `/amlu probe` on a level 1 Guardian (class 23, English client = language 2): GuardianAttributes has `GetStance`, `IsA`, `IsBlockTier1..3Available`, `IsParryTier1..3Available`, and *both* event spellings `IsBlockTierNAvailableChanged` and `IsBlockTierNChanged` (same for Parry), plus `StanceChanged`. No evade member. Event slots show up as functions on the class, so a default handler already sits there (Callbacks keeps it). `GetStance()` is 0 with no stance yet, and is shown as blank.
- 2026-12-10 — Copying from the in-game TextBox (read-only) did not work. The log TextBox is now editable, and the dependable route is `/amlu savelog` (or the "Save to file" button, `/amlu probe`, or unload). These write `PluginData\<account>\AllServers\AModernLotroUI_Log.plugindata`, which `tools\read-log.ps1` prints and copies to the clipboard. PluginData files are plain Lua table text (`["key"] = "value"`).
- 2026-12-10 — Art: textures are generated by `art-src/generate_textures.py` (stdlib-only Python) into `Resources/`. They are colourless overlays (white/black + alpha: shadow, bevel, gloss, parchment grain) on top of theme-coloured controls, so recolouring through the Theme still works. Each one is uniform along the direction it may be stretched or clipped. `art-src/preview.png` shows a composite. Frames are layered as shadow (6 px, outside the frame) > 2 px gold trim > panel + grain; `settings.width/height` are the visible frame size.
- 2026-12-10 — Frames can attach below another frame (`settings.anchor = "PlayerFrame"`, default for ClassResources) with a 4 px gap; dragging an attached frame detaches it (`anchor = false`, not nil, so defaults don't refill it); `/amlu reset` re-attaches.
- 2026-12-10 — Champion confirmed in-game (class 172, low level): ChampionAttributes has exactly `GetFervor`, `GetStance`, `FervorChanged`, `StanceChanged` (plus `Constructor`, `IsA`). The fervour pips fill and drain live. `GetStance()` is 0 without a stance. The author has no high-level characters yet, so stance names and Guardian block/parry responses stay open until one is available.
- 2026-12-10 — Visual direction confirmed after seeing the textured frames in-game: keep the gold/brown Tolkien look (the author sees it as "ElvUI-like, but gold and brown"). No flat/ElvUI theme variant.
- 2026-12-10 — Phase 2: options are declarative. `Core/Options.lua` holds tabs of rows, each with a scope, module, key and an `apply` mode. `Modules/Options/Schema.lua` and `ProfilesTab.lua` describe the tabs, and `Widgets/OptionRows*.lua` draw them. `Core/ModuleManager.lua` starts, stops, applies and rebuilds modules for both Main and the options window. Colour, font and language changes recreate all frames, because controls take their colours when they are created; while a slider is dragged this is batched to at most 4 rebuilds a second. Destructive buttons confirm with a second click within 5 s, inside the window.
- 2026-12-10 — Phase 2 confirmed in-game by the author: sliders, checkboxes, colours, profiles, the dropdown, the idle fade and the combat marker all work. The author then decided to build phases 3–8 back to back and test everything at the end. This overrides "don't start the next phase until the current one is confirmed" in §4 for this run. Each phase still gets its own branch, stacked on the previous one, with a PR.
- 2026-12-10 — Phase 8:
  - `tools/package.ps1` builds `dist/AModernLotroUI-vX.Y.Z.zip` with .NET `ZipFile` using forward-slash entry names; Windows PowerShell 5.1's `Compress-Archive` writes backslashes.
  - The zip contains `Plugins/BartWijnja/...` and `ui/skins/AModernLotroUI/...`. With `-CompendiumId`, it also includes a `.plugincompendium` built from `tools/AModernLotroUI.plugincompendium.template`.
  - The plugin icon is generated (`Resources/icon.tga`) and set via `<Image>`.
  - CI (`.github/workflows/ci.yml`) runs luacheck and the offline tests on Ubuntu.
  - The version stays at 0.8.0 until the in-game test plan (`tests/manual/phase-8.md`) passes. Then it becomes 1.0.0.
- 2026-12-10 — License: MIT, chosen by the author. `LICENSE` sits at the repository root with "Copyright (c) 2026 BartWijnja" (the author handle from the plugin metadata). `package.ps1` ships it as `Plugins/BartWijnja/AModernLotroUI/LICENSE.txt`, so it doesn't land loose in the player's LOTRO folder.
- 2026-12-10 — Tested in-game by Claude via computer use (Guardian level 1, English client, v0.8.0):
  - Load and unload are clean; nothing errors in the log.
  - `LotroUI.SetEnabled(Vitals, false)` hides the game's vitals.
  - The target frame works on NPCs. A target without max morale now shows no numbers.
  - The options window shows all tabs on two rows.
  - The bag window and wallet hint work.
  - Unlock and drag work, and the attached class box follows the player frame.
  - Action bars: a skill dragged from the skills panel lands on a plugin quickslot (native tooltip) and survives a reload, so `DragDrop`/`ShortcutChanged` and `Lotro.Shortcut(type, data)` restore work.
  - Quirk: a plain Control created *before* a Quickslot still drew over it, so z-order is set explicitly (well 0, quickslot 10).
- 2026-12-10 — Full skin v1 (1174 rectangles, including shaped art) looked bad in-game. Round portraits, vitals and the toolbar became flat blocks. Skin v2 only redraws elements whose official image is at least 90% opaque (75% for tabs and buttons); `art-src/skin_assets.tsv` has an "opaque" column (a shape check only, no art used). It skips all vitals art, since the plugin hides those windows, and draws the toolbar as a subtle fading wash instead of a slab: 490 elements. Settings migration v2 hides the game's vitals/target/fellowship by default and lifts action bars that sit at the old default spot above the game toolbar.
- 2026-12-10 — Combat zone built from the approved mockup (`design/mockups/combat-zone.html`).
  - Frame styles: `window` (shadow, bevel, grain), `plain` (combat frames: 1 px bronze trim, bright gold in combat) and `bare` (aura and action bars: no container).
  - Unit frames: name/level, morale 20 px, power 8 px without text, the target mirrored, low morale (colour, rim and marker) and dead (grey, "Dead").
  - Guardian B/P/E slots, with E dimmed because there's no evade API. Champion pips are outlined, with a steady glow when full.
  - Auras 28/32/24 px with "+N" overflow; debuffs on you are attached under the class box.
  - Action bars use 4 px spacing. Empty slots are hidden completely outside unlock mode, because the game draws its own grey empty-quickslot art.
  - Bars have no textures. Settings migration v3 moves anything still at an old default to the DESIGN.md §2 layout.
- 2026-12-10 — Skin v3 ("one designed object"): game chrome is redrawn in our style with square corners, or neutralized. Neutralized means ornaments, glows and banners, plus chrome whose official image has under 15% *coverage*. Coverage counts any visible pixel, so translucent chat backgrounds count as covered. Functional pieces (buttons, toggles, slots, sliders, tabs) are never neutralized. Vitals art is skipped and the toolbar is a wash. The result is 1125 elements; `art-src/skin_assets.tsv` has opaque and covered columns.
- 2026-12-10 — Skin facts found in-game:
  - The *Current User Skin* option is per character (Skjoldrin had "None"). Selecting the skin there applies it at once.
  - Changed skin images only show after a client restart; re-selecting the skin doesn't reload them.
  - Plugin auto-load is also per character.
  - Skin v3 makes the character window coherent: the blue "Character" banner and level shield are gone.
  - Still blue: the quest log's text buttons, the skills list dividers, and the LOTRO Store "Enhance Character" button. The store button is left as it is on purpose (mtx), so store functions stay recognizable.
  - Skin v3.1 adds the chrome that the name rules missed. It was found by listing unmapped official images that are predominantly blue (an average-colour statistic, no pixels used): `bluebox_*`, toggle, role and config buttons, button bars and blue dividers. List selections are calmer (10% / 32% gold). Result: 1230 elements.
- 2026-12-11 — Skin v4: `art-src/skin_assets.tsv` now comes from the community-maintained *Unofficial Update 50.2 Skinning Pack* (lunarwtr, LoTROInterface file 1204), downloaded with the author's permission and used only for names, sizes and shape/colour statistics. It lists 4762 IDs (the 7.2 pack had 2823), and 135 IDs changed size since 7.2. Among them are the text buttons (left 147→20 px, mid 120→1 px), whose old-size images were why the quest log buttons stayed blue. Result: 1943 elements redrawn. When a new game update changes the UI, refresh the list from the newest pack.
- 2026-12-11 — Skin art v5, after the author found the skin flat, basic and still partly blue:
  - Drawing moved to `art-src/skin_art.py` and follows DESIGN.md §5–6: bronze lines, gold only for active/primary elements and window corner ornaments, depth from shadows and bevels, gradients ≤8%.
  - Roles come from the U50.2 pack's `SkinData.json` (which UI element uses which ArtAssetID). It is used for structure only. The window frame is `box_silver_*`/`box_gold_*`, inner boxes are `innershadow_*`/`panel_border`/`black_translucent`, the title plaque is `base_box_titlebar_*`, the toolbar is `letterbox_bottom`, and quickslots are `quickslot_single_background`.
  - Measured shapes (row/column coverage only): the toolbar band sits at rows 35–75 of 90, the title plaque at rows 13–36 of 42, and the bag grid is 5×4 cells of 32 px at a 35 px pitch.
  - The blue text-button glow is `buynow_button_highight_*`.
  - LOTRO Store buttons are now redrawn too (gold primary edge). This reverses the earlier "leave store buttons blue" choice, because the author wants no LOTRO blue left.
- 2026-12-10 — Phase 7: the game's vitals, target and fellowship windows are hidden through `LotroUI.SetEnabled` by a `DefaultUI` module. Each is a separate option, off by default, and all are restored on disable/unload. The skin is generated by `art-src/generate_skin.py` from the documented 2007 ArtAssetID dictionary (LoTROInterface "Custom UI Skinning", page 2). It only redraws window panels, borders and title bars at their listed sizes; the dictionary has no vitals, target or quickslot IDs, and none were guessed. The skin's TGAs (~9 MB) are git-ignored; `deploy.ps1` and `package.ps1` generate them, and only `SkinDefinition.xml` is committed.
- 2026-12-10 — In-game, `Turbine.UI.ContextMenu` opened, but clicking a `MenuItem` didn't select anything (the handler was assigned with `item.Click = fn`). Choice rows now use our own dropdown, `Widgets/Dropdown.lua`: a top-level Window with Label rows, MouseClick and hover. It closes on a pick, on Escape, or on `Deactivated` (ignored in the first 0.3 s after opening). Don't use ContextMenu.
- 2026-12-10 — Look-and-feel pass, at the author's request, using the "game-ui-design" skill's reference files as guidance (github.com/omer-metin/skills-for-antigravity, `skills/game-ui-design/references/*.md`, read only, not installed). Applied the parts that fit a PC MMO HUD:
  - HUD text ≥ 14 px, with morale numbers at 16 px (bars now 22/16 px).
  - A 1 px drop-shadow copy under bar text, as well as the outline style.
  - A combat marker shape next to the level, so combat isn't shown by colour alone.
  - Idle fade (contextual visibility): instant return, then a 2 s hold and a 0.5 s fade to `idleOpacity` (0.4). Default on for the player frame and class resources; the player can switch it off per frame.
  - A ≤ 0.25 s "ready" flash when a block/parry response lights or fervour reaches 5, plus a glow behind full fervour.
  - Hover states on option tabs.

  Skipped as not applicable: controller/console navigation, TV safe zones, touch targets and diegetic UI.
- 2026-12-10 — Modules register themselves in `AModernLotroUI.Modules[name]`; `Main.lua` starts them in `MODULE_ORDER` and destroys them in reverse on unload.
