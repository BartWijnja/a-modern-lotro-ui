# DESIGN.md — Guidelines for a great MMORPG UI

Design rules for **A Modern LOTRO UI**. `CLAUDE.md` says *what* to build; this file says *how it should look and feel*. Every module, widget and skin change must follow it. When a rule here conflicts with a player's setting, the player's setting wins. When it conflicts with an API limit, follow the limit, then get as close to the rule as possible and note the gap in the Decision log in `CLAUDE.md`.

---

## 1. The core idea

An MMORPG UI is a cockpit laid over a world the player came to see. A great one gets three things right:

1. **The world stays visible.** The UI takes as little of the screen as it can, especially around the character.
2. **The right information at the right moment.** Critical things can be read in a split second, mid-fight, without looking away from the action. Everything else waits until it's needed.
3. **It feels like one designed object.** Every frame, bar, icon and window follows the same visual rules, so the player learns the UI once.

The default LOTRO UI fails mainly on the second and third points: tiny icons, low-contrast text on busy textures, many separate windows with different styles, and important combat information scattered around the screen. Fix those first.

### Ten principles

1. **Glanceable over complete.** If the player has to read it during combat, they should be able to understand it from shape, color and position alone. Numbers come second.
2. **Hierarchy is everything.** Visual weight (size, contrast, motion, position) follows importance. Never give a minor element more weight than a critical one.
3. **Keep the centre clear.** The space around the character is for the game.
4. **Reduce eye travel.** Combat-critical information sits in one compact zone near the lower centre.
5. **Quiet by default, loud when it matters.** Out of combat the UI fades back. Alerts are rare, so they still mean something.
6. **Consistency beats novelty.** The same thing looks and behaves the same everywhere.
7. **Decoration never competes with data.** The Tolkien theme lives in frames, borders and titles, never on top of numbers, bars or icons.
8. **Every state is visible.** Dead, offline, out of range, on cooldown, unusable, in combat: the player never has to guess.
9. **Good defaults, deep options.** It should look great right after install with zero setup. Customization is there for those who want it.
10. **Free to run.** No noticeable FPS cost, even in a 24-player raid.

---

## 2. Screen layout

Think of the screen in zones. Positions below are the **defaults** at 1920×1080 and Global UI Scale 100%. Store them as screen fractions so they hold at any resolution.

```
┌──────────────────────────────────────────────────────────────┐
│ [buffs/debuffs]                             [minimap]        │  ← periphery: low-frequency info
│                                             [quest tracker]  │
│                                                              │
│                                                              │
│                     ( the world — keep clear )               │
│                                                              │
│ [fellowship/                  ☺ character                    │
│  raid frames]                                                │
│                [PLAYER] [res] [TARGET][tot]                  │  ← combat zone (~62–72% height)
│                 [player debuffs] [target debuffs]            │
│ [chat]              [ACTION BAR 1 ]                          │
│                     [ ACTION BAR 2 ]          [bags on demand]│
└──────────────────────────────────────────────────────────────┘
```

- **Combat zone (lower centre):** player frame left of centre, target frame right of centre, class resource directly under or beside the player frame, and the most important debuffs/procs close to them. The player's eyes go from character → frames → action bars in one short vertical movement.
- **Centre column (roughly 35–65% width, 20–60% height):** keep empty. Only short-lived alerts (Guardian response events, a dangerous debuff) may appear here, briefly.
- **Action bars:** bottom centre, under the frames. At most two rows by default.
- **Group frames:** left side, vertically centred, close enough to the combat zone for healers and tanks to glance at.
- **Periphery:** minimap, quest tracker, chat, buffs that last a long time. Things you read a few times a minute, not a few times a second.
- **On demand:** bags, wallet, options, character sheet. Hidden until opened, closed with ESC.
- Leave a **safe margin** of at least 16 px from the screen edges.
- Nothing important should overlap the game's own alerts, the cast bar or quest pop-ups by default.

---

## 3. Information hierarchy

Sort every piece of information into one of four tiers before designing it. The tier decides its size, contrast, position and whether it may move or flash.

