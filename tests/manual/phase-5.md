# Phase 5 manual test checklist: action bars

Client language: ______  Class/level: ______  Date: ______

- [ ] Two empty bars of 12 slots appear at the bottom centre (use `/amlu unlock` to move them).
- [ ] Drag a skill from the skills panel onto a slot: it stays there, shows its icon and cooldown, and clicking it uses the skill.
- [ ] Drag an item from your bags onto a slot: clicking uses it; the count/cooldown shows.
- [ ] Dropping a different skill on an occupied slot replaces it.
- [ ] After `/plugins unload AModernLotroUI` + load and after a relog, all slots are still filled.
- [ ] Switching profile (Options > Profiles) shows that profile's bars and shortcuts.
- [ ] Options > Action bars: slots, columns, slot size, spacing, scale, opacity change the bar live; bars 3–6 can be switched on.
- [ ] "Show: Only in combat" hides the bar out of combat; "Only on mouse-over" shows it only while the mouse is over it.
- [ ] "Clear all slots of this bar" (two clicks) empties it.
- [ ] Report: can you drag a skill *off* a slot to remove it? (Depends on the native quickslot.)
- [ ] No red errors while dragging, using skills in combat, or zoning; `/amlu savelog` afterwards.
