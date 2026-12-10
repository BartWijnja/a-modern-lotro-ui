# Phase 4 manual test checklist: auras and cooldowns

Client language: ______  Class/level: ______  Date: ______

Your buffs and debuffs (top right by default)
- [ ] Buffs show as icons with the remaining time under them ("12m", "45", "4.2" in the last 10 s); hovering shows the game's tooltip.
- [ ] Debuffs show in their own row, larger, with a coloured border and a letter for the category (W wound, D disease, P poison, F fear, C corruption).
- [ ] Icons appear and disappear at once when effects start and end; the one ending soonest is first.
- [ ] Shift + right-click on an icon hides that aura (chat says how to undo); Options > Auras > "Show again" brings it back.
- [ ] Options > Auras: icon size, columns, scale, opacity; "Hide buffs longer than" 30 min hides food/long buffs.
- [ ] "Only show the auras listed below" + adding a name shows only that aura.
- [ ] Report if stack counts appear (the reference lists no stack API, so probably not).

Target debuffs (below the target frame)
- [ ] Debuffs on your target appear below the target frame and follow target changes.

Cooldown tracker (centre)
- [ ] Options > Cooldowns lists your trained skills; tick a few.
- [ ] Using a ticked skill shows its icon, dimmed, with a large countdown; when it's ready it flashes and (by default) disappears.
- [ ] "Only show skills on cooldown" off: all ticked skills stay visible, ready ones bright.

Robustness
- [ ] No red errors while effects come and go in combat, on zoning or death; `/amlu savelog` afterwards.
- [ ] No noticeable FPS drop with many buffs (raid buffs).