| Tier | Examples | Treatment |
|---|---|---|
| **1 — Critical** | Own morale, target morale, Guardian block/parry/evade responses, Champion fervour, dangerous debuffs on yourself | Largest, highest contrast, in the combat zone, may animate briefly |
| **2 — Important** | Power, key cooldowns, fellowship morale, target's debuffs, stance | Clear and readable, in or near the combat zone, no flashing |
| **3 — Contextual** | Long buffs, XP, currencies, level, target-of-target | Smaller, lower contrast, periphery, may fade out of combat |
| **4 — On demand** | Bags, wallet, options, detailed tooltips | Hidden until requested |

Rule: **a lower tier may never look more important than a higher tier.** A decorative gold ornament or a 2-hour buff must never draw the eye away from your health bar.

---

## 4. Readability

### Text sizes (at 1920×1080, UI scale 100%)
- Minimum for any text: **12 px**.
- Numbers on bars: **13–14 px**.
- Unit names on main frames: **14–16 px**.
- Tier-1 alert text (response events, low-health warning): **18–24 px**.
- Window titles: **16–18 px**, display font.
- Test everything again at larger Global UI Scale settings and at 4K.

### Contrast
- Text needs at least **4.5 : 1** contrast against what is directly behind it; tier-1 text aims for 7 : 1.
- Text that sits over the 3D world (floating labels, timers on icons) always gets a **1 px dark outline or shadow**, because the background can be anything from snow to a dark cave.
- Never put text on a busy texture. Panels behind text use a calm, almost flat surface; the texture stays subtle (see §6).

### Numbers
- Abbreviate large numbers: `950`, `12.3k`, `1.24M`. At most one decimal, none for values over 100k.
- Default bar text: `current / max` on the player frame, `percent` on the target, `percent` or nothing on group frames. All configurable.
- Keep number widths stable (pad or use a font with even digit widths if available) so text doesn't jitter while values change.
- Timers: `1h`, `12m`, `45`, and one decimal only in the last 3 seconds (`2.4`). Long timers (>1 hour) can be hidden by default.

### Bars
- A bar must be readable from its **length and color alone**, with no text needed.
- Minimum heights at 100%: player/target morale **20 px**, power **8–10 px**, group frames **16 px**.
- Show a subtle darker "missing" background so the empty part is visible.
- Optional: a short-lived lighter segment showing recent damage taken, fading over ~0.5 s.
- Low morale (<30%) changes the bar's look in a second way, not only color (for example a pulsing border or a warning marker), so it also works for colour-blind players.

---

## 5. Color system

Colors are **semantic**: each one means one thing and is used for nothing else. All colors live in `Core/Theme.lua`. No hard-coded colors anywhere else.

### Base palette — refined Tolkien

