# Gaps between the code and DESIGN.md

Status on 2026-12-10, after adopting DESIGN.md. ✅ done · 🔧 to build (after mockup approval, §13) · ⛔ API limit (closest alternative noted).

## Done now
- ✅ §5 Palette: every base and gameplay colour from §5 is in `Core/Theme.lua` (hex), debuff types use the §5 colours, Guardian block/parry have their own colours.
- ✅ §4 Timers: one decimal only in the last 3 s.
- ✅ §8 In-combat state: thin bright-gold trim instead of red (plus the existing marker shape).
- ✅ §10 Hide what doesn't apply: no target → no target frame, no fellowship → no group frames, class without resource → nothing.
- ✅ §14 Native controls wrapped (quickslots, item controls, effect displays).

## Combat zone (mockup: `design/mockups/combat-zone.html`)
- 🔧 §2 Layout defaults: player and target mirrored, equidistant from centre around 62–72% height; class resource under the player; debuffs under the frames; bars under that. Now: player at 30%, target at 70% width, auras top right.
- 🔧 §4 Bars: morale 20 px (now 22 incl. rim, OK), power 8–10 px (now 16: too heavy), numbers 13–14 px (now 16 on morale).
- 🔧 §4 Low morale (<30%): `moraleLow` colour plus a pulsing border and a marker.
- 🔧 §4 Optional recent-damage segment, fading ~0.5 s.
- 🔧 §6 Combat frames plain: no grain, no bevel, no drop shadow on combat frames (now they have all three); windows keep shadow and corner ornament.
- 🔧 §8 Target name coloured by reaction. ⛔ The API reference has no reaction/hostility call; closest: level con colour (already), and player targets vs NPCs. Elite marker: no API.
- 🔧 §8 Dead state on player/target: greyed bars + "Dead" (group cells already do this).
- 🔧 §8 Fervour pips: outlined when empty, 150 ms brighten on gain, steady glow when full (now a 250 ms flash: too much).
- 🔧 §8 Guardian slots labelled B / P / E with 150 ms pop-in. ⛔ No evade API: E shown only if it appears; draining timer only if a duration is known (it isn't).
- 🔧 §7 Icon sizes: buffs 28, self debuffs 32, target debuffs 24 (now 32/40/32); debuffs on you closer to the combat zone than buffs.
- 🔧 §10 Fade also comes back on target selected and on mouse hover; tier 1 never faded.

## Action bars
- 🔧 §7 Spacing 4 px (now 2).
- 🔧 §8 Empty slots invisible in combat, faint outlines when unlocked/dragging (now always visible wells).
- 🔧 §8 Visibility "with a target".
- ⛔ Keybind labels: plugin quickslots can't be key-bound (see CLAUDE.md §10). State tints (no power, out of range, unusable): the quickslot doesn't expose its skill; the native slot already dims/sweeps.

## Other modules
- 🔧 §8 Buffs: "+N" overflow cap per row; optional slow fade in the last 5 s.
- 🔧 §8 Bags: empty slots subtle (darker surface, no border noise: undo the bronze rim on empty slots); "new item" marker until hovered.
- 🔧 §8 Group frames: power optional, `percent` default (OK), out-of-range ⛔ (no API).
- 🔧 §8 Windows: 12 px padding, sections, "Advanced" groups (§11), per-module reset (§11).
- 🔧 §7 Unlock mode snaps to an 8 px grid and to other frames' edges/centres (now 4 px, no edge snapping).
- 🔧 §5/§12 Colour-blind and high-contrast presets, reduced-motion option, font-size option.
- 🔧 §2 16 px safe margin from screen edges in Layout.

## Skin (status after in-game check, 2026-12-10)
- ✅ Character window reads as one object (banner, level shield, tabs, buttons in our style).
- ✅ v3.1 checked after a restart: skills-list rows are calm now.
- 🔧 Quest log text buttons ("Share", "Cancel", "Show History", …) and the blue bands in the skills list stayed blue. Cause: the text-button pieces changed size after Update 7.2 (left 147→20 px, mid 120→1 px), so our old-size images didn't take. Skin v4 uses the current sizes from the Unofficial U50.2 Skinning Pack (4762 IDs). Checked in-game: the skills-list bands are gone and the buttons got our edges, but a blue glow stayed on top. That glow is a separate layer (`TextButton_Highlight_l/r`, art `buynow_button_highight_*`, found through the pack's `SkinData.json`); v4.1 neutralizes it (needs a restart to check).
- ✅ v4.1 checked in-game: the quest log buttons are no longer blue.
- ✅ Skin art v5 (`art-src/skin_art.py`, preview `design/mockups/skin-v5-preview.png`), after the author found the look flat and basic. Checked in-game on 2026-12-11 in the quest log, character, social, bags, skills, options and toolbar windows: no LOTRO blue chrome is left; only icons (level badge, wallet) keep their own colours.
  - Pieces are drawn by role, taken from the pack's element tree: window frames (soft drop shadow, bronze line with a lit bevel, corner bracket with a gold knot), title plaques with knots, inset boxes and inner shadows, calm list rows, buttons with a bevel (gold edge for primary/store buttons), tabs that recede when inactive, bag slots as wells.
  - The default toolbar is a walnut band with quickslot wells and our own menu button. The close buttons are our own cross.
  - LOTRO Store buttons are no longer left blue: they use our button with the gold primary edge.
- ⛔ The skin choice is per character: each character must pick "A Modern LOTRO UI" once (Ctrl+O > UI Settings).
- 🔧 §6 One level of ornament per window, square corners with small corner ornaments; check the generated skin against the squint test once the combat zone is approved.
