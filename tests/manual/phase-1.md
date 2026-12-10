# Phase 1 manual test checklist

Client language: ______  Class/level: ______  Global UI Scale: ______  Date: ______

Load
- [ ] `/plugins load AModernLotroUI` prints "A Modern LOTRO UI 0.1.0 loaded", no red errors.
- [ ] A player frame appears (bottom middle-left): your name, level, morale bar with "12.3k / 15k"-style numbers, power bar.

Player frame
- [ ] Morale and power update right away when you take damage, heal or use skills.
- [ ] The trim turns red in combat and goes back to bronze after combat.

Target frame
- [ ] Hidden with no target; appears when you target something (bottom middle-right).
- [ ] Shows the target's name, level (colored by difficulty), morale "50k / 100k  50%" and power %.
- [ ] Morale drops live while you fight it; switching targets updates at once; Escape (clear target) hides it.
- [ ] Targeting yourself, a fellow player, an NPC and an object (e.g. a mailbox) gives no errors.

Class resources (below the player frame)
- [ ] Champion: 5 pips fill with fervour and empty as it decays; the stance text changes when you swap stance.
- [ ] Guardian: the stance text changes when you swap stance; "Block" / "Parry" glow gold and their pips light up when a block or parry response is available.
- [ ] Other classes: no class resource box.
- [ ] Please run `/amlu probe` once per stance on Guardian and Champion and paste the debug log (so stance numbers can get proper names).

Moving frames
- [ ] `/amlu unlock`: gold handles with labels on all three frames (the target frame shows even without a target).
- [ ] Dragging works and snaps to a small grid; `/amlu lock` hides the handles.
- [ ] Positions are kept after `/plugins unload AModernLotroUI` + load, and after a relog.
- [ ] `/amlu reset` asks for confirmation; `/amlu reset confirm` puts the frames back.
- [ ] Frames don't block clicks on the world while locked.

Robustness
- [ ] No errors when zoning (loading screen), dying and reviving, or mounting.
- [ ] Unload gives no errors.
- [ ] UI scale: frames stay readable at 100% and at a large Global UI Scale.