| Role | Name | Hex |
|---|---|---|
| Deepest background (frame backs) | Ink-brown | `#15100B` |
| Panel surface | Dark walnut | `#241C14` |
| Raised surface / hover | Walnut | `#33281D` |
| Borders, separators | Bronze | `#7A5C34` |
| Trim, active highlights | Old gold | `#B8913A` |
| Bright highlight (selected, focused) | Bright gold | `#E2C06C` |
| Light surface (used rarely: headers, tooltips' title strip) | Parchment | `#D9C8A0` |
| Primary text | Vellum | `#EDE3CC` |
| Secondary text | Faded ink | `#B3A486` |
| Disabled / muted text | Ash | `#7A6E5B` |

### Gameplay colors

| Meaning | Hex | Second cue besides color |
|---|---|---|
| Morale (health) | `#A8322D` | Always the top, largest bar |
| Morale low warning | `#D8442F` | Pulsing border + marker |
| Power | `#3B6EA8` | Thinner bar under morale |
| Champion fervour (pips) | `#D4772B` (ember) | Filled vs empty pip shape |
| Guardian block response | `#A9BCCB` (steel) | Letter/icon **B** |
| Guardian parry response | `#E2C06C` (gold) | Letter/icon **P** |
| Guardian evade response | `#8FB7A0` (pale green) | Letter/icon **E** |
| Friendly / fellowship member | `#6E9C5A` | — |
| Hostile | `#B23A2E` | — |
| Neutral | `#C9A93E` | — |
| Debuff: Wound | `#B03A2E` | Small type icon in corner |
| Debuff: Fear | `#8556B0` | Small type icon in corner |
| Debuff: Poison | `#5E9A36` | Small type icon in corner |
| Debuff: Disease | `#B8962A` | Small type icon in corner |
| Item quality | **Use the game's own quality colors** | Border on the item slot |

Rules:
- **Never rely on color alone.** Every gameplay color has a second cue (shape, letter, icon, position, pattern). Red/green differences must never be the only signal.
- Reserve saturated colors for gameplay meaning. The chrome (frames, windows) stays in the brown/bronze/gold family.
- Provide a **colour-blind preset** (deuteranopia/protanopia-safe) and a **high-contrast preset** in the options.
- Check every new color against the panel surfaces for contrast before adding it.

---

## 6. The refined Tolkien style

Goal: **an illuminated manuscript, not a museum display.** It should feel like Middle-earth and look clean and current.

Do:
- Use ornament at the **edges only**: corner pieces, a thin double rule under a window title, a small knot or leaf motif at the ends of a divider.
- Use **thin trims** (1 px gold or bronze, sometimes a 1 px darker inner line) to give frames definition.
- Keep textures **subtle**: a parchment or leather grain at 5–10% visibility on panels, never on bars or behind numbers.
- Give windows a quiet **depth**: a soft dark shadow (4–8 px, low opacity) behind floating windows, none on combat frames.
- Use the **display font for titles only** (window titles, section headings, the unit name on the target frame at most). Everything numeric or small uses the readable font.
- Keep corners consistent: either all square with corner ornaments, or all softly rounded (2–4 px). Pick one in `Theme.lua` and stick to it. Default: square with small corner ornaments on windows, plain square on combat frames.

Don't:
- No heavy stone, wood or metal frames around combat elements. Combat frames are the plainest part of the UI.
- No coffee stains, torn edges, or drop caps on functional elements.
- No gradients stronger than a subtle top-to-bottom shade (about 8% lightness difference).
- No more than **one level of ornament per window.**
- No ornament inside lists, grids, bars or icon rows.

Rule of thumb: if you removed all decoration, the UI should still work perfectly. Decoration is added last and must survive the squint test (§13).

### One designed object: no mixing with the game's own chrome
The biggest risk is a screen where our frames sit next to the game's blue banners, stone borders and ornaments: it then reads as two UIs. So:
- Every piece of the game's **chrome** (window backgrounds, borders, title banners, tabs, buttons, dividers, ornaments, glows) is either **redrawn in our style** or **neutralized** (made transparent) by the skin. Default chrome is never left showing next to ours.
- Shaped chrome we can't redraw cleanly (rounded banners, curls, gems) is neutralized rather than replaced with a rectangle, so a window reads as our dark panel with its title text, not as a block.
- **Icons and pictures are content**, not chrome: skill, item, effect, class and map art stay as the game draws them, like content in any UI.
- Where an element can be neither redrawn nor neutralized (no ArtAssetID, API limit), the plugin replaces the whole window if it can, and the gap is logged in `design/GAPS.md`.

---

## 7. Spacing, sizing and alignment

- **4 px base grid.** Spacing values: 2, 4, 8, 12, 16, 24, 32. Nothing else.
- Padding inside windows: 12 px. Between groups of controls: 16 px. Between related items (icon to its label): 4 px.
- **Icon sizes** at 100%: action buttons 36 px (range 28–48), buffs 28 px, debuffs on self 32 px, target debuffs 24 px, bag slots 36 px. Player-adjustable.
- Spacing between action buttons: 4 px. Group spacing between bars: 8 px.
- **Align everything.** Frames that sit next to each other share top or bottom edges; text baselines line up; columns line up. Unlock mode snaps to an 8 px grid and to the edges and centres of other frames.
- Combat zone symmetry: player and target frames are mirror images, equal size, equidistant from the screen centre.
- Everything scales from one global addon scale value multiplied by per-module scale; never hand-tune pixel values per module.

---

## 8. Component guidelines

### Unit frames (player, target)
Anatomy, top to bottom: **name + level** (one line) → **morale bar** (largest) → **power bar** (thin) → class resource (player only).
- Target frame mirrors the player frame. Its name is colored by reaction (hostile/neutral/friendly); difficulty or elite status shown as a small marker next to the level.
- Target-of-target (if available): a small frame attached to the target, tier 3.
- States: in combat (thin gold outline glow, no flashing), dead (greyed bars + "Dead" text), no target (target frame hidden, not empty).
- Click a frame to target that unit; right-click behaves as in the game wherever the API allows.

### Class resources
- **Champion fervour:** 5 pips in a row, directly under the player frame. Empty = outlined, filled = solid ember with a soft inner glow. Gaining a pip gives a short (150 ms) brighten; full fervour gets a steady subtle glow, not a flash.
- **Guardian responses:** three slots labeled B / P / E. Inactive = dim outline. Active = lit in its color with a short pop-in (scale 0.9 → 1.0, 150 ms), plus a draining timer line if the duration is known. Optionally a brief centre-screen cue (tier 1, under 1 s).
- **Stance:** small icon or short text next to the resource, tier 2.
- Other classes: same visual vocabulary (pips for counters, a thin bar for meters, lit slots for procs).

### Action bars
- Keybind label top-right of each button (small, secondary text, outlined). Stack count or charges bottom-right.
- Use the native quickslot cooldown display. Add a readable cooldown number for cooldowns over ~2 s if possible.
- States must be distinct: **ready** (full color), **on cooldown** (sweep + number), **not enough power** (blue tint), **out of range / no target** (red tint plus dimming), **unusable** (desaturated), **proc/response available** (gold outline glow).
- Empty slots: invisible in combat, faint outlines when the bars are unlocked or a skill is being dragged.
- Visibility options per bar: always, in combat, with a target, on mouse-over.

### Buffs, debuffs and cooldowns
- Separate rows: **debuffs on you are bigger and closer to the combat zone than buffs.**
- Debuff border colored by type (with type icon), see §5.
- Remaining time centred under the icon; stack count bottom-right inside the icon.
- Sort: debuffs by remaining time; buffs with the shortest first, permanent ones last and optionally hidden.
- An expiring buff (last 5 s) may fade its icon in and out slowly, only if the player enabled it.
- A cap on the number of icons per row, with a "+N" overflow indicator.

### Group and raid frames
- Optimized for **scanning**: same size, same order, a grid that never jumps around while players move.
- Show morale clearly; power is optional and thin.
- Dead, offline and out-of-range states are obvious at a glance (greyed, dimmed, icon).
- Leader marker and role (tank/healer/damage) if the API or player can supply it.
- Highlight debuffs that the player's class can remove (where the API allows).

### Bags and wallet
- One window, a clean grid of slots, search box at the top, free-slot count and wallet at the bottom.
- Empty slots are subtle (darker surface, no border noise). Item quality as a colored border, matching the game's colors.
- Search dims non-matching items rather than hiding them, so slot positions stay familiar.
- New items get a small marker until hovered.

### Windows (options, bags, debug log)
- Title bar with the display font, close button top-right, the whole title bar is draggable.
- ESC closes the top window. Windows remember position and size.
- Layout: label on the left, control on the right, grouped in titled sections. Changes apply immediately with a live preview; no "Apply" button except for destructive actions.
- Destructive actions (reset, delete profile) ask for confirmation inside the window.

### Tooltips
- Dark surface, thin gold trim, title in primary text, details in secondary text.
- Appear after ~300 ms hover, near the cursor, never off-screen.
- Native game tooltips (items, effects, skills) are used wherever available instead of rebuilding them.

---

## 9. Motion and feedback

- Motion only **explains a change** or **signals urgency**. Never decorative, never looping without a reason.
- Durations: small state changes 100–150 ms, panels opening 150–200 ms, value changes on bars 150–250 ms smoothing. Ease-out.
- Flashing is reserved for tier 1 and lasts under 1 second. Nothing flashes continuously.
- Respect a **reduced motion** option: when on, all animations become instant changes.
- Bars animate toward new values, but **damage must still read instantly**: snap the main bar and let the "recent damage" segment do the smoothing.
- Keep animation cheap: turn per-frame updates on only while something is animating.

---

## 10. Context and visibility

- **Out of combat, full morale and power, no target:** the combat frames fade to ~40% opacity (configurable). They come back to 100% instantly when combat starts, a target is selected, morale/power drops or the mouse hovers.
- Tier 1 information is never hidden by fading.
- Elements that don't apply are hidden, not shown empty (no target → no target frame; no fellowship → no group frames; class without resource → no resource bar).
- Respect the game's "hide UI" toggle where the API exposes it.

---

## 11. Customization

- **Defaults first.** The out-of-the-box layout is the main design deliverable. Most players will never open the options.
- **Progressive disclosure.** Each options tab shows the common settings first; an "Advanced" section holds the rest.
- **Unlock mode** shows every frame with a labeled outline and handles for moving and resizing, snapping to the grid.
- Every module has its own **reset to default**, plus a global reset.
- Changes preview live. Profiles per character, copyable.
- Options are for preferences (size, position, text format, visibility), not for fixing design flaws. If many players change the same setting, change the default.

---

## 12. Accessibility and localization

- Works with the game's Global UI Scale and has its own scale (50–200%).
- Colour-blind and high-contrast presets (§5). Reduced motion option (§9).
- Font size option for all addon text.
- **German and French text is often 20–35% longer than English.** Design every label with room to grow, and test with the longest language. Text never gets cut off without a tooltip showing the full string.
- Never bake text into images.

---

## 13. Design process for Claude Code

Claude Code can't see the game, so design must be checked in steps:

1. **Mock first.** Before building a new module, create a static mockup: an HTML file in `design/mockups/<module>.html` that draws the component at real pixel size on a mid-grey and a screenshot-like background, using the colors and sizes from `Theme.lua`. Show its states side by side (normal, low morale, dead, in combat, unusable, etc.).
2. **Author approves the mockup** (opens the HTML in a browser) before the module is built.
3. **Build** using only theme tokens and shared widgets.
4. **Author tests in-game** and sends a screenshot; compare it with the mockup and fix the differences.
5. Record any rule changes or exceptions in this file.

### Review checklist (every UI change)
- [ ] **5-second test:** in a screenshot, can you tell your health, your target's health and your resource state in under a second?
- [ ] **Squint test:** blur your eyes (or the screenshot). The most visible things are tier 1. Decoration disappears.
- [ ] **Colour test:** still understandable in greyscale and with a colour-blind simulation.
- [ ] **Busy-background test:** readable against snow, a dark cave and a spell-effect-heavy fight.
- [ ] **Scale test:** 1080p at 100%, 1440p, 4K, and the largest Global UI Scale setting.
- [ ] **Language test:** German and French strings fit.
- [ ] **State test:** every state from §8 is visible and distinct.
- [ ] **Raid test:** 24 group frames + many buffs/debuffs don't drop FPS and stay readable.
- [ ] **Consistency test:** uses theme tokens, spacing grid and shared widgets only. No one-off colors or sizes.

---

## 14. Anti-patterns (never do these)

- Text over busy textures or over the 3D world without an outline.
- Important information in a corner of the screen.
- More than one thing flashing at once, or anything flashing for longer than a second.
- Color as the only signal.
- Ornamented frames around combat bars.
- Different window styles per module.
- Empty frames shown for things that don't exist (no target, no group).
- Layout jumps: icons or frames shifting position while the player is reading them.
- Numbers with many digits and decimals (`12,345.67`).
- Hard-coded colors, sizes or English strings in module code.
- Options that require a relog to apply.
- Recreating native game controls (quickslots, item slots, tooltips) when the game's own can be wrapped.
