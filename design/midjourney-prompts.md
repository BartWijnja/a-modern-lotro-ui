# Midjourney prompts — Dwarven UI art

All UI art for the plugin and the skin, in one style: **Dwarven, carved and forged** (direction B of `design/mockups/combat-zone-v3.html`).

## Why one prompt per piece, not one prompt for everything

Midjourney can't produce a whole UI at usable quality in one image. The pieces come out small, inconsistent and in perspective. Instead, the steps below:

1. Lock the style once (step 1).
2. Generate each piece separately with that style as a reference (`--sref`).

Each piece then comes out large, flat and front-on, and they all match.

## Rules for every image

- **Front view, flat, no perspective.** The game shows UI straight on.
- **Plain pure black background** (`#000000`). Midjourney can't make transparency; I cut the pieces out and add the alpha.
- **Empty centres.** Frames, sockets and medallions must have an empty, flat dark centre. The game puts text, bars or icons there.
- **No text, letters, runes that look like letters, or numbers.** The game draws its own text, and baked-in text can't be translated (DESIGN.md §12).
- **No brand names in prompts.** Don't use "Lord of the Rings", "LOTRO" or "Tolkien". That avoids look-alikes of existing game or film art; the project's art must be original.
- **Upscale** the image you pick (Upscale Subtle), then save it as PNG.
- Save each result in `art-src/midjourney/` under the file name given per piece below. If you keep more than one variant, add `_a`, `_b` and so on.

## Step 1 — the style reference (do this first)

```
game UI art style sheet, dwarven fantasy craftsmanship, carved dark walnut-brown stone and forged aged bronze, inlaid old gold accents, angular geometric key-pattern bands, chamfered octagonal shapes, small round rivets, subtle wear and scratches in the recesses, soft light from the top left, rich material detail, refined and restrained, not cluttered, front view, flat orthographic, pure black background --ar 3:2 --style raw --no text, letters, numbers, people, faces, perspective, blur
```

1. Run it until you have an image whose *materials* you like. The layout doesn't matter at this step.
2. Upscale that image and copy its link (right-click › Copy Image Address).
3. Use that link as `STYLE` in all the prompts below.
4. Also note the seed (react with the ✉️ envelope, or use `/info` on the web app). Add `--seed <number>` to every prompt; it keeps results more alike.

Every prompt below ends with:

```
--sref STYLE --sw 250 --style raw --no text, letters, numbers, people, faces, perspective, blur
```

Raise `--sw` (style weight) to 400 if pieces drift from the style, and lower it to 100 if they copy its layout too much.

---

## Step 2 — the plugin's combat frames

### 1. Unit plate frame (player and target)
File `plate_frame.png`
```
a single horizontal dwarven nameplate frame for a game HUD, long chamfered rectangle with cut corners, thin forged bronze border with a darker inner groove, a narrow geometric key-pattern band in old gold along the top edge only, two tiny rivets at the right end, large completely empty flat dark walnut centre, left end left open and plain, front view, flat, pure black background --ar 4:1 [ending]
```
The medallion overlaps the left end, so that end stays plain.

### 2. Level medallion
File `medallion.png` (also `medallion_combat.png`: same prompt, with "glowing bright gold rim" instead of "aged bronze rim")
```
a single octagonal dwarven stone shield badge for a game HUD, aged bronze rim with a carved inner ring, small triangular notches at top, bottom, left and right, four tiny rivets, completely empty flat dark stone centre, symmetrical, front view, flat, pure black background --ar 1:1 [ending]
```

### 3. Bar channel (morale and power bars)
File `bar_channel.png`
```
a single long empty horizontal channel for a health bar in a game HUD, recessed dark groove carved into stone, chamfered ends, thin bronze lip around the edge, inside completely empty and nearly black, front view, flat, pure black background --ar 8:1 [ending]
```

### 4. Class resource strip
File `resource_strip.png`
```
a single slim horizontal dwarven strip frame for a game HUD, chamfered octagonal ends, thin forged bronze border, a small rivet at each end, completely empty flat dark centre, front view, flat, pure black background --ar 9:1 [ending]
```

### 5. Fervour pip, empty and lit
Files `pip_empty.png`, `pip_lit.png`
```
a single small diamond-shaped socket set in bronze, empty and dark inside, front view, centered, pure black background --ar 1:1 [ending]
```
```
a single small diamond-shaped faceted ember-orange gemstone set in bronze, glowing softly from within, front view, centered, pure black background --ar 1:1 [ending]
```

### 6. Response socket (Guardian B / P / E)
Files `socket_empty.png`, `socket_steel.png`, `socket_gold.png`, `socket_green.png`
```
a single small octagonal socket forged in bronze, empty dark recessed centre, front view, centered, pure black background --ar 1:1 [ending]
```
For the lit ones, replace "empty dark recessed centre" with "centre filled with smooth polished glowing pale steel-blue enamel". Use "warm gold" or "pale sage-green" for the other two. The letters B/P/E are added by the plugin.

---

## Step 3 — skill bars

### 7. Action button socket
File `action_socket.png` (also `action_socket_proc.png`: add "bright gold glowing rim")
```
a single square action-button socket for a game skill bar, octagonal chamfered corners, forged bronze rim with a carved inner bevel, completely empty flat black square centre, symmetrical, front view, flat, pure black background --ar 1:1 [ending]
```

### 8. Action bar backing plate
File `actionbar_plate.png`
```
a single long horizontal dwarven backing plate for a row of game skill buttons, chamfered octagonal ends, carved dark walnut stone with a forged bronze border, a round rivet at each end, smooth plain surface in the middle, front view, flat, pure black background --ar 7:1 [ending]
```

### 9. The game's own skill bar (skin)
File `toolbar_band.png`
```
a single very long horizontal dwarven skill bar base for the bottom of a game screen, low carved stone band with a forged bronze top edge, the centre section raised slightly higher with a small octagonal shield keystone above the middle, geometric key-pattern band along the raised section, rivets at the section joints, plain dark surface where buttons will sit, front view, flat, pure black background --ar 11:1 [ending]
```
If the keystone or centre comes out wrong, also generate a separate **keystone**. File `toolbar_keystone.png`:
```
a single small octagonal dwarven shield keystone ornament, forged bronze with an old gold triangular emblem, front view, centered, pure black background --ar 1:1 [ending]
```

### 10. Buff and debuff icon border
File `aura_border.png`
```
a single thin square frame for a small game icon, forged bronze with chamfered corners, very thin, completely empty black centre, front view, flat, pure black background --ar 1:1 [ending]
```

---

## Step 4 — windows (options, bags; skin corners)

### 11. Window corner
File `window_corner.png`
```
a single top-left corner piece of a dwarven game window frame, forged bronze L-shaped border with a carved groove, a small octagonal rivet boss at the corner, old gold key-pattern accent along both arms, the inside area empty and dark, front view, flat, pure black background --ar 1:1 [ending]
```
One corner is enough; I mirror it for the other three.

### 12. Window edge (stretchable)
File `window_edge.png`
```
a single straight horizontal strip of a dwarven game window border, forged bronze with a carved central groove, uniform along its whole length, no ornaments, front view, flat, pure black background --ar 8:1 [ending]
```

### 13. Window title plaque
File `title_plaque.png`
```
a single horizontal dwarven title plaque for a game window, carved dark stone tablet with chamfered ends, forged bronze border, small triangular gold finials at both ends, completely empty flat centre for a title, front view, flat, pure black background --ar 5:1 [ending]
```

### 14. Panel surface (tileable)
File `panel_tile.png`
```
seamless texture of dark walnut-brown carved stone surface, very subtle, low contrast, fine grain, no features, no cracks, even lighting, flat --tile --ar 1:1 [ending]
```
This one must stay very quiet, because text sits on it. If it's too busy, say so; I lower its contrast.

### 15. Button: normal, hover, pressed
Files `button_normal.png`, `button_hover.png`, `button_pressed.png`
```
a single wide rectangular game UI button, chamfered corners, forged bronze border, slightly raised dark walnut stone face with a soft top highlight, completely empty face for a label, front view, flat, pure black background --ar 4:1 [ending]
```
For hover: "border glowing warm old gold". For pressed: "face sunken in, darker, top shadow instead of highlight".

### 16. Tab: active and inactive
Files `tab_active.png`, `tab_inactive.png`
```
a single game window tab, trapezoid with chamfered top corners, forged bronze border, dark walnut stone face, thin old gold line along the top edge, open flat bottom, empty face for a label, front view, flat, pure black background --ar 3:1 [ending]
```
For inactive: "darker, dimmer bronze border, no gold line".

### 17. Divider
File `divider.png`
```
a single thin horizontal divider line, forged bronze with a tiny octagonal gold boss in the exact centre, fading at both ends, front view, flat, pure black background --ar 12:1 [ending]
```

### 18. Close button, checkbox, slider knob, dropdown arrow
Files `close.png`, `checkbox_empty.png`, `checkbox_checked.png`, `slider_knob.png`, `dropdown_arrow.png`
```
a single small square close button for a game window, octagonal bronze plate with an engraved gold X, front view, centered, pure black background --ar 1:1 [ending]
```
```
a single small square checkbox, octagonal bronze frame, empty dark inside, front view, centered, pure black background --ar 1:1 [ending]
```
```
a single small square checkbox, octagonal bronze frame, a gold check mark engraved inside, front view, centered, pure black background --ar 1:1 [ending]
```
```
a single small octagonal bronze slider knob with a carved centre line, front view, centered, pure black background --ar 1:1 [ending]
```
```
a single small downward-pointing triangular arrow in forged bronze and old gold, front view, centered, pure black background --ar 1:1 [ending]
```

### 19. Bag slot
File `bag_slot.png`
```
a single square inventory slot for a game bag, shallow recessed dark stone hollow, thin dim bronze rim, very plain and subtle, completely empty, front view, flat, pure black background --ar 1:1 [ending]
```

### 20. Tooltip frame
File `tooltip_frame.png`
```
a single small dwarven tooltip frame for a game, thin forged bronze border with chamfered corners, a thin old gold line under the top edge, completely empty very dark centre, front view, flat, pure black background --ar 3:2 [ending]
```

---

## What I do with them

1. Cut each piece free of the black background and give it transparency.
2. Slice frames into corners, stretchable edges and centres (9-slice). Pieces that sit next to text get their contrast and brightness matched to the palette in DESIGN.md §5.
3. Scale everything to the exact in-game pixel sizes: plate 292×78, sockets 36 px, toolbar 1024×90 and so on. Then I check the result at 100% UI scale and at a large scale.
4. Wire it into the plugin (`Resources/`) and the skin generator. Keep the raw Midjourney outputs in `art-src/midjourney/`.
5. Test it in the game and compare it with the mockup.

## Licence

Midjourney's paid plans let you use the images commercially, including for this public addon. The pack still ships under the project's MIT licence. Keep the raw outputs in the repo, so anyone can see where the art came from.
